// Readable names for every place: the app shows English or German, so a name
// in Greek, Thai, Japanese … script helps nobody.
//
// A place whose local name is in Latin script keeps the names it always had
// (OpenStreetMap's name:en / name:de, else the local name). Otherwise each
// language takes the first Latin one of:
//   1. OpenStreetMap's name in that language (name:en / name:de)
//   2. Wikidata's label in that language (when the place has an item)
//   3. for German: the English name
//   4. OpenStreetMap's international or Latin name (int_name, name:latin,
//      name:en-Latn)
//   5. the local name transliterated to Latin letters (last resort)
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

/** Names in English and German for a place with OSM [tags] and, if known, its Wikidata [labels]. */
export function readableNames(tags: Tags, labels: Partial<Localized> = {}): Localized {
  const local = tags.name ?? "";
  if (isLatin(local) || !local) {
    return { en: tags["name:en"] ?? local, de: tags["name:de"] ?? local };
  }
  const en =
    [tags["name:en"], labels.en, tags.int_name, tags["name:latin"], tags["name:en-Latn"]].find(isLatin) ??
    transliterate(local);
  const de = [tags["name:de"], labels.de].find(isLatin) ?? en;
  return { en, de };
}

/** Whether [names] still carry a non-Latin name in [langs]. */
export function hasUnreadableName(names: Partial<Localized>, langs: Lang[] = ["en", "de"]): boolean {
  return langs.some((l) => names[l] !== undefined && !isLatin(names[l]));
}
