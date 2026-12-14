// Turns one city of the curated catalog into place drafts for review:
//   catalog name -> OpenStreetMap place (coordinates, address, hours,
//   website, Wikidata link) -> Wikidata/Commons/Wikipedia (photos, EN/DE
//   names and texts). Catalog entries that cannot be placed on the map or
//   have no usable photo are reported as skipped.

import { DEFAULTS, VENUES } from "./config.js";
import { normalizeLicense } from "./licenses.js";
import { interestsFor, typesFor } from "./mapping.js";
import { distanceKm, findByQid, matchAttraction } from "./match.js";
import type {
  CatalogAttraction,
  CityCollection,
  CityConfig,
  Coordinates,
  Lang,
  Localized,
  PhotoDraft,
  PlaceDraft,
} from "./model.js";
import { isQid, osmAddress, osmCommonsFile, osmUrl, safeWebsite, type OsmPlace } from "./osm.js";
import { extraDraft, extraPopularity, extraType } from "./extras.js";
import { overtureCandidates, type OvertureRow } from "./overture.js";
import { selectVenues, venueCandidates, venueDraft, venuePopularity, venueScore, type VenueCandidate } from "./venues.js";
import type { EntityInfo, PhotoMetadata, WikimediaSource } from "./wikimedia.js";
import { isLatin, readableNames } from "./names.js";

/** What collect needs from the outside world (fakes in tests). */
export interface CollectSources {
  osmPlaces(center: Coordinates, radiusKm: number): Promise<OsmPlace[]>;
  /** Restaurants, cafés, bars ... (one extra Overpass request). Without it no venues are collected. */
  osmVenues?(center: Coordinates, radiusKm: number): Promise<OsmPlace[]>;
  /** Overture Maps rows for the city (scripts/overture.sh); more venues besides OSM. */
  overtureRows?: OvertureRow[];
  wikimedia: Pick<
    WikimediaSource,
    "entityInfo" | "searchEntities" | "wikipediaSummary" | "photoFiles" | "photoMetadata" | "categoryFiles"
  >;
}

const NON_PHOTO = /\b(maps?|locator|logos?|flags?|coats? of arms|diagrams?|plans?|drawings?|engravings?|paintings?|postcards?|stamps?|svg)\b/i;
const IMAGE_MIMES = new Set(["image/jpeg", "image/png", "image/webp"]);

interface Located {
  seed: CatalogAttraction;
  coordinates: Coordinates;
  qid?: string;
  osm?: OsmPlace;
}

