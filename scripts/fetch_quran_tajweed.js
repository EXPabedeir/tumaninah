// Fetches the complete 114 Surahs (6,236 Ayahs) with color-coded Tajweed tags,
// page numbers (1-604), Juz, Hizb, and Surah metadata from the open-source AlQuran Cloud API
// and saves a compact offline-ready JSON asset for the Tuma'ninah Flutter app.

const fs = require('fs');
const path = require('path');

const OUT_DIR = path.join(__dirname, '..', 'app', 'assets', 'data');
const OUT_FILE = path.join(OUT_DIR, 'quran_tajweed.json');

async function main() {
  console.log('Fetching complete Quran Tajweed dataset from api.alquran.cloud...');
  const res = await fetch('https://api.alquran.cloud/v1/quran/quran-tajweed');
  if (!res.ok) {
    throw new Error(`HTTP ${res.status}: ${res.statusText}`);
  }
  const json = await res.json();
  if (json.code !== 200 || !json.data || !Array.isArray(json.data.surahs)) {
    throw new Error('Unexpected API response structure');
  }

  // Compact structure to keep app bundle fast and lightweight
  const surahs = json.data.surahs.map((s) => ({
    n: s.number,
    ar: s.name,
    en: s.englishName,
    enT: s.englishNameTranslation,
    rev: s.revelationType, // Meccan / Medinan
    ayahs: s.ayahs.map((a) => ({
      n: a.numberInSurah,
      g: a.number, // global 1..6236
      t: a.text, // Uthmani text with inline Tajweed bracket tags
      p: a.page, // Madinah Mushaf page 1..604
      j: a.juz,
      h: a.hizbQuarter,
    })),
  }));

  fs.mkdirSync(OUT_DIR, { recursive: true });
  fs.writeFileSync(OUT_FILE, JSON.stringify({ surahs }), 'utf8');
  const sizeMB = (fs.statSync(OUT_FILE).size / (1024 * 1024)).toFixed(2);
  const totalAyahs = surahs.reduce((acc, s) => acc + s.ayahs.length, 0);
  console.log(`SUCCESS: Saved ${surahs.length} surahs, ${totalAyahs} ayahs (${sizeMB} MB) to ${OUT_FILE}`);
}

main().catch((err) => {
  console.error('FAILED:', err.message);
  process.exit(1);
});
