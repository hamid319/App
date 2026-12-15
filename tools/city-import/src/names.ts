// Readable names for every place: the app shows English or German, so a name
// in Greek, Thai, Japanese … script helps nobody.
//
// A place whose local name is in Latin script keeps the names it always had
// (OpenStreetMap's name:en / name:de, else the local name). Otherwise each
// language takes the first Latin one of:
//   1. OpenStreetMap's name in that language (name:en / name:de)
//   2. Wikidata's label in that language (when the place has an item)
//   3. for German: the English name
//   4. OpenStreetMap's international, Latin or romanized name (int_name,
//      name:latin, name:ja_rm, name:th-Latn …)
//   5. for a mixed name ("KungFu Noodle 武功牛"): its Latin part
//   6. the local name transliterated to Latin letters (last resort)
import anyAscii from "any-ascii";

import type { Lang, Localized } from "./model.js";

/** Letters outside the Latin script (Greek, Cyrillic, Thai, CJK, Arabic …). */
const NON_LATIN = /[Ͱ-ϿЀ-ԯ֐-ۿݐ-ݿऀ-෿฀-໿က-႟Ⴀ-ჿᄀ-ᇿ぀-ヿ㄰-㆏㐀-鿿가-힯]/;

export function isLatin(text: string | undefined): text is string {
  return Boolean(text?.trim()) && !NON_LATIN.test(text!);
}

/** [text] in Latin letters; Greek "ου" (also with an accent) reads "ou", not "oy". */
export function transliterate(text: string): string {
  const greek = text
    .replace(/[οό][υύ]/g, "ou")
    .replace(/[ΟΌ][υύ]/g, "Ou")
    .replace(/[ΟΌ][ΥΎ]/g, "OU");
  return anyAscii(greek).replace(/\s+/g, " ").trim();
}

type Tags = Record<string, string | undefined>;

/** Scripts any-ascii reads poorly (kanji come out as Chinese): dropped from mixed names. */
const FOREIGN_RUN = /[\s()（）\[\]【】「」·・-]*[֐-ۿݐ-ݿऀ-෿฀-໿က-႟ᄀ-ᇿ぀-ヿ㄰-㆏㐀-鿿가-힯]+[()（）\[\]【】「」]*/g;

/** OSM's romanized names, e.g. name:ja_rm, name:ja-Latn, name:th-Latn. */
function romanized(tags: Tags): string[] {
  return Object.entries(tags)
    .filter(([k]) => /^name:[a-z]{2,3}([-_](Latn|rm)|-Latn-.+)$/.test(k))
    .map(([, v]) => v ?? "");
}

/** The Latin part of a mixed [name], or undefined if too little of it is Latin. */
function latinPart(name: string): string | undefined {
  const rest = name.replace(FOREIGN_RUN, " ").replace(/\(\s*\)/g, " ").replace(/\s+/g, " ")
    .replace(/^[\s\-–|/,]+|[\s\-–|/,]+$/g, "");
  if ((rest.match(/[A-Za-zÀ-ɏ]/g) ?? []).length < 3) return undefined;
  return isLatin(rest) ? rest : transliterate(rest);
}

/** Names in English and German for a place with OSM [tags] and, if known, its Wikidata [labels]. */
export function readableNames(tags: Tags, labels: Partial<Localized> = {}): Localized {
  const local = tags.name ?? "";
  if (isLatin(local) || !local) {
    return { en: tags["name:en"] ?? local, de: tags["name:de"] ?? local };
  }
  const en =
    [tags["name:en"], labels.en, tags.int_name, tags["name:latin"], tags["name:en-Latn"], ...romanized(tags)].find(
      isLatin,
    ) ??
    latinPart(local) ??
    transliterate(local);
  const de = [tags["name:de"], labels.de].find(isLatin) ?? en;
  return { en, de };
}

/** Whether [names] still carry a non-Latin name in [langs]. */
export function hasUnreadableName(names: Partial<Localized>, langs: Lang[] = ["en", "de"]): boolean {
  return langs.some((l) => names[l] !== undefined && !isLatin(names[l]));
}
