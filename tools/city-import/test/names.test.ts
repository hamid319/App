import { describe, expect, it } from "vitest";

import { hasUnreadableName, isLatin, readableNames, transliterate } from "../src/names.js";

describe("readable names", () => {
  it("leaves places with a Latin local name as they were", () => {
    expect(readableNames({ name: "Café Paris" })).toEqual({ en: "Café Paris", de: "Café Paris" });
    expect(readableNames({ name: "Hofbräuhaus", "name:en": "Hofbrauhaus" }, { en: "Hofbräuhaus München" }))
      .toEqual({ en: "Hofbrauhaus", de: "Hofbräuhaus" });
  });

  it("takes OpenStreetMap's names in the language first", () => {
    expect(readableNames({ name: "Στοά του Αττάλου", "name:en": "Stoa of Attalos", "name:de": "Attalos-Stoa" }))
      .toEqual({ en: "Stoa of Attalos", de: "Attalos-Stoa" });
  });

  it("uses Wikidata's labels when OpenStreetMap has none", () => {
    expect(readableNames({ name: "Στοά του Αττάλου" }, { en: "Stoa of Attalos", de: "Attalos-Stoa" }))
      .toEqual({ en: "Stoa of Attalos", de: "Attalos-Stoa" });
  });

  it("gives German the English name before anything in another script", () => {
    expect(readableNames({ name: "วัดอรุณ", "name:en": "Wat Arun" })).toEqual({ en: "Wat Arun", de: "Wat Arun" });
  });

  it("falls back to the international name, then to a transliteration", () => {
    expect(readableNames({ name: "浅草寺", int_name: "Senso-ji" }).en).toBe("Senso-ji");
    expect(readableNames({ name: "Στοά του Αττάλου" })).toEqual({ en: "Stoa tou Attalou", de: "Stoa tou Attalou" });
  });

  it("takes OpenStreetMap's romanized names", () => {
    expect(readableNames({ name: "浅草寺", "name:ja_rm": "Sensōji" }).en).toBe("Sensōji");
    expect(readableNames({ name: "วัดโพธิ์", "name:th-Latn": "Wat Pho" }).en).toBe("Wat Pho");
  });

  it("keeps the Latin part of a mixed name", () => {
    expect(readableNames({ name: "KungFu Noodle Atocha 武功牛" }).en).toBe("KungFu Noodle Atocha");
    expect(readableNames({ name: "Ippudo (一風堂)" }).en).toBe("Ippudo");
    expect(readableNames({ name: "Riu Gastrobar江湖老酒馆" }).en).toBe("Riu Gastrobar");
    expect(readableNames({ name: "麻辣拌 Let’s 拌" }).en).toBe("Let’s");
    expect(readableNames({ name: "OΛEA" }).en).toBe("OLEA");
    expect(readableNames({ name: "склеп" }).en).toBe("sklep");
  });

  it("never trusts a label in another script", () => {
    expect(readableNames({ name: "Στοά" }, { en: "Στοά" }).en).toBe("Stoa");
  });

  it("tells Latin from other scripts", () => {
    expect(isLatin("Ærø Ørsted ß Ł")).toBe(true);
    for (const text of ["Αθήνα", "Москва", "東京", "กรุงเทพ", "서울", "دبي"]) expect(isLatin(text)).toBe(false);
    expect(hasUnreadableName({ en: "Stoa", de: "Στοά" })).toBe(true);
    expect(hasUnreadableName({ en: "Stoa", de: "Stoa" })).toBe(false);
  });

  it("transliterates Greek ου as ou", () => {
    expect(transliterate("Ακρόπολη του Ουρανού")).toBe("Akropoli tou Ouranou");
  });
});
