const fs = require('fs');
const path = require('path');

const OUT = path.join(__dirname, '..', 'app', 'assets', 'fonts');
fs.mkdirSync(OUT, { recursive: true });

async function downloadFile(url, dest) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Failed ${url}: ${res.status}`);
  const buf = Buffer.from(await res.arrayBuffer());
  fs.writeFileSync(dest, buf);
  console.log(`Downloaded ${path.basename(dest)} (${(buf.length / 1024).toFixed(0)} KB)`);
}

async function main() {
  // Fetch Cairo static TTF URLs directly from Google Fonts CSS (no woff2 user-agent -> returns TTF!)
  const cssRes = await fetch('https://fonts.googleapis.com/css2?family=Cairo:wght@400;500;600;700&display=swap', {
    headers: { 'User-Agent': 'Dart/3.0' },
  });
  const css = await cssRes.text();
  const weightMap = { '400': 'Cairo-Regular.ttf', '500': 'Cairo-Medium.ttf', '600': 'Cairo-SemiBold.ttf', '700': 'Cairo-Bold.ttf' };
  const blocks = css.split('@font-face');
  for (const b of blocks) {
    const wm = b.match(/font-weight:\s*(\d+)/);
    const um = b.match(/url\((https:\/\/[^)]+\.ttf)\)/);
    if (wm && um && weightMap[wm[1]]) {
      await downloadFile(um[1], path.join(OUT, weightMap[wm[1]]));
      delete weightMap[wm[1]];
    }
  }
  const missing = Object.keys(weightMap);
  if (missing.length > 0) throw new Error('Missing Cairo weights: ' + missing.join(', '));
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