export async function collectCity(
  city: CityConfig,
  catalog: CatalogAttraction[],
  sources: CollectSources,
  log: (line: string) => void = () => undefined,
  /** Place ids in exclusions.json for this city; excluded venues free their slot. */
  excludedIds: ReadonlySet<string> = new Set(),
): Promise<CityCollection> {
  const center = { lat: city.lat, lng: city.lng };
  const radiusKm = city.radiusKm ?? DEFAULTS.radiusKm;
  const seeds = [...catalog].sort((a, b) => a.number - b.number);
  const skipped: CityCollection["skipped"] = [];

  // 1. Find every catalog name on OpenStreetMap.
  const osmPlaces = await sources.osmPlaces(center, radiusKm);
  log(`${city.id}: ${osmPlaces.length} OSM places within ${radiusKm} km`);
  // Venues right away too, so a failed request stops before the long part.
  const venueRadiusKm = city.venueRadiusKm ?? VENUES.radiusKm;
  const osmVenues = sources.osmVenues ? await sources.osmVenues(center, venueRadiusKm) : null;
  if (osmVenues) log(`${city.id}: ${osmVenues.length} OSM venues within ${venueRadiusKm} km`);
  const located: Located[] = [];
  const unmatched: CatalogAttraction[] = [];
  const qidOnly: CatalogAttraction[] = [];
  for (const seed of seeds) {
    // A checked QID wins over the name: no same-named building elsewhere.
    if (isQid(seed.qid)) {
      const place = findByQid(seed.qid, osmPlaces);
      if (place) located.push({ seed, coordinates: place.coordinates, osm: place, qid: seed.qid });
      else qidOnly.push(seed);
      continue;
    }
    const match = matchAttraction(seed.name, osmPlaces, center);
    if (!match) {
      unmatched.push(seed);
      continue;
    }
    const qid = match.place.tags.wikidata;
    located.push({
      seed,
      coordinates: match.place.coordinates,
      osm: match.place,
      ...(isQid(qid) ? { qid } : {}),
    });
  }
  const osmMatched = located.length;

  // OSM place without a Wikidata link: look the name up near that spot, so
  // it still gets photos and texts.
  for (const l of located) {
    if (l.qid) continue;
    const hit = await findOnWikidata(l.seed.name, city.nameEn, l.coordinates, 1.5, sources.wikimedia);
    if (hit) l.qid = hit.id;
  }

  // Checked QID that no OSM place is tagged with: its Wikidata coordinates.
  const where = qidOnly.length ? await sources.wikimedia.entityInfo(qidOnly.map((s) => s.qid!)) : new Map();
  for (const seed of qidOnly) {
    const coordinates = where.get(seed.qid!)?.coordinates;
    if (coordinates && distanceKm(center, coordinates) <= radiusKm) located.push({ seed, qid: seed.qid, coordinates });
    else skipped.push({ rank: seed.number, name: seed.name, reason: "Wikidata item not in range" });
  }

  // 2. Not on OSM under that name: Wikidata's search, nearest hit in range.
  for (const seed of unmatched) {
    const hit = await findOnWikidata(seed.name, city.nameEn, center, radiusKm, sources.wikimedia);
    if (hit) located.push({ seed, qid: hit.id, coordinates: hit.coordinates });
    else skipped.push({ rank: seed.number, name: seed.name, reason: "not found on the map" });
  }
  log(`${city.id}: ${osmMatched} on OSM, ${located.length - osmMatched} via Wikidata, ${skipped.length} not found`);

  // 3. Wikidata details for everything with a QID (names, main image).
  const qids = [...new Set(located.flatMap((l) => (l.qid ? [l.qid] : [])))];
  const info = await sources.wikimedia.entityInfo(qids);

  // 4. Photos: main image, OSM image tag, then files depicting the place.
  const files = await sources.wikimedia.photoFiles(
    located
      .filter((l) => l.qid)
      .map((l) => ({ wikidataId: l.qid!, knownFiles: knownFiles(l, info.get(l.qid!)) })),
  );
  // Commons category of the place (from OSM or Wikidata): more photos for
  // places with few tagged ones, e.g. viewpoints.
  for (const l of located) {
    const category = commonsCategory(l, l.qid ? info.get(l.qid) : undefined);
    if (!category) continue;
    const key = l.qid ?? `osm_${l.osm!.type}_${l.osm!.id}`;
    const list = files.get(key) ?? knownFiles(l, l.qid ? info.get(l.qid) : undefined);
    for (const f of await sources.wikimedia.categoryFiles(category)) if (!list.includes(f)) list.push(f);
    files.set(key, list);
  }
  const allFiles = new Set<string>();
  for (const l of located) for (const f of filesFor(l, files, info)) allFiles.add(f);
  const metadata = await sources.wikimedia.photoMetadata([...allFiles]);

  const places: PlaceDraft[] = [];
  const usedPages = new Set<number>();
  const usedIds = new Set<string>();
  for (const l of located) {
    const id = l.qid ? `wd_${l.qid}` : `osm_${l.osm!.type}_${l.osm!.id}`;
    if (usedIds.has(id)) {
      skipped.push({ rank: l.seed.number, name: l.seed.name, reason: "same place as an earlier entry" });
      continue;
    }
    const photos = choosePhotos(filesFor(l, files, info), metadata, usedPages);
    if (photos.length === 0) {
      skipped.push({ rank: l.seed.number, name: l.seed.name, reason: "no usable photo" });
      continue;
    }
    usedIds.add(id);
    places.push(toDraft(city, l, id, l.qid ? info.get(l.qid) : undefined, photos, center));
  }

  // 5. Wikipedia lead paragraphs (EN/DE) for the places we keep.
  for (const place of places) {
    const entity = place.wikidataId ? info.get(place.wikidataId) : undefined;
    for (const lang of ["en", "de"] as Lang[]) {
      const title = entity?.wikipediaTitles[lang];
      const summary = title ? await sources.wikimedia.wikipediaSummary(lang, title) : null;
      if (summary) {
        place.descriptions[lang] = summary.text;
        place.wikipediaUrls[lang] = summary.url;
      }
    }
  }
  skipped.sort((a, b) => a.rank - b.rank);
  places.sort((a, b) => a.rank - b.rank);
  log(`${city.id}: ${places.length} places, ${skipped.length} skipped`);

  // 6. OSM sights outside the catalog, photos optional.
  let extras: PlaceDraft[] | undefined;
  if (city.extraSights) {
    const candidates = venueCandidates(osmPlaces, center, radiusKm, new Set([...excludedIds, ...usedIds]), extraType);
    extras = await enrichVenues(city, candidates, radiusKm, sources.wikimedia, usedPages, extraDraft, extraPopularity);
    for (const e of extras) usedIds.add(e.id);
    log(`${city.id}: ${extras.length} extra sights (${extras.filter((e) => e.photos.length).length} with photos)`);
  }

  // 7. Evening/food venues: scored from OSM tags (plus Overture), photos optional.
  let venues: PlaceDraft[] | undefined;
  let venueStats: CityCollection["venueCandidates"];
  let overtureStats: CityCollection["overture"];
  if (osmVenues) {
    const skipIds = new Set([...excludedIds, ...usedIds]);
    const candidates = venueCandidates(osmVenues, center, venueRadiusKm, skipIds);
    if (sources.overtureRows) {
      const ovt = overtureCandidates(sources.overtureRows, osmVenues, center, venueRadiusKm, skipIds);
      overtureStats = { rows: sources.overtureRows.length, usable: ovt.usable, added: ovt.candidates.length };
      candidates.push(...ovt.candidates);
      candidates.sort((a, b) => b.score - a.score || a.distanceKm - b.distanceKm);
      log(`${city.id}: Overture ${ovt.usable} usable of ${sources.overtureRows.length}, ${ovt.candidates.length} not on OSM`);
    }
    const selected = city.venueMax ? candidates.slice(0, city.venueMax) : selectVenues(candidates);
    venues = await enrichVenues(city, selected, venueRadiusKm, sources.wikimedia, usedPages);
    venueStats = { downloaded: osmVenues.length, eligible: candidates.length };
    log(`${city.id}: ${venues.length} venues (${venues.filter((v) => v.photos.length).length} with photos) ` +
      `of ${candidates.length} eligible`);
  }

  return {
    city,
    collectedAt: new Date().toISOString(),
    candidateCount: seeds.length,
    osmMatched,
    places,
    skipped,
    ...(venues ? { venues, venueCandidates: venueStats } : {}),
    ...(overtureStats ? { overture: overtureStats } : {}),
    ...(extras ? { extras } : {}),
  };
}

/**
 * Photos (Wikidata main image, OSM image tags, Commons depicts/category)
 * and texts (Wikipedia lead, else the Wikidata description) for the
 * selected venues (or extra sights, via [build] and [popularity]). Drafts
 * without a usable photo are kept. Popularity is scored again with the
 * real photo result; best first.
 */
async function enrichVenues(
  city: CityConfig,
  selected: VenueCandidate[],
  radiusKm: number,
  wikimedia: CollectSources["wikimedia"],
  usedPages: Set<number>,
  build: (city: CityConfig, candidate: VenueCandidate, rank: number) => PlaceDraft = venueDraft,
  popularity: (score: number) => number = venuePopularity,
): Promise<PlaceDraft[]> {
  const drafts = selected.map((c, i) => ({ candidate: c, draft: build(city, c, i + 1) }));
  const qids = [...new Set(drafts.flatMap((d) => (d.draft.wikidataId ? [d.draft.wikidataId] : [])))];
  const info = qids.length ? await wikimedia.entityInfo(qids) : new Map<string, EntityInfo>();

  const known = (d: (typeof drafts)[number]) => {
    const entity = d.draft.wikidataId ? info.get(d.draft.wikidataId) : undefined;
    const files = [...(entity?.imageFiles ?? [])];
    const osmFile = osmCommonsFile(d.candidate.place.tags);
    if (osmFile && !files.includes(osmFile)) files.push(osmFile);
    return files;
  };
  const withQid = drafts.filter((d) => d.draft.wikidataId);
  const depicted = withQid.length
    ? await wikimedia.photoFiles(withQid.map((d) => ({ wikidataId: d.draft.wikidataId!, knownFiles: known(d) })))
    : new Map<string, string[]>();
  const files = new Map<string, string[]>();
  for (const d of drafts) {
    const list = [...(d.draft.wikidataId ? depicted.get(d.draft.wikidataId) ?? known(d) : known(d))];
    const tag = d.candidate.place.tags.wikimedia_commons;
    const entity = d.draft.wikidataId ? info.get(d.draft.wikidataId) : undefined;
    const category = tag?.startsWith("Category:") ? tag.slice("Category:".length) : entity?.commonsCategory;
    if (category) for (const f of await wikimedia.categoryFiles(category)) if (!list.includes(f)) list.push(f);
    files.set(d.draft.id, list);
  }
  const allFiles = [...new Set([...files.values()].flat())];
  const metadata = allFiles.length ? await wikimedia.photoMetadata(allFiles) : new Map<string, PhotoMetadata>();

  for (const { candidate, draft } of drafts) {
    draft.photos = choosePhotos(files.get(draft.id) ?? [], metadata, usedPages);
    draft.popularity = popularity(
      venueScore(candidate.place.tags, candidate.distanceKm, radiusKm, draft.photos.length > 0),
    );
    const entity = draft.wikidataId ? info.get(draft.wikidataId) : undefined;
    // A local name in another script: Wikidata's English and German labels
    // read better than the transliteration the draft fell back to.
    if (entity && !isLatin(candidate.place.tags.name)) {
      draft.names = readableNames(candidate.place.tags, entity.labels);
    }
    for (const lang of ["en", "de"] as Lang[]) {
      const title = entity?.wikipediaTitles[lang];
      const summary = title ? await wikimedia.wikipediaSummary(lang, title) : null;
      if (summary) {
        draft.descriptions[lang] = summary.text;
        draft.wikipediaUrls[lang] = summary.url;
      } else if (entity?.descriptions[lang]) {
        draft.descriptions[lang] = entity.descriptions[lang];
      }
    }
  }
  const venues = drafts.map((d) => d.draft).sort((a, b) => b.popularity - a.popularity || a.rank - b.rank);
  venues.forEach((v, i) => (v.rank = i + 1));
  return venues;
}

/**
 * Searches Wikidata for the catalog name and its variants ("Pantheon
 * (National Pantheon)" -> "Pantheon", "National Pantheon", then with the
 * city name) and returns the first item within [radiusKm] of [near].
 */
async function findOnWikidata(
  name: string,
  cityName: string,
  near: Coordinates,
  radiusKm: number,
  wikimedia: CollectSources["wikimedia"],
): Promise<{ id: string; coordinates: Coordinates } | null> {
  const parts = [
    name.replace(/\([^)]*\)/g, " ").replace(/\s+/g, " ").trim(),
    ...[...name.matchAll(/\(([^)]+)\)/g)].map((m) => m[1].trim()),
  ].filter(Boolean);
  const queries = [...new Set([...parts, ...parts.map((p) => `${p} ${cityName}`)])];
  for (const query of queries) {
    const ids = await wikimedia.searchEntities(query);
    if (ids.length === 0) continue;
    const info = await wikimedia.entityInfo(ids);
    for (const id of ids) {
      const coordinates = info.get(id)?.coordinates;
      if (coordinates && distanceKm(near, coordinates) <= radiusKm) return { id, coordinates };
    }
  }
  return null;
}

function commonsCategory(l: Located, entity: EntityInfo | undefined): string | null {
  const tag = l.osm?.tags.wikimedia_commons;
  if (tag?.startsWith("Category:")) return tag.slice("Category:".length);
  return entity?.commonsCategory ?? null;
}

function knownFiles(l: Located, entity: EntityInfo | undefined): string[] {
  const files = [...(entity?.imageFiles ?? [])];
  const osmFile = l.osm ? osmCommonsFile(l.osm.tags) : null;
  if (osmFile && !files.includes(osmFile)) files.push(osmFile);
  return files;
}

function filesFor(l: Located, files: Map<string, string[]>, info: Map<string, EntityInfo>): string[] {
  const key = l.qid ?? `osm_${l.osm!.type}_${l.osm!.id}`;
  return files.get(key) ?? knownFiles(l, l.qid ? info.get(l.qid) : undefined);
}

function toDraft(
  city: CityConfig,
  l: Located,
  id: string,
  entity: EntityInfo | undefined,
  photos: PhotoDraft[],
  center: Coordinates,
): PlaceDraft {
  const tags = l.osm?.tags ?? {};
  const names: Localized = {
    en: entity?.labels.en ?? tags["name:en"] ?? l.seed.name.replace(/\s*\([^)]*\)\s*/g, " ").trim(),
  };
  const de = entity?.labels.de ?? tags["name:de"];
  if (de) names.de = de;
  const types = typesFor(l.seed.category, tags);
  const address = l.osm ? osmAddress(tags) : null;
  const website = safeWebsite(tags.website ?? tags["contact:website"]);
  return {
    id,
    kind: "sight",
    ...(l.qid ? { wikidataId: l.qid } : {}),
    cityId: city.id,
    rank: l.seed.number,
    catalogName: l.seed.name,
    category: l.seed.category,
    ...(l.osm ? { osm: { type: l.osm.type, id: l.osm.id, url: osmUrl(l.osm) } } : {}),
    ...(address ? { address } : {}),
    ...(tags.opening_hours ? { openingHours: tags.opening_hours } : {}),
    ...(website ? { website } : {}),
    names,
    // The catalog's own short texts until a Wikipedia lead is found.
    descriptions: { en: l.seed.description, ...(l.seed.descriptionDe ? { de: l.seed.descriptionDe } : {}) },
    wikipediaUrls: {},
    coordinates: l.coordinates,
    types,
    interests: interestsFor(types),
    popularity: 1000 - l.seed.number,
    distanceKm: Math.round(distanceKm(center, l.coordinates) * 10) / 10,
    photos,
  };
}

/**
 * Up to photoCandidates usable files, main image first. Files already used
 * by an earlier place in the city go last, and only the first
 * photosPerPlace (the default selection) are marked as used.
 */
export function choosePhotos(
  fileTitles: string[],
  metadata: Map<string, PhotoMetadata>,
  usedPages: Set<number>,
): PhotoDraft[] {
  const fresh: PhotoDraft[] = [];
  const reused: PhotoDraft[] = [];
  const seen = new Set<number>();
  for (const title of fileTitles) {
    const meta = metadata.get(title);
    if (!meta || seen.has(meta.pageId) || !isUsablePhoto(meta)) continue;
    seen.add(meta.pageId);
    const license = normalizeLicense(meta.licenseShortName, meta.licenseUrl)!;
    (usedPages.has(meta.pageId) ? reused : fresh).push({
      fileTitle: meta.fileTitle,
      pageId: meta.pageId,
      thumbnailUrl: meta.thumbnailUrl,
      filePageUrl: `https://commons.wikimedia.org/wiki/${encodeURIComponent(meta.fileTitle.replace(/ /g, "_"))}`,
      creator: meta.creator || "Unknown",
      licenseName: license.name,
      licenseUrl: license.url,
      width: meta.width,
      height: meta.height,
    });
  }
  const chosen = [...fresh, ...reused].slice(0, DEFAULTS.photoCandidates);
  for (const photo of chosen.slice(0, DEFAULTS.photosPerPlace)) usedPages.add(photo.pageId);
  return chosen;
}

export function isUsablePhoto(meta: PhotoMetadata): boolean {
  const long = Math.max(meta.width, meta.height);
  const short = Math.min(meta.width, meta.height);
  const license = normalizeLicense(meta.licenseShortName, meta.licenseUrl);
  if (!license) return false;
  // Attribution licences need an author to credit.
  if (license.name.startsWith("CC BY") && !meta.creator) return false;
  if (meta.mediaType.toUpperCase() !== "BITMAP" || !IMAGE_MIMES.has(meta.mime.toLowerCase())) return false;
  if (long < DEFAULTS.minLongEdge || short < DEFAULTS.minShortEdge) return false;
  if (!/^https:\/\/(upload|thumb)\.wikimedia\.org\//.test(meta.thumbnailUrl)) return false;
  const text = [meta.fileTitle, meta.description, ...meta.categories].join(" ");
  return !NON_PHOTO.test(text);
}
