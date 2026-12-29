// ============================================================================
// Tuma'ninah (طمأنينة) v1 — Focused Master UI & Design System Generator
// Two Pure Pillars: Interactive Mushaf (Tajweed, Font, Repeat) + Smart Auto-Advance Adhkar
// Brand Identity: "القوس والهالة الهادئة" (Emerald #1F5642 / Mint #8DCBB5 / Gold #C4A46B)
// ============================================================================

figma.showUI(__html__, { width: 390, height: 480, themeColors: false });

function postProgress(percent, text) {
  figma.ui.postMessage({ type: 'PROGRESS', percent, text });
}

// ----------------------------------------------------------------------------
// 1. COLOR & PAINT HELPERS
// ----------------------------------------------------------------------------
function hexToRgb(hex) {
  const clean = hex.replace('#', '');
  const num = parseInt(clean, 16);
  return {
    r: ((num >> 16) & 255) / 255,
    g: ((num >> 8) & 255) / 255,
    b: (num & 255) / 255,
  };
}

function solidPaint(hex, opacity = 1) {
  return [{ type: 'SOLID', color: hexToRgb(hex), opacity }];
}

const PALETTE = {
  light: {
    'bg/canvas': '#FAF8F4',
    'bg/surface': '#FFFFFF',
    'bg/surface-subtle': '#F3EFE7',
    'bg/surface-emerald': '#EDF5F1',
    'bg/surface-gold': '#FBF5E9',
    'brand/primary': '#1F5642',
    'brand/accent-gold': '#C4A46B',
    'brand/mint': '#8DCBB5',
    'text/primary': '#141917',
    'text/secondary': '#54605B',
    'text/tertiary': '#88938E',
    'text/on-primary': '#FFFFFF',
    'border/subtle': '#E6E1D6',
    'border/strong': '#CFC7B8',
    'status/success': '#1F7A53',
    'status/warning': '#C58B2B',
    'status/danger': '#C44536',
  },
  dark: {
    'bg/canvas': '#111513',
    'bg/surface': '#1A201D',
    'bg/surface-subtle': '#232B27',
    'bg/surface-emerald': '#182D25',
    'bg/surface-gold': '#2A2419',
    'brand/primary': '#8DCBB5',
    'brand/accent-gold': '#C4A46B',
    'brand/mint': '#8DCBB5',
    'text/primary': '#F4F1EA',
    'text/secondary': '#A6B1AC',
    'text/tertiary': '#6E7B75',
    'text/on-primary': '#111513',
    'border/subtle': '#2A332E',
    'border/strong': '#3B4741',
    'status/success': '#4AC28B',
    'status/warning': '#E2AA4B',
    'status/danger': '#E06B5D',
  },
};

const TAJWEED_RULES = {
  light: [
    ['إدغام', '#1F7A53'],
    ['إخفاء', '#2B6CB0'],
    ['إقلاب', '#B78A3E'],
    ['قلقلة', '#C44536'],
    ['مدّ', '#8B3A62'],
  ],
  dark: [
    ['إدغام', '#4AC28B'],
    ['إخفاء', '#63B3ED'],
    ['إقلاب', '#E8CFA0'],
    ['قلقلة', '#FC8181'],
    ['مدّ', '#D689B0'],
  ],
};

const CTX = {
  fonts: {
    regular: { family: 'Inter', style: 'Regular' },
    medium: { family: 'Inter', style: 'Medium' },
    semibold: { family: 'Inter', style: 'Semi Bold' },
    bold: { family: 'Inter', style: 'Bold' },
  },
  colorCollection: null,
  lightModeId: null,
  darkModeId: null,
  hasMultiMode: false,
  currentTheme: 'light',
  vars: {},
  darkVars: {},
  effects: {},
  pendingEffects: [],
};

// ----------------------------------------------------------------------------
// 2. SAFE ARABIC + ENGLISH FONT RESOLVER
// ----------------------------------------------------------------------------
async function resolveAndLoadFonts() {
  const available = await figma.listAvailableFontsAsync();
  const byFamily = {};
  for (const f of available) {
    if (!byFamily[f.fontName.family]) byFamily[f.fontName.family] = [];
    byFamily[f.fontName.family].push(f.fontName.style);
  }
  function pickStyle(styles, candidates) {
    for (const c of candidates) if (styles.includes(c)) return c;
    return styles[0] || 'Regular';
  }
  const priority = ['IBM Plex Sans Arabic', 'Cairo', 'Tajawal', 'Readex Pro', 'Noto Sans Arabic', 'Segoe UI', 'Inter'];
  let fam = 'Inter';
  for (const p of priority) {
    if (byFamily[p] && byFamily[p].length > 0) { fam = p; break; }
  }
  const st = byFamily[fam] || ['Regular'];
  CTX.fonts.regular = { family: fam, style: pickStyle(st, ['Regular', 'Normal', 'Book']) };
  CTX.fonts.medium = { family: fam, style: pickStyle(st, ['Medium', 'Regular']) };
  CTX.fonts.semibold = { family: fam, style: pickStyle(st, ['SemiBold', 'Semi Bold', 'Bold', 'Medium']) };
  CTX.fonts.bold = { family: fam, style: pickStyle(st, ['Bold', 'ExtraBold', 'Extra Bold', 'SemiBold']) };

  const unique = new Map();
  for (const fn of Object.values(CTX.fonts)) unique.set(fn.family + '::' + fn.style, fn);
  for (const fn of unique.values()) await figma.loadFontAsync(fn);
  return fam;
}

// ----------------------------------------------------------------------------
// 3. SVG LIBRARY (Approved Logo "القوس والهالة الهادئة" + Crisp Icons)
// ----------------------------------------------------------------------------
function logoSvg(bookColor, haloColor, size = 64, haloOpacity = 1, dotScale = 1) {
  const r = (4.5 * dotScale).toFixed(2);
  return `<svg width="${size}" height="${size}" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
    <path d="M16 32C16 23.1634 23.1634 16 32 16C40.8366 16 48 23.1634 48 32" stroke="${haloColor}" stroke-opacity="${haloOpacity}" stroke-width="5.5" stroke-linecap="round"/>
    <circle cx="32" cy="29" r="${r}" fill="${haloColor}" fill-opacity="${haloOpacity}"/>
    <path d="M11 35C11 33.3431 12.3431 32 14 32H25C28.3137 32 31 34.2 32 36.8C33 34.2 35.6863 32 39 32H50C51.6569 32 53 33.3431 53 35V46C53 47.6569 51.6569 49 50 49H38C35.2 49 33 50.6 32 52.5C31 50.6 28.8 49 26 49H14C12.3431 49 11 47.6569 11 46V35Z" fill="${bookColor}"/>
  </svg>`;
}

function createLogoNode(mode = 'light', size = 64, haloOpacity = 1, dotScale = 1) {
  let bookColor = '#1F5642';
  let haloColor = '#C4A46B';
  if (mode === 'dark') { bookColor = '#8DCBB5'; haloColor = '#C4A46B'; }
  else if (mode === 'onPrimary') { bookColor = '#FFFFFF'; haloColor = '#C4A46B'; }
  else if (mode === 'monoDark') { bookColor = '#141917'; haloColor = '#141917'; }
  else if (mode === 'monoLight') { bookColor = '#F4F1EA'; haloColor = '#F4F1EA'; }
  const node = figma.createNodeFromSvg(logoSvg(bookColor, haloColor, size, haloOpacity, dotScale));
  node.name = `Logo / ${mode}`;
  node.resize(size, size);
  return node;
}

const ICONS = {
  home: (c) => `<svg width="22" height="22" viewBox="0 0 24 24" fill="none"><path d="M3 10.5L12 3l9 7.5V20a1 1 0 0 1-1 1h-5.5v-6.5h-5V21H4a1 1 0 0 1-1-1v-9.5Z" stroke="${c}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  book: (c) => `<svg width="22" height="22" viewBox="0 0 24 24" fill="none"><path d="M2 5.5A2.5 2.5 0 0 1 4.5 3H10a3 3 0 0 1 2 1 3 3 0 0 1 2-1h5.5A2.5 2.5 0 0 1 22 5.5v13a1.5 1.5 0 0 1-1.5 1.5H14a2 2 0 0 0-2 2 2 2 0 0 0-2-2H3.5A1.5 1.5 0 0 1 2 18.5v-13Z" stroke="${c}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  sparkles: (c) => `<svg width="20" height="20" viewBox="0 0 24 24" fill="none"><path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3Z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/></svg>`,
  settings: (c) => `<svg width="20" height="20" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="3" stroke="${c}" stroke-width="1.8"/><path d="M12 3v2m0 14v2M4.9 4.9l1.4 1.4m11.4 11.4l1.4 1.4M3 12h2m14 0h2M4.9 19.1l1.4-1.4m11.4-11.4l1.4-1.4" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/></svg>`,
  mic: (c) => `<svg width="22" height="22" viewBox="0 0 24 24" fill="none"><rect x="9" y="3" width="6" height="11" rx="3" stroke="${c}" stroke-width="1.9"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3m-3 0h6" stroke="${c}" stroke-width="1.9" stroke-linecap="round"/></svg>`,
  play: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M7 5.5v13l11-6.5-11-6.5Z" fill="${c}"/></svg>`,
  check: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M5 13l4.5 4.5L19 7" stroke="${c}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  plus: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M12 5v14M5 12h14" stroke="${c}" stroke-width="2.2" stroke-linecap="round"/></svg>`,
  search: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><circle cx="11" cy="11" r="7" stroke="${c}" stroke-width="1.9"/><path d="M20 20l-3.5-3.5" stroke="${c}" stroke-width="1.9" stroke-linecap="round"/></svg>`,
  bookmark: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M6 4h12v17l-6-4-6 4V4Z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/></svg>`,
  chevronLeft: (c) => `<svg width="16" height="16" viewBox="0 0 24 24" fill="none"><path d="M15 6l-6 6 6 6" stroke="${c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  chevronRight: (c) => `<svg width="16" height="16" viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="${c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  bell: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M18 16H6l1.2-2V10a4.8 4.8 0 0 1 9.6 0v4L18 16Z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/><path d="M10 19a2 2 0 0 0 4 0" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/></svg>`,
  moon: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  globe: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.8"/><path d="M3 12h18M12 3a13 13 0 0 1 0 18M12 3a13 13 0 0 0 0 18" stroke="${c}" stroke-width="1.6"/></svg>`,
  refresh: (c) => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M21 12a9 9 0 0 1-15.5 6.3L3 16M3 12a9 9 0 0 1 15.5-6.3L21 8" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/></svg>`,
};

function iconNode(name, colorHex, size = 20) {
  const fn = ICONS[name] || ICONS.book;
  const node = figma.createNodeFromSvg(fn(colorHex));
  node.name = `icon/${name}`;
  node.resize(size, size);
  return node;
}

// ----------------------------------------------------------------------------
// 4. VARIABLES (FREE STARTER + PRO COMPATIBLE) & EFFECT STYLES
// ----------------------------------------------------------------------------
async function createTokensAndStyles() {
  const existingCols = await figma.variables.getLocalVariableCollectionsAsync();
  for (const name of ['Semantic Colors', 'Semantic Colors — Light', 'Semantic Colors — Dark', 'Spacing & Radius']) {
    const old = existingCols.find((c) => c.name === name);
    if (old) old.remove();
  }

  const colorCol = figma.variables.createVariableCollection('Semantic Colors');
  const lightModeId = colorCol.modes[0].modeId;
  colorCol.renameMode(lightModeId, 'Light');

  let darkModeId = null;
  let darkCol = null;
  let hasMultiMode = false;
  try {
    darkModeId = colorCol.addMode('Dark');
    hasMultiMode = true;
  } catch (_e) {
    colorCol.name = 'Semantic Colors — Light';
    darkCol = figma.variables.createVariableCollection('Semantic Colors — Dark');
    darkModeId = darkCol.modes[0].modeId;
    darkCol.renameMode(darkModeId, 'Dark');
    hasMultiMode = false;
  }

  CTX.colorCollection = colorCol;
  CTX.lightModeId = lightModeId;
  CTX.darkModeId = darkModeId;
  CTX.hasMultiMode = hasMultiMode;
  CTX.vars = {};
  CTX.darkVars = {};

  for (const key of Object.keys(PALETTE.light)) {
    const scope = key.startsWith('text/') ? ['TEXT_FILL'] : key.startsWith('border/') ? ['STROKE_COLOR'] : ['FRAME_FILL', 'SHAPE_FILL'];
    const v = figma.variables.createVariable(key, colorCol, 'COLOR');
    v.setValueForMode(lightModeId, hexToRgb(PALETTE.light[key]));
    if (hasMultiMode) {
      v.setValueForMode(darkModeId, hexToRgb(PALETTE.dark[key]));
      CTX.darkVars[key] = v;
    } else {
      const dv = figma.variables.createVariable(key, darkCol, 'COLOR');
      dv.setValueForMode(darkModeId, hexToRgb(PALETTE.dark[key]));
      dv.scopes = scope;
      CTX.darkVars[key] = dv;
    }
    v.scopes = scope;
    CTX.vars[key] = v;
  }

  const spaceCol = figma.variables.createVariableCollection('Spacing & Radius');
  const vm = spaceCol.modes[0].modeId;
  spaceCol.renameMode(vm, 'Value');
  const nums = { 'space/sm': 8, 'space/md': 12, 'space/lg': 16, 'space/xl': 20, 'radius/md': 14, 'radius/lg': 20, 'radius/full': 999 };
  for (const [k, val] of Object.entries(nums)) {
    const v = figma.variables.createVariable(k, spaceCol, 'FLOAT');
    v.setValueForMode(vm, val);
    v.scopes = k.startsWith('radius/') ? ['CORNER_RADIUS'] : ['GAP'];
  }

  const existingEffects = await figma.getLocalEffectStylesAsync();
  let cardShadow = existingEffects.find((e) => e.name === 'Shadow/Card') || figma.createEffectStyle();
  cardShadow.name = 'Shadow/Card';
  cardShadow.effects = [{ type: 'DROP_SHADOW', color: { r: 0.08, g: 0.1, b: 0.09, a: 0.06 }, offset: { x: 0, y: 6 }, radius: 18, spread: 0, visible: true, blendMode: 'NORMAL' }];
  CTX.effects.card = cardShadow;

  let phoneShadow = existingEffects.find((e) => e.name === 'Shadow/Phone') || figma.createEffectStyle();
  phoneShadow.name = 'Shadow/Phone';
  phoneShadow.effects = [{ type: 'DROP_SHADOW', color: { r: 0.05, g: 0.08, b: 0.07, a: 0.14 }, offset: { x: 0, y: 20 }, radius: 48, spread: -8, visible: true, blendMode: 'NORMAL' }];
  CTX.effects.phone = phoneShadow;
}

// ----------------------------------------------------------------------------
// 5. LAYOUT & PRIMITIVE BUILDERS
// ----------------------------------------------------------------------------
function getColorVar(tokenKey) {
  if (CTX.currentTheme === 'dark' && !CTX.hasMultiMode && CTX.darkVars[tokenKey]) return CTX.darkVars[tokenKey];
  return CTX.vars[tokenKey];
}

function bindFill(node, tokenKey, fallbackHex) {
  const v = getColorVar(tokenKey);
  const pal = CTX.currentTheme === 'dark' ? PALETTE.dark : PALETTE.light;
  if (v) {
    node.fills = [figma.variables.setBoundVariableForPaint({ type: 'SOLID', color: hexToRgb(fallbackHex || pal[tokenKey] || '#FFFFFF') }, 'color', v)];
  } else if (fallbackHex) {
    node.fills = solidPaint(fallbackHex);
  }
}

function bindStroke(node, tokenKey, weight = 1) {
  const v = getColorVar(tokenKey);
  const pal = CTX.currentTheme === 'dark' ? PALETTE.dark : PALETTE.light;
  if (v) {
    node.strokes = [figma.variables.setBoundVariableForPaint({ type: 'SOLID', color: hexToRgb(pal[tokenKey] || '#E6E1D6') }, 'color', v)];
    node.strokeWeight = weight;
  }
}

function vstack(name, gap = 12, padH = 0, padV = 0) {
  const f = figma.createFrame();
  f.name = name; f.layoutMode = 'VERTICAL';
  f.primaryAxisSizingMode = 'AUTO'; f.counterAxisSizingMode = 'AUTO';
  f.itemSpacing = gap; f.paddingLeft = padH; f.paddingRight = padH; f.paddingTop = padV; f.paddingBottom = padV;
  f.fills = [];
  return f;
}

function hstack(name, gap = 8, padH = 0, padV = 0) {
  const f = figma.createFrame();
  f.name = name; f.layoutMode = 'HORIZONTAL';
  f.primaryAxisSizingMode = 'AUTO'; f.counterAxisSizingMode = 'AUTO';
  f.counterAxisAlignItems = 'CENTER';
  f.itemSpacing = gap; f.paddingLeft = padH; f.paddingRight = padH; f.paddingTop = padV; f.paddingBottom = padV;
  f.fills = [];
  return f;
}

function appendRTL(rowFrame, children) {
  for (let i = children.length - 1; i >= 0; i--) rowFrame.appendChild(children[i]);
}

function txt(content, opts = {}) {
  const t = figma.createText();
  t.fontName = CTX.fonts[opts.weight || 'regular'] || CTX.fonts.regular;
  t.fontSize = opts.size || 14;
  t.characters = String(content);
  t.textAlignHorizontal = opts.align || 'RIGHT';
  if (opts.lineHeight) t.lineHeight = { unit: 'PIXELS', value: opts.lineHeight };
  if (opts.token) bindFill(t, opts.token);
  else if (opts.color) t.fills = solidPaint(opts.color, opts.opacity ?? 1);
  else bindFill(t, 'text/primary');
  if (opts.wrap) t.textAutoResize = 'HEIGHT';
  return t;
}

function card(name, opts = {}) {
  const c = vstack(name, opts.gap ?? 12, opts.padH ?? 16, opts.padV ?? 16);
  c.cornerRadius = opts.radius ?? 20;
  bindFill(c, opts.bg || 'bg/surface');
  if (opts.border !== false) bindStroke(c, opts.borderToken || 'border/subtle', 1);
  if (opts.shadow && CTX.effects.card) CTX.pendingEffects.push({ node: c, styleId: CTX.effects.card.id });
  return c;
}

function btn(label, variant = 'primary', opts = {}) {
  const b = hstack(`Button / ${variant}`, 8, opts.padH ?? 18, opts.padV ?? 13);
  b.primaryAxisAlignItems = 'CENTER'; b.counterAxisAlignItems = 'CENTER';
  b.cornerRadius = opts.radius ?? 14;
  let textToken = 'text/on-primary';
  let icHex = opts.isDark ? '#111513' : '#FFFFFF';
  if (variant === 'primary') bindFill(b, 'brand/primary');
  else if (variant === 'secondary') { bindFill(b, 'bg/surface-emerald'); textToken = 'brand/primary'; icHex = opts.isDark ? '#8DCBB5' : '#1F5642'; }
  else if (variant === 'gold') { bindFill(b, 'brand/accent-gold'); textToken = 'text/on-primary'; icHex = '#FFFFFF'; }
  else { b.fills = []; bindStroke(b, 'border/strong', 1); textToken = 'text/primary'; icHex = opts.isDark ? '#F4F1EA' : '#141917'; }
  const parts = [];
  if (opts.icon) parts.push(iconNode(opts.icon, icHex, 18));
  parts.push(txt(label, { size: opts.size || 14, weight: 'bold', align: 'CENTER', token: textToken }));
  if (opts.ltr) { for (const p of parts) b.appendChild(p); } else appendRTL(b, parts);
  return b;
}

function pill(label, bgToken = 'bg/surface-gold', textToken = 'brand/accent-gold', iconName = null, iconHex = '#C4A46B', ltr = false) {
  const p = hstack('Pill', 6, 10, 5);
  p.cornerRadius = 999; bindFill(p, bgToken);
  const parts = [];
  if (iconName) parts.push(iconNode(iconName, iconHex, 14));
  parts.push(txt(label, { size: 11, weight: 'semibold', token: textToken, align: 'CENTER' }));
  if (ltr) { for (const x of parts) p.appendChild(x); } else appendRTL(p, parts);
  return p;
}

function progressBar(percent, width = 310, height = 8, fillToken = 'brand/primary', ltr = false) {
  const track = figma.createFrame();
  track.resize(width, height); track.cornerRadius = 99; bindFill(track, 'bg/surface-subtle');
  const fill = figma.createFrame();
  const fw = Math.max(12, Math.round((width * percent) / 100));
  fill.resize(fw, height); fill.cornerRadius = 99; bindFill(fill, fillToken);
  fill.x = ltr ? 0 : width - fw; fill.y = 0;
  track.appendChild(fill);
  return track;
}

function tajweedLegendStrip(isDark, ltr = false) {
  const strip = hstack('Tajweed Legend', 6, 10, 7);
  strip.cornerRadius = 12; bindFill(strip, 'bg/surface-subtle');
  const rules = ltr
    ? [['Idgham', isDark ? '#4AC28B' : '#1F7A53'], ['Ikhfa', isDark ? '#63B3ED' : '#2B6CB0'], ['Iqlab', '#C4A46B'], ['Qalqalah', isDark ? '#FC8181' : '#C44536'], ['Madd', isDark ? '#D689B0' : '#8B3A62']]
    : (isDark ? TAJWEED_RULES.dark : TAJWEED_RULES.light);
  const items = rules.map(([lbl, hex]) => {
    const it = hstack(lbl, 4, 0, 0);
    const d = figma.createFrame(); d.resize(8, 8); d.cornerRadius = 99; d.fills = solidPaint(hex);
    if (ltr) { it.appendChild(d); it.appendChild(txt(lbl, { size: 10, weight: 'bold', color: hex, align: 'LEFT' })); }
    else appendRTL(it, [d, txt(lbl, { size: 10, weight: 'bold', color: hex })]);
    return it;
  });
  if (ltr) { for (const x of items) strip.appendChild(x); } else appendRTL(strip, items);
  return strip;
}

// ----------------------------------------------------------------------------
// 6. PHONE SHELL, STATUS BAR & CLEAN 4-TAB BOTTOM NAVIGATION (AR + EN)
// ----------------------------------------------------------------------------
function buildStatusBar(isDark = false) {
  const bar = hstack('Status Bar (iOS)', 0, 24, 14);
  bar.resize(390, 48); bar.primaryAxisSizingMode = 'FIXED'; bar.counterAxisSizingMode = 'FIXED';
  bar.primaryAxisAlignItems = 'SPACE_BETWEEN'; bar.counterAxisAlignItems = 'CENTER';
  const time = txt('9:41', { size: 14, weight: 'bold', align: 'LEFT', token: 'text/primary' });
  const island = figma.createFrame(); island.resize(96, 26); island.cornerRadius = 20; island.fills = solidPaint('#0A0D0C');
  const c = isDark ? '#F4F1EA' : '#141917';
  const batt = figma.createFrame(); batt.resize(22, 11); batt.cornerRadius = 3; batt.fills = []; batt.strokes = solidPaint(c, 0.85); batt.strokeWeight = 1.2;
  const bf = figma.createFrame(); bf.resize(16, 7); bf.cornerRadius = 1.5; bf.fills = solidPaint(c); bf.x = 2; bf.y = 2;
  batt.appendChild(bf);
  bar.appendChild(time); bar.appendChild(island); bar.appendChild(batt);
  return bar;
}

function buildTabBar(activeKey = 'home', isDark = false, isLTR = false) {
  const bar = hstack(isLTR ? 'Bottom Tab Bar (EN)' : 'Bottom Tab Bar (AR)', 0, 16, 10);
  bar.resize(390, 74); bar.primaryAxisSizingMode = 'FIXED'; bar.counterAxisSizingMode = 'FIXED';
  bar.primaryAxisAlignItems = 'SPACE_BETWEEN'; bar.counterAxisAlignItems = 'CENTER';
  bindFill(bar, 'bg/surface'); bindStroke(bar, 'border/subtle', 1);

  const tabs = isLTR
    ? [{ key: 'home', label: 'Home', icon: 'home' }, { key: 'mushaf', label: 'Mushaf', icon: 'book' }, { key: 'adhkar', label: 'Adhkar', icon: 'sparkles' }, { key: 'settings', label: 'Settings', icon: 'settings' }]
    : [{ key: 'home', label: 'الرئيسية', icon: 'home' }, { key: 'mushaf', label: 'المصحف', icon: 'book' }, { key: 'adhkar', label: 'الأذكار', icon: 'sparkles' }, { key: 'settings', label: 'الإعدادات', icon: 'settings' }];

  const activeHex = isDark ? '#8DCBB5' : '#1F5642';
  const mutedHex = isDark ? '#6E7B75' : '#88938E';

  const items = tabs.map((t) => {
    const isAct = t.key === activeKey;
    const item = vstack(`Tab/${t.key}`, 4, 8, 4);
    item.resize(82, 48); item.primaryAxisSizingMode = 'FIXED'; item.counterAxisSizingMode = 'FIXED';
    item.primaryAxisAlignItems = 'CENTER'; item.counterAxisAlignItems = 'CENTER';
    item.appendChild(iconNode(t.icon, isAct ? activeHex : mutedHex, 20));
    item.appendChild(txt(t.label, { size: 11, weight: isAct ? 'bold' : 'medium', align: 'CENTER', token: isAct ? 'brand/primary' : 'text/tertiary' }));
    return item;
  });

  if (isLTR) { for (const x of items) bar.appendChild(x); } else appendRTL(bar, items);
  return bar;
}

function createPhoneScreen(title, x, y, opts = {}) {
  const isDark = !!opts.dark;
  const isLTR = !!opts.ltr;
  const group = vstack(`Screen / ${title}`, 14, 0, 0);
  group.x = x; group.y = y;

  CTX.currentTheme = 'light';
  const header = hstack('Screen Label', 8, 4, 0);
  const badge = pill((isLTR ? 'EN • ' : 'AR • ') + (isDark ? 'Dark' : 'Light'), isDark ? 'bg/surface-emerald' : 'bg/surface-subtle', 'text/secondary', null, '#C4A46B', isLTR);
  const titleTxt = txt(title, { size: 14, weight: 'bold', color: '#141917', align: isLTR ? 'LEFT' : 'RIGHT' });
  if (isLTR) { header.appendChild(titleTxt); header.appendChild(badge); } else appendRTL(header, [titleTxt, badge]);
  group.appendChild(header); header.layoutSizingHorizontal = 'FILL';

  CTX.currentTheme = isDark ? 'dark' : 'light';
  const phone = figma.createFrame();
  phone.name = title; phone.resize(390, 844); phone.cornerRadius = 42; phone.clipsContent = true;
  phone.layoutMode = 'VERTICAL'; phone.primaryAxisSizingMode = 'FIXED'; phone.counterAxisSizingMode = 'FIXED'; phone.itemSpacing = 0;
  bindFill(phone, 'bg/canvas'); bindStroke(phone, 'border/subtle', 1.5);
  if (CTX.effects.phone) CTX.pendingEffects.push({ node: phone, styleId: CTX.effects.phone.id });
  if (CTX.hasMultiMode && CTX.colorCollection) {
    phone.setExplicitVariableModeForCollection(CTX.colorCollection, isDark ? CTX.darkModeId : CTX.lightModeId);
  }

  phone.appendChild(buildStatusBar(isDark));
  const body = vstack('Content', opts.gap ?? 14, opts.padH ?? 20, opts.padV ?? 12);
  phone.appendChild(body);
  body.layoutSizingHorizontal = 'FILL'; body.layoutSizingVertical = 'FILL';
  if (opts.activeTab) phone.appendChild(buildTabBar(opts.activeTab, isDark, isLTR));

  group.appendChild(phone);
  return { group, phone, body };
}

function sectionHeader(title, subtitle, ltr = false) {
  const wrap = vstack('Section Header', 6, 0, 0);
  wrap.x = 0; wrap.y = 0;
  wrap.appendChild(txt(title, { size: 30, weight: 'bold', color: '#141917', align: ltr ? 'LEFT' : 'RIGHT' }));
  wrap.appendChild(txt(subtitle, { size: 15, color: '#54605B', align: ltr ? 'LEFT' : 'RIGHT' }));
  return wrap;
}

// ----------------------------------------------------------------------------
// 7. ROW 0 — COVER & APPROVED BRAND IDENTITY
// ----------------------------------------------------------------------------
async function buildCoverAndBrand(page) {
  CTX.currentTheme = 'light';
  const cover = vstack('Cover Card', 26, 68, 60);
  cover.resize(1520, 560); cover.primaryAxisSizingMode = 'FIXED'; cover.counterAxisSizingMode = 'FIXED';
  cover.primaryAxisAlignItems = 'CENTER'; cover.counterAxisAlignItems = 'MAX';
  cover.cornerRadius = 36; cover.fills = solidPaint('#142B22');
  cover.x = 0; cover.y = 0;

  const topRow = hstack('Cover Top', 20, 0, 0);
  const logoBadge = hstack('Logo Badge', 0, 18, 18);
  logoBadge.cornerRadius = 24; logoBadge.fills = solidPaint('#1F5642');
  logoBadge.strokes = solidPaint('#C4A46B', 0.45); logoBadge.strokeWeight = 1.5;
  logoBadge.appendChild(createLogoNode('onPrimary', 54));
  const tag = hstack('Tag', 8, 16, 8); tag.cornerRadius = 999; tag.fills = solidPaint('#C4A46B', 0.18);
  tag.appendChild(txt('الإصدار الأول v1 • بسيط، مباشر، وفاخر • AR & EN • Light & Dark', { size: 14, weight: 'semibold', color: '#E8CFA0' }));
  appendRTL(topRow, [logoBadge, tag]);
  cover.appendChild(topRow);

  cover.appendChild(txt('طمأنينة — المصحف التفاعلي والأذكار الذكية', { size: 50, weight: 'bold', color: '#FAF8F4', align: 'RIGHT' }));
  cover.appendChild(txt('مصحف ملوّن بأحكام التجويد مع تكبير الخط والترديد وراء الشيخ + عدّاد أذكار ذكي ينتقل تلقائياً مع سجل يومي.', { size: 21, color: '#B6CEC4', align: 'RIGHT' }));

  const metaRow = hstack('Meta', 20, 0, 0);
  const stats = [
    ['٤١ موبايل + ٤ تابلت', 'عربي RTL + إنجليزي LTR'],
    ['٣ أوضاع ذكية', 'طفل (نقاط وهدايا) • شباب • كبار السن'],
    ['المصحف', 'صفحة + صفحتين تابلت + تجويد'],
    ['الأذكار + v2', 'عدّاد تلقائي + عائلة ومجموعات'],
  ];
  const sNodes = stats.map(([v, l]) => {
    const s = vstack('S', 4, 20, 14); s.cornerRadius = 16; s.fills = solidPaint('#FFFFFF', 0.07); s.counterAxisAlignItems = 'MAX';
    s.appendChild(txt(v, { size: 20, weight: 'bold', color: '#C4A46B' }));
    s.appendChild(txt(l, { size: 13, color: '#D6E4DD' }));
    return s;
  });
  appendRTL(metaRow, sNodes);
  cover.appendChild(metaRow);
  page.appendChild(cover);

  // Approved Logo + Loading Indicator Compact Showcase
  const brandSec = card('Brand / Logo, Loading & Colors', { padH: 36, padV: 32, gap: 24, radius: 28, shadow: true });
  brandSec.resize(1520, 100); brandSec.counterAxisSizingMode = 'FIXED'; brandSec.counterAxisAlignItems = 'MAX';
  brandSec.x = 0; brandSec.y = 600;

  brandSec.appendChild(txt('الشعار المعتمد (القوس والهالة الهادئة) ومؤشر التحميل الهادئ (Live + Reduced Motion)', { size: 22, weight: 'bold' }));

  const logoRow = hstack('Logos', 20, 0, 0);
  const variants = [
    { lbl: 'فاتح', bg: '#FAF8F4', mode: 'light', b: '#E6E1D6', dark: false },
    { lbl: 'داكن', bg: '#111513', mode: 'dark', b: '#2A332E', dark: true },
    { lbl: 'أيقونة زمردية', bg: '#1F5642', mode: 'onPrimary', b: '#1F5642', dark: true, sq: true },
    { lbl: 'ثابت (Reduced Motion)', bg: '#FAF8F4', mode: 'light', b: '#E6E1D6', dark: false },
    { lbl: 'تنفّس 0% (×0.85)', bg: '#FAF8F4', mode: 'light', b: '#E6E1D6', dark: false, op: 0.35, sc: 0.85 },
    { lbl: 'تنفّس 50% (×1.18)', bg: '#FAF8F4', mode: 'light', b: '#E6E1D6', dark: false, op: 1.0, sc: 1.18 },
  ];
  const vNodes = variants.map((v) => {
    const box = vstack(v.lbl, 10, 16, 18);
    box.resize(224, 152); box.primaryAxisSizingMode = 'FIXED'; box.counterAxisSizingMode = 'FIXED';
    box.primaryAxisAlignItems = 'CENTER'; box.counterAxisAlignItems = 'CENTER';
    box.cornerRadius = v.sq ? 34 : 20; box.fills = solidPaint(v.bg); box.strokes = solidPaint(v.b); box.strokeWeight = 1.2;
    box.appendChild(createLogoNode(v.mode, 64, v.op ?? 1, v.sc ?? 1));
    box.appendChild(txt(v.lbl, { size: 12, weight: 'semibold', color: v.dark ? '#F4F1EA' : '#36413C', align: 'CENTER' }));
    return box;
  });
  appendRTL(logoRow, vNodes);
  brandSec.appendChild(logoRow);

  // Tajweed 5-Color System + Core Palette
  const palRow = hstack('Palette + Tajweed', 14, 0, 0);
  const swatches = [
    ['خلفية فاتح', '#FAF8F4', false], ['خلفية داكن', '#111513', true], ['زمردي أساسي', '#1F5642', true],
    ['نعناعي داكن', '#8DCBB5', false], ['ذهبي الهالة', '#C4A46B', true],
    ['تجويد: إدغام', '#1F7A53', true], ['تجويد: إخفاء', '#2B6CB0', true], ['تجويد: قلقلة', '#C44536', true], ['تجويد: مدّ', '#8B3A62', true],
  ];
  const swNodes = swatches.map(([lbl, hex, lightTxt]) => {
    const sw = vstack(lbl, 4, 12, 12);
    sw.resize(148, 72); sw.primaryAxisSizingMode = 'FIXED'; sw.counterAxisSizingMode = 'FIXED';
    sw.primaryAxisAlignItems = 'CENTER'; sw.counterAxisAlignItems = 'MAX';
    sw.cornerRadius = 14; sw.fills = solidPaint(hex); sw.strokes = solidPaint('#000000', 0.08);
    sw.appendChild(txt(lbl, { size: 12, weight: 'bold', color: lightTxt ? '#FFFFFF' : '#141917' }));
    sw.appendChild(txt(hex, { size: 11, color: lightTxt ? '#E6ECE9' : '#54605B' }));
    return sw;
  });
  appendRTL(palRow, swNodes);
  brandSec.appendChild(palRow);
  page.appendChild(brandSec);
}

// ----------------------------------------------------------------------------
// 8. ROW 1 — FOCUSED DESIGN SYSTEM & COMPONENTS
// ----------------------------------------------------------------------------
async function buildDesignSystemRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader('01 — نظام التصميم والمكونات الأساسية (Design System)', 'أزرار، شريط التنقل البسيط (4 تبويبات عربي/إنجليزي)، أدوات التحكم في الخط والتجويد.', false));

  function makeComp(name, child, x, y) {
    const c = figma.createComponent();
    c.name = name; c.layoutMode = 'VERTICAL'; c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'AUTO'; c.fills = [];
    c.x = x; c.y = y; c.appendChild(child);
    page.appendChild(c);
    return c;
  }

  makeComp('Button / Primary', btn('أكمل القراءة الآن', 'primary', { icon: 'book' }), 0, 100);
  makeComp('Button / Secondary', btn('ابدأ الأذكار', 'secondary', { icon: 'sparkles' }), 230, 100);
  makeComp('Button / Gold', btn('الترديد وراء الشيخ', 'gold', { icon: 'mic' }), 430, 100);
  makeComp('Button / Ghost', btn('إعدادات القراءة', 'ghost'), 660, 100);
  makeComp('Tajweed / Legend Strip', tajweedLegendStrip(false, false), 860, 106);

  makeComp('Nav / 4-Tab Bar (AR Light)', buildTabBar('mushaf', false, false), 0, 185);
  makeComp('Nav / 4-Tab Bar (EN Light)', buildTabBar('mushaf', false, true), 420, 185);
}

// ----------------------------------------------------------------------------
// 9. ROW 2 — ENTRY & HOME (5 SCREENS — ZERO FORCED LOGIN)
// ----------------------------------------------------------------------------
async function buildEntryAndHomeRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader('02 — البداية، الأوضاع الذكية (طفل / شباب / كبار السن)، والرئيسية (8 شاشات)', 'إعداد سريع في خطوتين بدون تسجيل حساب، مع تكيّف تلقائي للتصميم والخط والصوت والأذكار حسب الفئة العمرية.', false));

  const GAP_X = 460;
  const Y = 105;

  // 01 Splash Light
  {
    const { group, body } = createPhoneScreen('01 — شاشة البداية (فاتح)', 0, Y, { dark: false });
    body.primaryAxisAlignItems = 'CENTER'; body.counterAxisAlignItems = 'CENTER'; body.itemSpacing = 18;
    body.appendChild(createLogoNode('light', 112));
    body.appendChild(txt('طمأنينة', { size: 32, weight: 'bold', align: 'CENTER', token: 'brand/primary' }));
    body.appendChild(txt('القرآن الكريم والأذكار اليومية بهدوء وبساطة', { size: 14, token: 'text/secondary', align: 'CENTER' }));
    page.appendChild(group);
  }

  // 01b Splash Dark
  {
    const { group, body } = createPhoneScreen('01b — شاشة البداية (داكن)', GAP_X, Y, { dark: true });
    body.primaryAxisAlignItems = 'CENTER'; body.counterAxisAlignItems = 'CENTER'; body.itemSpacing = 18;
    body.appendChild(createLogoNode('dark', 112));
    body.appendChild(txt('طمأنينة', { size: 32, weight: 'bold', align: 'CENTER', token: 'brand/primary' }));
    body.appendChild(txt('القرآن الكريم والأذكار اليومية بهدوء وبساطة', { size: 14, token: 'text/secondary', align: 'CENTER' }));
    page.appendChild(group);
  }

  // 02 Instant 1-Step Setup (Language + Theme -> Start Immediately!)
  {
    const { group, body } = createPhoneScreen('02 — إعداد سريع (بدون تسجيل حساب)', GAP_X * 2, Y, { dark: false, gap: 18 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('Top', 18, 0, 12);
    top.counterAxisAlignItems = 'CENTER';
    top.appendChild(createLogoNode('light', 68));
    top.appendChild(txt('أهلاً بك في طمأنينة', { size: 24, weight: 'bold', align: 'CENTER' }));
    const sub = txt('اختر لغتك ومظهرك المفضّل وابدأ فوراً — بدون تسجيل دخول أو خطوات معقدة.', { size: 13, token: 'text/secondary', align: 'CENTER', lineHeight: 21, wrap: true });
    top.appendChild(sub); sub.layoutSizingHorizontal = 'FILL';

    // Language Choice
    const lCard = card('Lang', { padH: 16, padV: 14, gap: 10, radius: 18 });
    lCard.counterAxisAlignItems = 'MAX';
    lCard.appendChild(txt('لغة التطبيق', { size: 13, weight: 'bold', token: 'text/secondary' }));
    const lRow = hstack('LR', 10, 0, 0);
    const ar = card('AR', { bg: 'bg/surface-emerald', padH: 12, padV: 12, gap: 2, radius: 14, borderToken: 'brand/primary' });
    ar.strokeWeight = 2; ar.counterAxisAlignItems = 'CENTER';
    ar.appendChild(txt('العربية', { size: 15, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    const en = card('EN', { bg: 'bg/canvas', padH: 12, padV: 12, gap: 2, radius: 14 });
    en.counterAxisAlignItems = 'CENTER';
    en.appendChild(txt('English', { size: 15, weight: 'bold', align: 'CENTER' }));
    appendRTL(lRow, [ar, en]); ar.layoutSizingHorizontal = 'FILL'; en.layoutSizingHorizontal = 'FILL';
    lCard.appendChild(lRow); lRow.layoutSizingHorizontal = 'FILL';
    top.appendChild(lCard); lCard.layoutSizingHorizontal = 'FILL';

    // Theme Choice
    const tCard = card('Theme', { padH: 16, padV: 14, gap: 10, radius: 18 });
    tCard.counterAxisAlignItems = 'MAX';
    tCard.appendChild(txt('مظهر القراءة المفضّل', { size: 13, weight: 'bold', token: 'text/secondary' }));
    const tRow = hstack('TR', 10, 0, 0);
    const lt = card('Light', { bg: 'bg/surface-emerald', padH: 12, padV: 12, gap: 2, radius: 14, borderToken: 'brand/primary' });
    lt.strokeWeight = 2; lt.counterAxisAlignItems = 'CENTER';
    lt.appendChild(txt('فاتح (ورق دافئ)', { size: 13, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    const dk = card('Dark', { bg: 'bg/canvas', padH: 12, padV: 12, gap: 2, radius: 14 });
    dk.counterAxisAlignItems = 'CENTER';
    dk.appendChild(txt('داكن (ليلي مريح)', { size: 13, weight: 'bold', align: 'CENTER' }));
    appendRTL(tRow, [lt, dk]); lt.layoutSizingHorizontal = 'FILL'; dk.layoutSizingHorizontal = 'FILL';
    tCard.appendChild(tRow); tRow.layoutSizingHorizontal = 'FILL';
    top.appendChild(tCard); tCard.layoutSizingHorizontal = 'FILL';

    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';
    const startBtn = btn('التالي — تخصيص تجربة القراءة', 'primary', { icon: 'book' });
    body.appendChild(startBtn); startBtn.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 02b Adaptive Persona Selector ("لمن هذا التطبيق؟ — طفل / شباب / كبار السن")
  {
    const { group, body } = createPhoneScreen('02b — اختيار وضع الاستخدام (طفل / شباب / كبار السن)', GAP_X * 3, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('Persona', 12, 0, 6); top.counterAxisAlignItems = 'MAX';
    top.appendChild(pill('تخصيص تلقائي للتجربة والتصميم', 'bg/surface-gold', 'brand/accent-gold', 'sparkles', '#C4A46B'));
    top.appendChild(txt('كيف تفضّل تجربة طمأنينة؟', { size: 21, weight: 'bold' }));
    const sub = txt('يضبط التطبيق حجم الخط، أسلوب العرض، صوت الترديد، والأذكار تلقائياً — ويمكنك تغييره في أي وقت.', { size: 12, token: 'text/secondary', lineHeight: 19, wrap: true });
    top.appendChild(sub); sub.layoutSizingHorizontal = 'FILL';

    const personas = [
      {
        title: 'وضع الطفل (براعم القرآن)',
        desc: 'المصحف المعلّم (المنشاوي) • آية بآية بخط كبير • ترديد ٣× مع نجوم تشجيعية • أذكار قصيرة وممتعة.',
        tag: 'مناسب للأطفال',
        sel: false,
      },
      {
        title: 'وضع الشباب والبالغين (متوازن)',
        desc: 'الواجهة الكاملة المتوازنة • تبديل حر بين آية بآية والصفحة • تجويد ملوّن • أذكار مخصصة وسجل يومي.',
        tag: 'الوضع القياسي ✓',
        sel: true,
      },
      {
        title: 'وضع كبار السن (قراءة مريحة جداً)',
        desc: 'خط ضخم عالي التباين (32px+) • أزرار كبيرة وواضحة بدون أي تعقيد • عدّاد تسبيح يملأ الشاشة.',
        tag: 'خط ضخم وتبسيط عالٍ',
        sel: false,
      },
    ];
    for (const p of personas) {
      const pc = card(p.title, { bg: p.sel ? 'bg/surface-emerald' : 'bg/surface', padH: 15, padV: 13, gap: 6, radius: 18, borderToken: p.sel ? 'brand/primary' : 'border/subtle' });
      if (p.sel) pc.strokeWeight = 2;
      const hr = hstack('HR', 8, 0, 0); hr.primaryAxisAlignItems = 'SPACE_BETWEEN';
      appendRTL(hr, [txt(p.title, { size: 14, weight: 'bold', token: p.sel ? 'brand/primary' : 'text/primary' }), pill(p.tag, p.sel ? 'bg/surface' : 'bg/surface-subtle', p.sel ? 'brand/primary' : 'text/secondary')]);
      pc.appendChild(hr); hr.layoutSizingHorizontal = 'FILL';
      const dt = txt(p.desc, { size: 11, token: 'text/secondary', lineHeight: 18, wrap: true });
      pc.appendChild(dt); dt.layoutSizingHorizontal = 'FILL';
      top.appendChild(pc); pc.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const goBtn = btn('ابدأ الآن بهذا الوضع', 'primary', { icon: 'check' });
    body.appendChild(goBtn); goBtn.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 03 & 03b Home Dashboard (Light & Dark — Standard Youth/Adults Mode)
  function populateHome(body, isDark) {
    const icHex = isDark ? '#8DCBB5' : '#1F5642';

    // Greeting
    const top = hstack('Top', 10, 0, 4); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const g = vstack('G', 2, 0, 0); g.counterAxisAlignItems = 'MAX';
    g.appendChild(txt('السلام عليكم', { size: 22, weight: 'bold' }));
    g.appendChild(txt('الخميس • ٢٦ جمادى الآخرة', { size: 12, token: 'text/secondary' }));
    appendRTL(top, [g, createLogoNode(isDark ? 'dark' : 'light', 36)]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    // Pillar 1 Card: Continue Reading Mushaf
    const mCard = card('Continue Reading', { padH: 18, padV: 18, gap: 12, radius: 22, shadow: !isDark });
    mCard.counterAxisAlignItems = 'MAX';
    const mh = hstack('MH', 8, 0, 0); mh.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(mh, [pill('المصحف الشريف • تجويد ملوّن', 'bg/surface-emerald', 'brand/primary', 'book', icHex), txt('ص ٥٦٢', { size: 12, weight: 'bold', token: 'brand/accent-gold' })]);
    mCard.appendChild(mh); mh.layoutSizingHorizontal = 'FILL';
    mCard.appendChild(txt('أكمل القراءة: سورة الملك', { size: 19, weight: 'bold' }));
    mCard.appendChild(txt('توقفت عند الآية ٤ • وضع آية بآية • الشيخ الحصري', { size: 12, token: 'text/secondary' }));
    const mBtn = btn('افتح المصحف الآن', 'primary', { icon: 'book', isDark });
    mCard.appendChild(mBtn); mBtn.layoutSizingHorizontal = 'FILL';
    body.appendChild(mCard); mCard.layoutSizingHorizontal = 'FILL';

    // Pillar 2 Card: Today's Adhkar Progress
    const aCard = card('Today Adhkar', { bg: 'bg/surface-gold', padH: 18, padV: 16, gap: 10, radius: 20 });
    aCard.counterAxisAlignItems = 'MAX';
    const ah = hstack('AH', 8, 0, 0); ah.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(ah, [txt('أذكارك اليوم', { size: 16, weight: 'bold' }), txt('٣٦٥ / ٥٠٠ ذكر', { size: 14, weight: 'bold', token: 'brand/primary' })]);
    aCard.appendChild(ah); ah.layoutSizingHorizontal = 'FILL';
    aCard.appendChild(progressBar(73, 314, 8));
    const aBtn = btn('أكمل التسبيح التلقائي', 'secondary', { icon: 'sparkles', isDark });
    aCard.appendChild(aBtn); aBtn.layoutSizingHorizontal = 'FILL';
    body.appendChild(aCard); aCard.layoutSizingHorizontal = 'FILL';

    // Quick Direct Shortcuts Row
    const qRow = hstack('Quick', 10, 0, 0);
    const q1 = card('Q1', { padH: 14, padV: 14, gap: 4, radius: 16 });
    q1.counterAxisAlignItems = 'MAX';
    q1.appendChild(txt('أذكار الصباح', { size: 14, weight: 'bold' }));
    q1.appendChild(txt('أنجزت اليوم ✓', { size: 11, token: 'status/success' }));
    const q2 = card('Q2', { padH: 14, padV: 14, gap: 4, radius: 16 });
    q2.counterAxisAlignItems = 'MAX';
    q2.appendChild(txt('أذكار المساء', { size: 14, weight: 'bold' }));
    q2.appendChild(txt('١٢ ذكراً • ابدأ', { size: 11, token: 'brand/accent-gold' }));
    appendRTL(qRow, [q1, q2]); q1.layoutSizingHorizontal = 'FILL'; q2.layoutSizingHorizontal = 'FILL';
    body.appendChild(qRow); qRow.layoutSizingHorizontal = 'FILL';

    // Calm Daily Summary Footer Strip (eliminates bottom dead space with useful UX!)
    const foot = card('Daily Pulse', { bg: 'bg/surface-subtle', padH: 14, padV: 12, gap: 6, radius: 16 });
    const fr = hstack('FR', 8, 0, 0); fr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(fr, [
      txt('إنجازك اليوم', { size: 12, weight: 'bold', token: 'brand/primary' }),
      txt('١٥ دقيقة قراءة  •  ٤٦٥ ذكراً  •  ٧ أيام متتالية', { size: 11, token: 'text/secondary' }),
    ]);
    foot.appendChild(fr); fr.layoutSizingHorizontal = 'FILL';
    body.appendChild(foot); foot.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('03 — الرئيسية: وضع الشباب (فاتح)', GAP_X * 4, Y, { dark: false, activeTab: 'home', gap: 14 });
    populateHome(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('03b — الرئيسية: وضع الشباب (داكن)', GAP_X * 5, Y, { dark: true, activeTab: 'home', gap: 14 });
    populateHome(body, true);
    page.appendChild(group);
  }

  // 03-Kids: Kids Mode Adapted Experience ("واجهة وضع الطفل")
  {
    const { group, body } = createPhoneScreen('03c — واجهة وضع الطفل (براعم القرآن)', GAP_X * 6, Y, { dark: false, activeTab: 'home', gap: 14 });

    const top = hstack('KidsTop', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(top, [txt('أهلاً يا بطل! 🌟', { size: 22, weight: 'bold', token: 'brand/primary' }), pill('١٢ نجمة اليوم ⭐', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    // Big Friendly Kids Mushaf Card (Al-Minshawi Kids Repeat)
    const km = card('Kids Mushaf', { bg: 'bg/surface-emerald', padH: 18, padV: 18, gap: 12, radius: 24, borderToken: 'brand/primary' });
    km.strokeWeight = 1.5; km.counterAxisAlignItems = 'MAX';
    km.appendChild(pill('المصحف المعلّم • ترديد الأطفال ٣×', 'bg/surface', 'brand/primary', 'mic', '#1F5642'));
    km.appendChild(txt('سورة الإخلاص (آية بآية)', { size: 20, weight: 'bold' }));
    km.appendChild(txt('الشيخ المنشاوي يقرأ وأنت تردّد خلفه بخط كبير وملوّن!', { size: 13, token: 'text/secondary', wrap: true }));
    const kb = btn('اسمع وردّد الآن', 'primary', { icon: 'play', size: 16, padV: 16, radius: 18 });
    km.appendChild(kb); kb.layoutSizingHorizontal = 'FILL';
    body.appendChild(km); km.layoutSizingHorizontal = 'FILL';

    // Short Fun Kids Adhkar Card
    const ka = card('Kids Adhkar', { bg: 'bg/surface-gold', padH: 18, padV: 18, gap: 10, radius: 24 });
    ka.counterAxisAlignItems = 'MAX';
    ka.appendChild(txt('أذكاري السهلة (٥ من ٧) ✨', { size: 18, weight: 'bold' }));
    ka.appendChild(progressBar(72, 314, 12, 'brand/accent-gold'));
    const kab = btn('سبّح واضغط الدائرة (سبحان الله)', 'gold', { icon: 'sparkles', size: 15, padV: 15, radius: 18 });
    ka.appendChild(kab); kab.layoutSizingHorizontal = 'FILL';
    body.appendChild(ka); ka.layoutSizingHorizontal = 'FILL';

    // Kids Gift Motivation Strip at bottom of Kids Home
    const kg = card('Kids Gift Hint', { bg: 'bg/surface', padH: 16, padV: 14, gap: 8, radius: 20, shadow: true });
    const kgr = hstack('KGR', 8, 0, 0); kgr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(kgr, [
      txt('متجر هداياي 🎁 • ١٢٠ نقطة', { size: 14, weight: 'bold', token: 'brand/primary' }),
      pill('🍫 جاهز!', 'bg/surface-emerald', 'status/success'),
    ]);
    kg.appendChild(kgr); kgr.layoutSizingHorizontal = 'FILL';
    kg.appendChild(txt('تقدر تطلب شوكولاتة الآن أو تجمّع ٣٠ نقطة للعبة البطل الخارق!', { size: 11, token: 'text/secondary', wrap: true }));
    body.appendChild(kg); kg.layoutSizingHorizontal = 'FILL';

    page.appendChild(group);
  }

  // 03-Seniors: Seniors Easy-Read Mode ("واجهة وضع كبار السن — خط ضخم وأزرار كبيرة")
  {
    const { group, body } = createPhoneScreen('03d — واجهة وضع كبار السن (خط ضخم ومبسّط)', GAP_X * 7, Y, { dark: false, gap: 18 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('SeniorTop', 14, 0, 6); top.counterAxisAlignItems = 'MAX';
    top.appendChild(pill('وضع القراءة المريحة • خط ضخم', 'bg/surface-emerald', 'brand/primary'));
    top.appendChild(txt('السلام عليكم ورحمة الله', { size: 26, weight: 'bold' }));

    // Giant Button 1: Open Mushaf
    const s1 = card('Senior Mushaf', { bg: 'bg/surface', padH: 20, padV: 22, gap: 12, radius: 24, borderToken: 'brand/primary', shadow: true });
    s1.strokeWeight = 2; s1.counterAxisAlignItems = 'MAX';
    s1.appendChild(txt('١. المصحف الشريف', { size: 24, weight: 'bold', token: 'brand/primary' }));
    s1.appendChild(txt('سورة الملك • صفحة ٥٦٢ (بخط كبير وواضح)', { size: 16, token: 'text/secondary', wrap: true }));
    const sb1 = btn('افتح المصحف للقراءة والاستماع', 'primary', { icon: 'book', size: 17, padV: 18, radius: 18 });
    s1.appendChild(sb1); sb1.layoutSizingHorizontal = 'FILL';
    top.appendChild(s1); s1.layoutSizingHorizontal = 'FILL';

    // Giant Button 2: Open Auto Tasbih
    const s2 = card('Senior Adhkar', { bg: 'bg/surface-gold', padH: 20, padV: 22, gap: 12, radius: 24, borderToken: 'brand/accent-gold' });
    s2.strokeWeight = 1.5; s2.counterAxisAlignItems = 'MAX';
    s2.appendChild(txt('٢. الأذكار والتسبيح', { size: 24, weight: 'bold' }));
    s2.appendChild(txt('عدّاد كبير ينتقل تلقائياً للذكر التالي', { size: 16, token: 'text/secondary', wrap: true }));
    const sb2 = btn('ابدأ التسبيح الآن', 'gold', { icon: 'sparkles', size: 17, padV: 18, radius: 18 });
    s2.appendChild(sb2); sb2.layoutSizingHorizontal = 'FILL';
    top.appendChild(s2); s2.layoutSizingHorizontal = 'FILL';

    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    // Bottom single clear Settings button (no tiny icons!)
    const sSet = btn('تغيير حجم الخط أو المظهر (فاتح / داكن)', 'ghost', { size: 15, padV: 16, radius: 16 });
    body.appendChild(sSet); sSet.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 9b. ROW 2b — KIDS ENCOURAGEMENT, STARS & BADGES EXPERIENCE (3 SCREENS)
// ----------------------------------------------------------------------------
async function buildKidsEncouragementRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader(
    '02b — تجربة الأطفال التشجيعية: نجوم، أوسمة، وترديد ممتع (3 شاشات)',
    'تصميم هادئ ومبهج للأطفال: نجوم لكل تكرار مع الشيخ المنشاوي، لوحة أوسمة تشجيعية، وعدّاد أذكار مرح ينتقل تلقائياً.',
    false
  ));

  const GAP_X = 460;
  const Y = 105;

  // K-01: Kids Interactive Repeat with Sheikh Al-Minshawi & Star Progress
  {
    const { group, body } = createPhoneScreen('K-01 — ترديد الطفل مع الشيخ والنجوم', 0, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = hstack('KTop', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(top, [pill('سورة الإخلاص • آية ١', 'bg/surface-emerald', 'brand/primary'), pill('⭐ ١٢ نجمة', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    // Big Kids Verse Card with 3-Star Repeat Meter
    const vCard = card('Kids Verse', { bg: 'bg/surface', padH: 20, padV: 22, gap: 14, radius: 26, borderToken: 'brand/accent-gold', shadow: true });
    vCard.strokeWeight = 2; vCard.counterAxisAlignItems = 'CENTER';
    vCard.appendChild(txt('⭐  ⭐  ☆', { size: 28, weight: 'bold', color: '#E2A93B', align: 'CENTER' }));
    vCard.appendChild(pill('باقي مرة واحدة لتحصل على النجمة الثالثة!', 'bg/surface-gold', 'brand/accent-gold'));

    const verseStr = 'قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾';
    const vt = coloredTajweedText(verseStr, [[14, 19, '#C44536']], { size: 28, weight: 'bold', align: 'CENTER', lineHeight: 44, wrap: true });
    vCard.appendChild(vt); vt.layoutSizingHorizontal = 'FILL';

    vCard.appendChild(txt('الشيخ المنشاوي المعلّم • سرعة هادئة ٠.٨٥×', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(vCard); vCard.layoutSizingHorizontal = 'FILL';

    // Giant Friendly Repeat Mic Button
    const bWrap = vstack('BW', 10, 0, 4); bWrap.counterAxisAlignItems = 'CENTER';
    const micBtn = btn('ردّد الآية الآن بصوتك الجميل 🎙', 'primary', { size: 16, padV: 18, radius: 20 });
    const listenAgain = btn('اسمع الشيخ مرة أخرى', 'secondary', { icon: 'play', size: 14, padV: 13, radius: 16 });
    bWrap.appendChild(micBtn); micBtn.layoutSizingHorizontal = 'FILL';
    bWrap.appendChild(listenAgain); listenAgain.layoutSizingHorizontal = 'FILL';
    body.appendChild(bWrap); bWrap.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // K-02: Kids Celebration, Badges & Garden of Good Deeds
  {
    const { group, body } = createPhoneScreen('K-02 — احتفال الطفل ولوحة الأوسمة', GAP_X, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const hero = card('Hero Badge', { bg: 'bg/surface-emerald', padH: 20, padV: 22, gap: 10, radius: 26, borderToken: 'brand/accent-gold' });
    hero.strokeWeight = 2; hero.counterAxisAlignItems = 'CENTER';
    const medal = hstack('Medal', 0, 20, 20); medal.cornerRadius = 999; bindFill(medal, 'bg/surface-gold'); bindStroke(medal, 'brand/accent-gold', 2);
    medal.appendChild(createLogoNode('light', 56));
    hero.appendChild(medal);
    hero.appendChild(pill('أحسنت يا بطل! +٣ نجوم ⭐', 'bg/surface', 'brand/primary'));
    hero.appendChild(txt('وسام سورة الإخلاص 🏆', { size: 22, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    hero.appendChild(txt('أتممت قراءة وترديد السورة كاملة — شجرة حسناتك كبرت اليوم!', { size: 12, token: 'text/secondary', align: 'CENTER', wrap: true }));
    body.appendChild(hero); hero.layoutSizingHorizontal = 'FILL';

    // Kids Badges Grid (2x2)
    const bGrid = card('Badges', { padH: 14, padV: 14, gap: 10, radius: 20 }); bGrid.counterAxisAlignItems = 'MAX';
    bGrid.appendChild(txt('لوحة أوسمتي (٣ من ٦)', { size: 14, weight: 'bold' }));

    const r1 = hstack('BR1', 8, 0, 0);
    for (const [title, sub, unlocked] of [['وسام الفاتحة 🌟', 'مكتمل ✓', true], ['نجم الأذكار ✨', '٧ أيام متتالية', true]]) {
      const bc = card(title, { bg: unlocked ? 'bg/surface-gold' : 'bg/canvas', padH: 10, padV: 12, gap: 3, radius: 14 });
      bc.counterAxisAlignItems = 'CENTER';
      bc.appendChild(txt(title, { size: 12, weight: 'bold', align: 'CENTER' }));
      bc.appendChild(txt(sub, { size: 10, token: 'brand/primary', align: 'CENTER' }));
      r1.appendChild(bc); bc.layoutSizingHorizontal = 'FILL';
    }
    bGrid.appendChild(r1); r1.layoutSizingHorizontal = 'FILL';

    const r2 = hstack('BR2', 8, 0, 0);
    for (const [title, sub] of [['وسام الفلق والناس', 'قريباً 🔒'], ['بطل جزء عمّ', 'باقي ٣ سور']]) {
      const bc = card(title, { bg: 'bg/canvas', padH: 10, padV: 12, gap: 3, radius: 14 });
      bc.counterAxisAlignItems = 'CENTER';
      bc.appendChild(txt(title, { size: 12, weight: 'semibold', token: 'text/secondary', align: 'CENTER' }));
      bc.appendChild(txt(sub, { size: 10, token: 'text/tertiary', align: 'CENTER' }));
      r2.appendChild(bc); bc.layoutSizingHorizontal = 'FILL';
    }
    bGrid.appendChild(r2); r2.layoutSizingHorizontal = 'FILL';
    body.appendChild(bGrid); bGrid.layoutSizingHorizontal = 'FILL';

    const nextB = btn('السورة التالية (سورة الفلق)', 'primary', { size: 15, padV: 15, radius: 18 });
    body.appendChild(nextB); nextB.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // K-03: Kids Fun Auto-Advance Adhkar Counter (Light & Cheerful)
  {
    const { group, body } = createPhoneScreen('K-03 — عدّاد أذكار الطفل الممتع', GAP_X * 2, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = hstack('KT', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(top, [txt('أذكار البطل (١ من ٣)', { size: 14, weight: 'bold', token: 'brand/primary' }), pill('انتقال تلقائي ✨', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const dc = card('KDC', { bg: 'bg/surface', padH: 18, padV: 18, gap: 6, radius: 22, shadow: true }); dc.counterAxisAlignItems = 'CENTER';
    dc.appendChild(txt('سُبْحَانَ اللَّهِ', { size: 28, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    dc.appendChild(txt('اضغط الدائرة ٧ مرات لتضيء كل النجوم!', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(dc); dc.layoutSizingHorizontal = 'FILL';

    // Fun Star-Lit Giant Counter Circle
    const cWrap = vstack('CW', 12, 0, 4); cWrap.counterAxisAlignItems = 'CENTER';
    const outer = hstack('O', 0, 14, 14); outer.cornerRadius = 999; bindFill(outer, 'bg/surface-gold'); bindStroke(outer, 'brand/accent-gold', 2.5);
    const circle = vstack('C', 4, 0, 0); circle.resize(196, 196); circle.primaryAxisSizingMode = 'FIXED'; circle.counterAxisSizingMode = 'FIXED';
    circle.primaryAxisAlignItems = 'CENTER'; circle.counterAxisAlignItems = 'CENTER'; circle.cornerRadius = 999;
    bindFill(circle, 'bg/surface-emerald'); bindStroke(circle, 'brand/primary', 4);
    circle.appendChild(txt('٥', { size: 62, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    circle.appendChild(txt('من ٧  ⭐⭐⭐⭐⭐☆☆', { size: 12, weight: 'bold', color: '#8A6D3B', align: 'CENTER' }));
    outer.appendChild(circle); cWrap.appendChild(outer);
    cWrap.appendChild(txt('ممتاز! باقي ٢ فقط وتنتقل تلقائياً لـ «الحمد لله» 🌟', { size: 12, weight: 'semibold', token: 'brand/primary', align: 'CENTER' }));
    body.appendChild(cWrap); cWrap.layoutSizingHorizontal = 'FILL';

    const next = card('KN', { bg: 'bg/surface', padH: 16, padV: 12, gap: 2, radius: 16 });
    next.appendChild(txt('التالي تلقائياً: الحَمْدُ لِلَّهِ (٧ مرات) ✨', { size: 13, weight: 'bold', align: 'CENTER' }));
    body.appendChild(next); next.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// Helper to create Arabic text with inline color-coded Tajweed ranges!
function coloredTajweedText(content, ranges, opts = {}) {
  const t = txt(content, opts);
  for (const [start, end, hex] of ranges) {
    if (start >= 0 && end <= content.length && end > start) {
      t.setRangeFills(start, end, solidPaint(hex));
    }
  }
  return t;
}

// ----------------------------------------------------------------------------
// 10. ROW 3 — MUSHAF PILLAR (8 SCREENS: REAL MUSHAF DESIGN, HIGHLIGHTING, NAVIGATION & REPEAT)
// ----------------------------------------------------------------------------
async function buildMushafPillarRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader(
    '03 — تصميم المصحف التفاعلي: شكل الصفحة، التظليل أثناء الاستماع، التنقل السريع، والتجويد الملوّن (8 شاشات)',
    'إطار مصحف فاخر، تلوين حقيقي لأحكام التجويد داخل الكلمات، تظليل الآية النشطة أثناء القراءة/الترديد، وشريط تنقل سريع بين الصفحات والسور.',
    false
  ));

  const GAP_X = 460;
  const Y = 105;

  // 04 Surah & Juz Index + Bookmarks
  {
    const { group, body } = createPhoneScreen('04 — فهرس السور والأجزاء والبحث', 0, Y, { dark: false, activeTab: 'mushaf', gap: 12 });

    const head = hstack('Head', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(head, [txt('المصحف الشريف', { size: 21, weight: 'bold' }), pill('العلامات (٣)', 'bg/surface-gold', 'brand/accent-gold', 'bookmark', '#C4A46B')]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    const srch = hstack('Search', 10, 14, 11);
    srch.cornerRadius = 14; bindFill(srch, 'bg/surface'); bindStroke(srch, 'border/subtle', 1);
    appendRTL(srch, [iconNode('search', '#88938E', 16), txt('ابحث عن سورة أو رقم صفحة...', { size: 13, token: 'text/tertiary' })]);
    body.appendChild(srch); srch.layoutSizingHorizontal = 'FILL';

    const seg = hstack('Seg', 6, 4, 4); seg.cornerRadius = 12; bindFill(seg, 'bg/surface-subtle');
    const sNodes = [['السور', true], ['الأجزاء', false], ['العلامات', false]].map(([lbl, act]) => {
      const b = hstack(lbl, 0, 10, 7); b.primaryAxisAlignItems = 'CENTER'; b.cornerRadius = 9;
      if (act) bindFill(b, 'bg/surface');
      b.appendChild(txt(lbl, { size: 12, weight: act ? 'bold' : 'medium', token: act ? 'brand/primary' : 'text/secondary', align: 'CENTER' }));
      return b;
    });
    appendRTL(seg, sNodes); for (const n of sNodes) n.layoutSizingHorizontal = 'FILL';
    body.appendChild(seg); seg.layoutSizingHorizontal = 'FILL';

    const surahs = [
      ['١', 'سورة الفاتحة', 'مكية • ٧ آيات', 'ص ١'],
      ['١٨', 'سورة الكهف', 'مكية • ١١٠ آيات', 'ص ٢٩٣'],
      ['٣٦', 'سورة يس', 'مكية • ٨٣ آية', 'ص ٤٤٠'],
      ['٥٥', 'سورة الرحمن', 'مدنية • ٧٨ آية', 'ص ٥٣١'],
      ['٦٧', 'سورة الملك', 'مكية • ٣٠ آية • آخر قراءة', 'ص ٥٦٢'],
      ['١١٢', 'سورة الإخلاص', 'مكية • ٤ آيات', 'ص ٦٠٤'],
    ];
    for (const [num, name, info, pg] of surahs) {
      const sc = card(name, { bg: num === '٦٧' ? 'bg/surface-emerald' : 'bg/surface', padH: 14, padV: 11, gap: 0, radius: 16 });
      const r = hstack('R', 10, 0, 0); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      const nb = hstack('N', 0, 0, 0); nb.resize(30, 30); nb.primaryAxisSizingMode = 'FIXED'; nb.counterAxisSizingMode = 'FIXED';
      nb.primaryAxisAlignItems = 'CENTER'; nb.counterAxisAlignItems = 'CENTER'; nb.cornerRadius = 9; bindFill(nb, 'bg/canvas');
      nb.appendChild(txt(num, { size: 11, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
      const inf = vstack('I', 1, 0, 0); inf.counterAxisAlignItems = 'MAX';
      inf.appendChild(txt(name, { size: 14, weight: 'bold' }));
      inf.appendChild(txt(info, { size: 11, token: 'text/secondary' }));
      const rg = hstack('RG', 10, 0, 0); appendRTL(rg, [nb, inf]);
      appendRTL(r, [rg, txt(pg, { size: 12, weight: 'semibold', token: 'brand/accent-gold' })]);
      sc.appendChild(r); r.layoutSizingHorizontal = 'FILL';
      body.appendChild(sc); sc.layoutSizingHorizontal = 'FILL';
    }
    page.appendChild(group);
  }

  // Shared Floating Audio Player Bar for Mushaf Screens
  function buildMushafAudioBar(isDark, statusText, isRepeatTurn = false) {
    const bar = vstack('Floating Audio Player', 8, 14, 12);
    bar.cornerRadius = 18;
    bindFill(bar, isDark ? 'bg/surface' : 'brand/primary');
    if (isDark) bindStroke(bar, 'border/strong', 1);

    const topR = hstack('AudioTop', 10, 0, 0); topR.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const playBtn = hstack('Play', 0, 0, 0);
    playBtn.resize(34, 34); playBtn.primaryAxisSizingMode = 'FIXED'; playBtn.counterAxisSizingMode = 'FIXED';
    playBtn.primaryAxisAlignItems = 'CENTER'; playBtn.counterAxisAlignItems = 'CENTER';
    playBtn.cornerRadius = 99;
    playBtn.fills = solidPaint(isRepeatTurn ? '#C4A46B' : (isDark ? '#8DCBB5' : '#FFFFFF'), isRepeatTurn ? 1 : (isDark ? 1 : 0.2));
    playBtn.appendChild(iconNode(isRepeatTurn ? 'mic' : 'play', isRepeatTurn ? '#141917' : (isDark ? '#111513' : '#FFFFFF'), 15));

    const meta = vstack('Meta', 1, 0, 0); meta.counterAxisAlignItems = 'MAX';
    meta.appendChild(txt(statusText, { size: 12, weight: 'bold', color: isDark ? '#F4F1EA' : '#FFFFFF' }));
    meta.appendChild(txt('الشيخ محمود خليل الحصري • تكرار ٣× • ١.٠×', { size: 10, color: isDark ? '#A6B1AC' : '#CDE5D9' }));

    const nextPrev = hstack('NP', 6, 0, 0);
    const ch1 = hstack('C1', 0, 7, 4); ch1.cornerRadius = 8; ch1.fills = solidPaint('#FFFFFF', 0.14);
    ch1.appendChild(txt('٣×', { size: 10, weight: 'bold', color: isDark ? '#E8CFA0' : '#FFFFFF' }));
    nextPrev.appendChild(ch1);

    appendRTL(topR, [playBtn, meta, nextPrev]);
    bar.appendChild(topR); topR.layoutSizingHorizontal = 'FILL';

    // Mini audio playback progress bar
    const track = figma.createFrame(); track.resize(322, 4); track.cornerRadius = 99;
    track.fills = solidPaint('#FFFFFF', 0.2);
    const fill = figma.createFrame(); fill.resize(205, 4); fill.cornerRadius = 99;
    fill.fills = solidPaint(isRepeatTurn ? '#C4A46B' : '#8DCBB5');
    fill.x = 322 - 205; fill.y = 0;
    track.appendChild(fill);
    bar.appendChild(track);
    return bar;
  }

  // 05 & 05b Verse-by-Verse + Active Listening/Repeat Highlight + Inline Colored Tajweed (Light & Dark)
  function populateVerseView(body, isDark) {
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const cIdgham = isDark ? '#4AC28B' : '#1F7A53';
    const cIkhfa = isDark ? '#63B3ED' : '#2B6CB0';
    const cQalqalah = isDark ? '#FC8181' : '#C44536';
    const cMadd = isDark ? '#D689B0' : '#8B3A62';

    const top = hstack('MTop', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const seg = hstack('Toggle', 4, 3, 3); seg.cornerRadius = 10; bindFill(seg, 'bg/surface-subtle');
    const vB = hstack('V', 0, 10, 5); vB.cornerRadius = 8; bindFill(vB, 'bg/surface');
    vB.appendChild(txt('آية بآية', { size: 11, weight: 'bold', token: 'brand/primary' }));
    const pB = hstack('P', 0, 10, 5); pB.cornerRadius = 8;
    pB.appendChild(txt('صفحة', { size: 11, weight: 'medium', token: 'text/secondary' }));
    appendRTL(seg, [vB, pB]);

    const fontPill = hstack('Font', 6, 10, 5); fontPill.cornerRadius = 10; bindFill(fontPill, 'bg/surface'); bindStroke(fontPill, 'border/subtle', 1);
    appendRTL(fontPill, [txt('أ+', { size: 13, weight: 'bold', token: 'brand/primary' }), txt('أ-', { size: 11, token: 'text/secondary' })]);
    appendRTL(top, [txt('سورة الإخلاص', { size: 15, weight: 'bold' }), seg, fontPill]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const leg = tajweedLegendStrip(isDark, false);
    body.appendChild(leg); leg.layoutSizingHorizontal = 'FILL';

    // Verse 1 — ACTIVE HIGHLIGHTED VERSE (Sheikh Reading / Repeat Glow!)
    const v1 = card('Active Verse 1', { bg: 'bg/surface-emerald', padH: 16, padV: 14, gap: 8, radius: 18, borderToken: 'brand/accent-gold' });
    v1.strokeWeight = 2;
    const v1Top = hstack('V1T', 8, 0, 0); v1Top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(v1Top, [
      pill('الآية ١ • تُقرأ الآن (مظلّلة)', 'bg/surface', 'brand/primary', 'play', isDark ? '#8DCBB5' : '#1F5642'),
      pill('قلقلة + مدّ', 'bg/surface-gold', 'brand/accent-gold'),
    ]);
    v1.appendChild(v1Top); v1Top.layoutSizingHorizontal = 'FILL';
    const v1Str = 'قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾';
    const v1Txt = coloredTajweedText(v1Str, [[14, 19, cQalqalah], [8, 13, cMadd]], { size: 22, weight: 'bold', align: 'RIGHT', lineHeight: 36, wrap: true });
    v1.appendChild(v1Txt); v1Txt.layoutSizingHorizontal = 'FILL';
    body.appendChild(v1); v1.layoutSizingHorizontal = 'FILL';

    // Verse 2 — Next Verse (Calm Unhighlighted State)
    const v2 = card('Verse 2', { bg: 'bg/surface', padH: 16, padV: 13, gap: 6, radius: 18 });
    const v2Str = 'اللَّهُ الصَّمَدُ ﴿٢﴾';
    const v2Txt = coloredTajweedText(v2Str, [[11, 15, cQalqalah]], { size: 21, weight: 'semibold', align: 'RIGHT', lineHeight: 34, wrap: true });
    v2.appendChild(v2Txt); v2Txt.layoutSizingHorizontal = 'FILL';
    body.appendChild(v2); v2.layoutSizingHorizontal = 'FILL';

    // Verse 3 — Repeat Turn State Preview (Gold Warm Highlight = "Your Turn")
    const v3 = card('Verse 3 Repeat', { bg: 'bg/surface-gold', padH: 16, padV: 13, gap: 6, radius: 18, borderToken: 'brand/accent-gold' });
    v3.strokeWeight = 1.5;
    const v3Top = hstack('V3T', 8, 0, 0); v3Top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(v3Top, [
      pill('مثال تظليل دورك للترديد', 'bg/surface', 'brand/accent-gold', 'mic', '#C4A46B'),
      txt('إدغام + قلقلة', { size: 10, weight: 'bold', color: cIdgham }),
    ]);
    v3.appendChild(v3Top); v3Top.layoutSizingHorizontal = 'FILL';
    const v3Str = 'لَمْ يَلِدْ وَلَمْ يُولَدْ ﴿٣﴾';
    const v3Txt = coloredTajweedText(v3Str, [[5, 9, cQalqalah], [17, 22, cQalqalah], [10, 16, cIdgham]], { size: 21, weight: 'semibold', align: 'RIGHT', lineHeight: 34, wrap: true });
    v3.appendChild(v3Txt); v3Txt.layoutSizingHorizontal = 'FILL';
    body.appendChild(v3); v3.layoutSizingHorizontal = 'FILL';

    // Floating Audio Player Bar
    const audioBar = buildMushafAudioBar(isDark, 'جاري قراءة الآية ١ — تظليل متزامن', false);
    body.appendChild(audioBar); audioBar.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('05 — المصحف: آية بآية وتظليل الآية (فاتح)', GAP_X, Y, { dark: false, activeTab: 'mushaf', gap: 10 });
    populateVerseView(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('05b — المصحف: آية بآية وتظليل الآية (داكن)', GAP_X * 2, Y, { dark: true, activeTab: 'mushaf', gap: 10 });
    populateVerseView(body, true);
    page.appendChild(group);
  }

  // 06 & 06b AUTHENTIC EDGE-TO-EDGE MUSHAF PAGE (Tarteel-Inspired Floating Pills + Active Verse Golden Focus Pill + Floating Bottom Dock)
  function populateRealMushafPage(body, isDark) {
    body.paddingLeft = 14;
    body.paddingRight = 14;
    body.paddingTop = 6;
    body.paddingBottom = 10;
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const cIdgham = isDark ? '#4AC28B' : '#1F7A53';
    const cIkhfa = isDark ? '#63B3ED' : '#2B6CB0';
    const cQalqalah = isDark ? '#FC8181' : '#C44536';
    const cMadd = isDark ? '#D689B0' : '#8B3A62';
    const icColor = isDark ? '#F4F1EA' : '#141917';
    const goldTxt = isDark ? '#E8CFA0' : '#8A6D3B';

    // 1. Floating Minimal Top Pill Bar: [☰] [Surah • Page | Juz | Hizb] [📖|🎙] [⚙]
    const topBar = hstack('Floating Top Bar', 6, 0, 2);
    topBar.primaryAxisAlignItems = 'SPACE_BETWEEN';

    function circlePillBtn(icName, bgToken = 'bg/surface', icHex = icColor, size = 34) {
      const b = hstack(icName, 0, 0, 0);
      b.resize(size, size); b.primaryAxisSizingMode = 'FIXED'; b.counterAxisSizingMode = 'FIXED';
      b.primaryAxisAlignItems = 'CENTER'; b.counterAxisAlignItems = 'CENTER';
      b.cornerRadius = 999; bindFill(b, bgToken); bindStroke(b, 'border/subtle', 1);
      b.appendChild(iconNode(icName, icHex, 16));
      return b;
    }

    const centerPill = vstack('Page Info Pill', 1, 14, 5);
    centerPill.cornerRadius = 999; centerPill.counterAxisAlignItems = 'CENTER';
    bindFill(centerPill, 'bg/surface'); bindStroke(centerPill, 'border/subtle', 1);
    centerPill.appendChild(txt('سورة الكهف', { size: 12, weight: 'bold', align: 'CENTER' }));
    centerPill.appendChild(txt('ص ٢٩٣ • جزء ١٥ • حزب ٣٠', { size: 9, token: 'text/secondary', align: 'CENTER' }));

    const modeSwitch = hstack('Mode Pill', 4, 4, 3);
    modeSwitch.cornerRadius = 999; bindFill(modeSwitch, 'bg/surface'); bindStroke(modeSwitch, 'border/subtle', 1);
    const readDot = hstack('Read', 0, 0, 0); readDot.resize(26, 26); readDot.primaryAxisSizingMode = 'FIXED'; readDot.counterAxisSizingMode = 'FIXED';
    readDot.primaryAxisAlignItems = 'CENTER'; readDot.counterAxisAlignItems = 'CENTER'; readDot.cornerRadius = 99; bindFill(readDot, 'brand/primary');
    readDot.appendChild(iconNode('book', isDark ? '#111513' : '#FFFFFF', 13));
    const listenDot = hstack('Listen', 0, 0, 0); listenDot.resize(26, 26); listenDot.primaryAxisSizingMode = 'FIXED'; listenDot.counterAxisSizingMode = 'FIXED';
    listenDot.primaryAxisAlignItems = 'CENTER'; listenDot.counterAxisAlignItems = 'CENTER';
    listenDot.appendChild(iconNode('mic', icColor, 13));
    appendRTL(modeSwitch, [readDot, listenDot]);

    appendRTL(topBar, [circlePillBtn('settings'), centerPill, modeSwitch, circlePillBtn('bookmark', 'bg/surface', '#C4A46B')]);
    body.appendChild(topBar); topBar.layoutSizingHorizontal = 'FILL';

    // 2. Edge-to-Edge Real Mushaf Text Canvas (No heavy outer box — pure warm parchment!)
    const pageCanvas = vstack('Mushaf Page Canvas', 8, 6, 4);
    pageCanvas.counterAxisAlignItems = 'CENTER';

    // Top 3 Mushaf Lines (Before Surah Header)
    const upperLines = [
      'وَبِالْحَقِّ أَنزَلْنَاهُ وَبِالْحَقِّ نَزَلَ ۗ وَمَا أَرْسَلْنَاكَ إِلَّا مُبَشِّرًا وَنَذِيرًا ﴿١٠٥﴾',
      'وَقُرْآنًا فَرَقْنَاهُ لِتَقْرَأَهُ عَلَى النَّاسِ عَلَىٰ مُكْثٍ وَنَزَّلْنَاهُ تَنزِيلًا ﴿١٠٦﴾',
      'قُلِ ادْعُوا اللَّهَ أَوِ ادْعُوا الرَّحْمَٰنَ ۖ أَيًّا مَّا تَدْعُوا فَلَهُ الْأَسْمَاءُ الْحُسْنَىٰ ﴿١١٠﴾',
    ];
    for (const ln of upperLines) {
      const t = txt(ln, { size: 13.5, weight: 'medium', align: 'CENTER', lineHeight: 24, wrap: true });
      pageCanvas.appendChild(t); t.layoutSizingHorizontal = 'FILL';
    }

    // Authentic Ornamental Surah Divider Bar (like printed Madinah Mushaf)
    const surahDiv = hstack('Ornamental Surah Bar', 8, 16, 8);
    surahDiv.cornerRadius = 10; surahDiv.primaryAxisAlignItems = 'CENTER';
    bindFill(surahDiv, 'bg/surface-gold'); bindStroke(surahDiv, 'brand/accent-gold', 1.4);
    surahDiv.appendChild(txt('❖   سُورَةُ الكَهْفِ   ❖', { size: 14, weight: 'bold', color: goldTxt, align: 'CENTER' }));
    pageCanvas.appendChild(surahDiv); surahDiv.layoutSizingHorizontal = 'FILL';

    // Basmalah
    pageCanvas.appendChild(txt('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', { size: 15, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));

    // 3. FLOATING ACTIVE VERSE FOCUS PILL (Golden Border + Word-Level Highlight Bubble!)
    const focusPill = vstack('Active Verse Focus Pill', 6, 14, 12);
    focusPill.cornerRadius = 22;
    focusPill.counterAxisAlignItems = 'CENTER';
    bindFill(focusPill, 'bg/surface');
    focusPill.strokes = solidPaint('#E2A93B');
    focusPill.strokeWeight = 2.5;
    if (CTX.effects.card) CTX.pendingEffects.push({ node: focusPill, styleId: CTX.effects.card.id });

    // Verse with inline Tajweed colors + active word indicator
    const focusStr = 'الْحَمْدُ لِلَّهِ الَّذِي أَنزَلَ عَلَىٰ عَبْدِهِ الْكِتَابَ وَلَمْ يَجْعَل لَّهُ عِوَجَا ﴿١﴾';
    const focusTxt = coloredTajweedText(focusStr, [[24, 30, cIkhfa], [38, 44, cQalqalah], [61, 71, cIdgham]], {
      size: 16.5, weight: 'bold', align: 'CENTER', lineHeight: 30, wrap: true,
    });
    focusPill.appendChild(focusTxt); focusTxt.layoutSizingHorizontal = 'FILL';

    const syncTag = hstack('Sync', 6, 10, 3); syncTag.cornerRadius = 99; bindFill(syncTag, 'bg/surface-emerald');
    appendRTL(syncTag, [iconNode('play', isDark ? '#8DCBB5' : '#1F5642', 11), txt('الآية ١ مظلّلة مع صوت الشيخ • تكرار ٣×', { size: 10, weight: 'bold', token: 'brand/primary' })]);
    focusPill.appendChild(syncTag);

    pageCanvas.appendChild(focusPill); focusPill.layoutSizingHorizontal = 'FILL';

    // Lower Mushaf Lines (Continuing Page Flow)
    const lowerLines = [
      'قَيِّمًا لِّيُنذِرَ بَأْسًا شَدِيدًا مِّن لَّدُنْهُ وَيُبَشِّرَ الْمُؤْمِنِينَ ﴿٢﴾',
      'مَّاكِثِينَ فِيهِ أَبَدًا ﴿٣﴾  وَيُنذِرَ الَّذِينَ قَالُوا اتَّخَذَ اللَّهُ وَلَدًا ﴿٤﴾',
      'مَّا لَهُم بِهِ مِنْ عِلْمٍ وَلَا لِآبَائِهِمْ ۚ كَبُرَتْ كَلِمَةً تَخْرُجُ مِنْ أَفْوَاهِهِمْ ﴿٥﴾',
    ];
    for (const ln of lowerLines) {
      const t = coloredTajweedText(ln, [[0, 12, cIdgham], [13, 22, cIkhfa]], { size: 13.5, weight: 'medium', align: 'CENTER', lineHeight: 24, wrap: true });
      pageCanvas.appendChild(t); t.layoutSizingHorizontal = 'FILL';
    }

    body.appendChild(pageCanvas); pageCanvas.layoutSizingHorizontal = 'FILL';

    // 4. Floating Minimal Circular Bottom Dock (Tarteel-style: Tajweed | Listen | Play/Repeat | Font | Scrubber)
    const dock = hstack('Floating Bottom Dock', 12, 12, 8);
    dock.primaryAxisAlignItems = 'CENTER';
    dock.counterAxisAlignItems = 'CENTER';

    const bTaj = circlePillBtn('sparkles', 'bg/surface', '#C4A46B', 40);
    const bAudio = circlePillBtn('play', 'bg/surface-gold', '#8A6D3B', 44);
    // Center primary Repeat/Listen circle
    const bMain = hstack('Main Play', 0, 0, 0);
    bMain.resize(52, 52); bMain.primaryAxisSizingMode = 'FIXED'; bMain.counterAxisSizingMode = 'FIXED';
    bMain.primaryAxisAlignItems = 'CENTER'; bMain.counterAxisAlignItems = 'CENTER';
    bMain.cornerRadius = 999; bindFill(bMain, 'brand/primary');
    bMain.appendChild(iconNode('mic', isDark ? '#111513' : '#FFFFFF', 22));
    const bFont = hstack('FontBtn', 0, 0, 0);
    bFont.resize(44, 44); bFont.primaryAxisSizingMode = 'FIXED'; bFont.counterAxisSizingMode = 'FIXED';
    bFont.primaryAxisAlignItems = 'CENTER'; bFont.counterAxisAlignItems = 'CENTER';
    bFont.cornerRadius = 999; bindFill(bFont, 'bg/surface'); bindStroke(bFont, 'border/subtle', 1);
    bFont.appendChild(txt('أ+', { size: 14, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    const bNav = circlePillBtn('search', 'bg/surface', icColor, 40);

    appendRTL(dock, [bTaj, bAudio, bMain, bFont, bNav]);
    body.appendChild(dock); dock.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('06 — تصميم صفحة المصحف الحقيقية (فاتح)', GAP_X * 3, Y, { dark: false, gap: 6 });
    populateRealMushafPage(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('06b — تصميم صفحة المصحف الليلية (داكن)', GAP_X * 4, Y, { dark: true, gap: 6 });
    populateRealMushafPage(body, true);
    page.appendChild(group);
  }

  // 06c Mushaf Navigation & Quick Page Scrubber ("التنقل السريع داخل المصحف")
  {
    const { group, body } = createPhoneScreen('06c — التنقل السريع وشريط الصفحات', GAP_X * 5, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('NavTop', 12, 0, 4);
    const bar = hstack('NB', 8, 0, 0); bar.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(bar, [txt('سورة الملك • ص ٥٦٢', { size: 17, weight: 'bold' }), pill('الجزء ٢٩', 'bg/surface-emerald', 'brand/primary')]);
    top.appendChild(bar); bar.layoutSizingHorizontal = 'FILL';

    // Quick Jump Shortcuts (Surah / Juz / Page / Bookmark)
    const jumpRow = hstack('Jump', 8, 0, 0);
    const jNodes = [['السورة', true], ['الجزء', false], ['رقم الصفحة', false], ['العلامة', false]].map(([lbl, act]) => {
      const b = hstack(lbl, 0, 10, 8); b.primaryAxisAlignItems = 'CENTER'; b.cornerRadius = 12;
      bindFill(b, act ? 'brand/primary' : 'bg/surface');
      if (!act) bindStroke(b, 'border/subtle', 1);
      b.appendChild(txt(lbl, { size: 11, weight: 'bold', token: act ? 'text/on-primary' : 'text/secondary', align: 'CENTER' }));
      return b;
    });
    appendRTL(jumpRow, jNodes); for (const n of jNodes) n.layoutSizingHorizontal = 'FILL';
    top.appendChild(jumpRow); jumpRow.layoutSizingHorizontal = 'FILL';

    // Visual Gesture Explanation Card (RTL Swipe)
    const swipeCard = card('Swipe Demo', { bg: 'bg/surface', padH: 18, padV: 22, gap: 12, radius: 22, shadow: true });
    swipeCard.counterAxisAlignItems = 'CENTER';
    swipeCard.appendChild(pill('تقليب المصحف الطبيعي (RTL)', 'bg/surface-gold', 'brand/accent-gold'));
    swipeCard.appendChild(txt('→ اسحب لليمين: الصفحة التالية\n← اسحب لليسار: الصفحة السابقة', { size: 14, weight: 'bold', align: 'CENTER', lineHeight: 26 }));
    const sh = txt('لمسة واحدة على وسط الصفحة تُظهر أو تُخفي أدوات التحكم للقراءة الخاشعة بدون أي تشتيت.', { size: 12, token: 'text/secondary', align: 'CENTER', lineHeight: 20, wrap: true });
    swipeCard.appendChild(sh); sh.layoutSizingHorizontal = 'FILL';
    top.appendChild(swipeCard); swipeCard.layoutSizingHorizontal = 'FILL';
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    // Bottom Quick Page Scrubber Preview ("شريط التمرير السريع ١–٦٠٤")
    const scrub = card('Page Scrubber', { bg: 'bg/surface', padH: 18, padV: 18, gap: 12, radius: 22, shadow: true });
    scrub.counterAxisAlignItems = 'CENTER';
    const bubble = hstack('Bubble', 8, 16, 8); bubble.cornerRadius = 999; bindFill(bubble, 'brand/primary');
    bubble.appendChild(txt('ص ٥٦٢  •  سورة الملك  •  الجزء ٢٩', { size: 12, weight: 'bold', color: '#FFFFFF', align: 'CENTER' }));
    scrub.appendChild(bubble);

    scrub.appendChild(progressBar(92, 314, 10, 'brand/accent-gold'));

    const ends = hstack('Ends', 8, 0, 0); ends.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(ends, [txt('ص ١ (الفاتحة)', { size: 11, token: 'text/secondary' }), txt('ص ٦٠٤ (الناس)', { size: 11, token: 'text/secondary' })]);
    scrub.appendChild(ends); ends.layoutSizingHorizontal = 'FILL';
    body.appendChild(scrub); scrub.layoutSizingHorizontal = 'FILL';

    page.appendChild(group);
  }

  // 07 Quick Reading, Font Size & Tajweed Sheet
  {
    const { group, body } = createPhoneScreen('07 — إعدادات الخط والتجويد الفورية', GAP_X * 6, Y, { dark: false, gap: 16 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const top = vstack('Sheet', 16, 0, 6);
    const hdl = figma.createFrame(); hdl.resize(44, 5); hdl.cornerRadius = 99; bindFill(hdl, 'border/strong');
    const hw = hstack('HW', 0, 0, 0); hw.primaryAxisAlignItems = 'CENTER'; hw.appendChild(hdl);
    top.appendChild(hw); hw.layoutSizingHorizontal = 'FILL';
    top.appendChild(txt('إعدادات القراءة الفورية', { size: 20, weight: 'bold' }));

    const fCard = card('Font', { padH: 16, padV: 16, gap: 12, radius: 18 });
    const fh = hstack('FH', 8, 0, 0); fh.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(fh, [txt('حجم خط المصحف', { size: 14, weight: 'bold' }), pill('كبير (26px)', 'bg/surface-emerald', 'brand/primary')]);
    fCard.appendChild(fh); fh.layoutSizingHorizontal = 'FILL';
    const sr = hstack('SR', 12, 0, 4); sr.counterAxisAlignItems = 'CENTER';
    appendRTL(sr, [txt('أ', { size: 13, weight: 'bold', token: 'text/secondary' }), progressBar(72, 236, 8), txt('أ', { size: 24, weight: 'bold', token: 'brand/primary' })]);
    fCard.appendChild(sr); top.appendChild(fCard); fCard.layoutSizingHorizontal = 'FILL';

    const dCard = card('Mode', { padH: 16, padV: 14, gap: 10, radius: 18 }); dCard.counterAxisAlignItems = 'MAX';
    dCard.appendChild(txt('طريقة عرض المصحف', { size: 14, weight: 'bold' }));
    const dr = hstack('DR', 10, 0, 0);
    const o1 = card('V', { bg: 'bg/surface-emerald', padH: 12, padV: 12, gap: 2, radius: 14, borderToken: 'brand/primary' });
    o1.strokeWeight = 2; o1.counterAxisAlignItems = 'CENTER';
    o1.appendChild(txt('آية بآية', { size: 14, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    o1.appendChild(txt('للترديد والتركيز', { size: 11, token: 'text/secondary', align: 'CENTER' }));
    const o2 = card('P', { bg: 'bg/canvas', padH: 12, padV: 12, gap: 2, radius: 14 });
    o2.counterAxisAlignItems = 'CENTER';
    o2.appendChild(txt('صفحة كاملة', { size: 14, weight: 'bold', align: 'CENTER' }));
    o2.appendChild(txt('مصحف المدينة', { size: 11, token: 'text/secondary', align: 'CENTER' }));
    appendRTL(dr, [o1, o2]); o1.layoutSizingHorizontal = 'FILL'; o2.layoutSizingHorizontal = 'FILL';
    dCard.appendChild(dr); dr.layoutSizingHorizontal = 'FILL';
    top.appendChild(dCard); dCard.layoutSizingHorizontal = 'FILL';

    const tCard = card('Tajweed', { padH: 16, padV: 14, gap: 10, radius: 18 });
    const tr = hstack('TR', 8, 0, 0); tr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(tr, [txt('تلوين أحكام التجويد', { size: 14, weight: 'bold' }), pill('مفعّل ✓', 'bg/surface-emerald', 'status/success')]);
    tCard.appendChild(tr); tr.layoutSizingHorizontal = 'FILL';
    tCard.appendChild(tajweedLegendStrip(false, false));
    top.appendChild(tCard); tCard.layoutSizingHorizontal = 'FILL';

    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';
    const done = btn('تم — العودة للمصحف', 'primary', { icon: 'check' });
    body.appendChild(done); done.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 08 Listen & Repeat After Sheikh
  {
    const { group, body } = createPhoneScreen('08 — الاستماع والترديد وراء الشيخ', GAP_X * 7, Y, { dark: false, gap: 16 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = hstack('Top', 8, 0, 4); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(top, [txt('الترديد مع الشيخ', { size: 18, weight: 'bold' }), pill('سورة الإخلاص • آية ١', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const stage = card('Stage', { padH: 20, padV: 22, gap: 14, radius: 24, shadow: true });
    stage.counterAxisAlignItems = 'CENTER';
    const halo = hstack('Halo', 0, 22, 22); halo.cornerRadius = 999; bindFill(halo, 'bg/surface-gold'); bindStroke(halo, 'brand/accent-gold', 2.5);
    halo.appendChild(iconNode('mic', '#1F5642', 32));
    stage.appendChild(halo);
    stage.appendChild(pill('دورك الآن — ردّد الآية بصوتك', 'bg/surface-gold', 'brand/accent-gold'));
    stage.appendChild(txt('قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾', { size: 24, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    stage.appendChild(txt('التكرار ٢ من ٣ • مهلة الترديد النشطة', { size: 13, token: 'text/secondary', align: 'CENTER' }));

    const chips = hstack('Chips', 8, 0, 4);
    for (const [lbl, act] of [['١×', false], ['٣×', true], ['٥×', false], ['سرعة ١.٠×', false]]) {
      const ch = hstack(lbl, 0, 12, 7); ch.cornerRadius = 10; bindFill(ch, act ? 'brand/primary' : 'bg/canvas');
      ch.appendChild(txt(lbl, { size: 12, weight: 'bold', token: act ? 'text/on-primary' : 'text/secondary', align: 'CENTER' }));
      chips.appendChild(ch);
    }
    stage.appendChild(chips);
    body.appendChild(stage); stage.layoutSizingHorizontal = 'FILL';

    const audioBar = buildMushafAudioBar(false, 'دورك للترديد الآن — ينتقل تلقائياً بعدها', true);
    body.appendChild(audioBar); audioBar.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 11. ROW 4 — SMART ADHKAR PILLAR (7 SCREENS: HUB, CUSTOM, COUNTER, LOG)
// ----------------------------------------------------------------------------
async function buildAdhkarPillarRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader('04 — الأذكار الذكية: اختيار/كتابة الذكر، عدّاد ينتقل أوتوماتيك، وسجل آخر اليوم (7 شاشات)', 'يحدد المستخدم الذكر والعدد، وعند الوصول للعدد ينتقل تلقائياً للذكر التالي، ويُحفظ كل شيء في سجل أذكار اليوم.', false));

  const GAP_X = 460;
  const Y = 105;

  // 09 Adhkar Hub
  {
    const { group, body } = createPhoneScreen('09 — مركز الأذكار اليومية', 0, Y, { dark: false, activeTab: 'adhkar', gap: 12 });

    const head = hstack('Head', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const addB = hstack('Add', 4, 12, 7); addB.cornerRadius = 999; bindFill(addB, 'brand/primary');
    appendRTL(addB, [iconNode('plus', '#FFFFFF', 14), txt('اكتب ذكراً', { size: 12, weight: 'bold', token: 'text/on-primary' })]);
    appendRTL(head, [txt('الأذكار', { size: 21, weight: 'bold' }), addB]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    const sum = card('Daily Sum', { bg: 'bg/surface-emerald', padH: 16, padV: 14, gap: 8, radius: 20 });
    const sr = hstack('SR', 8, 0, 0); sr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(sr, [txt('حصيلة أذكار اليوم', { size: 13, weight: 'bold', token: 'brand/primary' }), txt('٣٦٥ / ٥٠٠ ذكر', { size: 14, weight: 'bold', token: 'brand/primary' })]);
    sum.appendChild(sr); sr.layoutSizingHorizontal = 'FILL';
    sum.appendChild(progressBar(73, 318, 8));
    body.appendChild(sum); sum.layoutSizingHorizontal = 'FILL';

    const cats = [
      { t: 'أذكار الصباح', s: '١٢ ذكراً • انتقال تلقائي', st: 'أنجزت اليوم ✓', bg: 'bg/surface-emerald', tc: 'status/success' },
      { t: 'أذكار المساء', s: '١٢ ذكراً • متبقي ٥ دقائق', st: 'ابدأ الآن', bg: 'bg/surface-gold', tc: 'brand/accent-gold' },
      { t: 'قائمة أذكاري المخصصة', s: 'سبحان الله (٣٣) ← الحمد لله (٣٣) ← أستغفر الله (١٠٠)', st: '٣ أذكار', bg: 'bg/surface-subtle', tc: 'brand/primary' },
      { t: 'أذكار بعد الصلاة والنوم', s: 'تسبيح متسلسل تلقائي ٣٣–٣٣–٣٤', st: 'جاهز', bg: 'bg/surface-subtle', tc: 'text/secondary' },
    ];
    for (const c of cats) {
      const cc = card(c.t, { padH: 14, padV: 13, gap: 4, radius: 16 });
      const tr = hstack('TR', 8, 0, 0); tr.primaryAxisAlignItems = 'SPACE_BETWEEN';
      appendRTL(tr, [txt(c.t, { size: 14, weight: 'bold' }), pill(c.st, c.bg, c.tc)]);
      cc.appendChild(tr); tr.layoutSizingHorizontal = 'FILL';
      cc.appendChild(txt(c.s, { size: 11, token: 'text/secondary', wrap: true }));
      body.appendChild(cc); cc.layoutSizingHorizontal = 'FILL';
    }

    const logBtn = btn('عرض سجل وإحصائيات أذكار اليوم (٤٦٥)', 'secondary', { icon: 'sparkles' });
    body.appendChild(logBtn); logBtn.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 10 Choose or Write Custom Dhikr + Target Count
  {
    const { group, body } = createPhoneScreen('10 — اختيار أو كتابة ذكر وتحديد العدد', GAP_X, Y, { dark: false, gap: 15 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('Add Dhikr', 14, 0, 6); top.counterAxisAlignItems = 'MAX';
    top.appendChild(txt('أضف ذكرك الخاص', { size: 21, weight: 'bold' }));
    const s = txt('اكتب الذكر أو اختر من الجاهز، وحدد العدد — وعند إتمامه ينتقل العداد تلقائياً للذكر التالي.', { size: 12, token: 'text/secondary', wrap: true });
    top.appendChild(s); s.layoutSizingHorizontal = 'FILL';

    const f1 = vstack('F1', 6, 0, 0); f1.counterAxisAlignItems = 'MAX';
    f1.appendChild(txt('نص الذكر (كتابة أو اختيار)', { size: 13, weight: 'semibold', token: 'text/secondary' }));
    const in1 = card('In1', { padH: 14, padV: 14, gap: 4, radius: 14, borderToken: 'brand/primary' });
    in1.strokeWeight = 1.5;
    in1.appendChild(txt('أستغفر الله العظيم وأتوب إليه', { size: 15, weight: 'bold' }));
    f1.appendChild(in1); in1.layoutSizingHorizontal = 'FILL';
    top.appendChild(f1); f1.layoutSizingHorizontal = 'FILL';

    // Quick Suggested Dhikr Chips
    const qRow = hstack('QuickPick', 6, 0, 0);
    const qItems = ['سبحان الله', 'الحمد لله', 'الصلاة على النبي'].map((x) => pill(x, 'bg/surface-subtle', 'text/secondary'));
    appendRTL(qRow, qItems);
    top.appendChild(qRow);

    const f2 = vstack('F2', 8, 0, 0); f2.counterAxisAlignItems = 'MAX';
    f2.appendChild(txt('العدد المستهدف', { size: 13, weight: 'semibold', token: 'text/secondary' }));
    const cRow = hstack('Counts', 8, 0, 0);
    for (const [c, act] of [['٧', false], ['٣٣', false], ['١٠٠', true], ['١٠٠٠', false], ['مخصص', false]]) {
      const ch = hstack(c, 0, 12, 10); ch.cornerRadius = 12; bindFill(ch, act ? 'brand/primary' : 'bg/surface');
      if (!act) bindStroke(ch, 'border/subtle', 1);
      ch.appendChild(txt(c, { size: 13, weight: 'bold', token: act ? 'text/on-primary' : 'text/primary', align: 'CENTER' }));
      cRow.appendChild(ch);
    }
    f2.appendChild(cRow); top.appendChild(f2); f2.layoutSizingHorizontal = 'FILL';

    const tog = card('Auto', { bg: 'bg/surface-emerald', padH: 14, padV: 13, gap: 4, radius: 16 });
    const tr = hstack('TR', 8, 0, 0); tr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(tr, [txt('الانتقال التلقائي للذكر التالي', { size: 13, weight: 'bold', token: 'brand/primary' }), pill('مفعّل ✓', 'bg/surface', 'status/success')]);
    tog.appendChild(tr); tr.layoutSizingHorizontal = 'FILL';
    tog.appendChild(txt('عند الوصول لـ ١٠٠ ينتقل تلقائياً للذكر التالي مع اهتزاز هادئ.', { size: 11, token: 'text/secondary' }));
    top.appendChild(tog); tog.layoutSizingHorizontal = 'FILL';

    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';
    const save = btn('حفظ وبدء التسبيح الآن', 'primary', { icon: 'check' });
    body.appendChild(save); save.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 11 & 11b Smart Auto-Advance Counter (Light & Dark)
  function populateCounter(body, isDark) {
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const goldTxt = isDark ? '#E8CFA0' : '#8A6D3B';

    const top = hstack('Top', 8, 0, 4); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(top, [txt('الذكر ٢ من ٤', { size: 13, weight: 'bold', token: 'text/secondary' }), pill('انتقال تلقائي ✓', 'bg/surface-emerald', 'brand/primary')]);
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const dCard = card('Current Dhikr', { bg: 'bg/surface', padH: 20, padV: 20, gap: 6, radius: 22, shadow: !isDark });
    dCard.counterAxisAlignItems = 'CENTER';
    dCard.appendChild(txt('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', { size: 24, weight: 'bold', align: 'CENTER', token: 'brand/primary' }));
    dCard.appendChild(txt('انقر في أي مكان على الدائرة للتسبيح بهدوء', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(dCard); dCard.layoutSizingHorizontal = 'FILL';

    const tapWrap = vstack('Tap Wrap', 12, 0, 6); tapWrap.counterAxisAlignItems = 'CENTER';
    const outer = hstack('Outer Ring', 0, 16, 16); outer.cornerRadius = 999; bindFill(outer, 'bg/surface-gold'); bindStroke(outer, 'brand/accent-gold', 2);
    const circle = vstack('Tap Circle', 4, 0, 0);
    circle.resize(210, 210); circle.primaryAxisSizingMode = 'FIXED'; circle.counterAxisSizingMode = 'FIXED';
    circle.primaryAxisAlignItems = 'CENTER'; circle.counterAxisAlignItems = 'CENTER'; circle.cornerRadius = 999;
    bindFill(circle, 'bg/surface-emerald'); bindStroke(circle, 'brand/primary', 4);
    circle.appendChild(txt('٢٨', { size: 64, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    circle.appendChild(txt('من ٣٣', { size: 16, weight: 'semibold', color: goldTxt, align: 'CENTER' }));
    outer.appendChild(circle); tapWrap.appendChild(outer);
    tapWrap.appendChild(txt('متبقي ٥ فقط ثم ينتقل أوتوماتيكياً للذكر التالي', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(tapWrap); tapWrap.layoutSizingHorizontal = 'FILL';

    const nextStrip = card('Next Up', { bg: 'bg/surface', padH: 16, padV: 12, gap: 4, radius: 16 });
    const nr = hstack('NR', 8, 0, 0); nr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(nr, [txt('التالي تلقائياً: الحَمْدُ لِلَّهِ (٣٣)', { size: 13, weight: 'bold' }), txt('تخطي', { size: 12, weight: 'semibold', token: 'brand/primary' })]);
    nextStrip.appendChild(nr); nr.layoutSizingHorizontal = 'FILL';
    body.appendChild(nextStrip); nextStrip.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('11 — العداد الذكي التلقائي (فاتح)', GAP_X * 2, Y, { dark: false, gap: 14 });
    populateCounter(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('11b — العداد الذكي التلقائي (داكن)', GAP_X * 3, Y, { dark: true, gap: 14 });
    populateCounter(body, true);
    page.appendChild(group);
  }

  // 12 Playlist Complete Celebration
  {
    const { group, body } = createPhoneScreen('12 — إتمام قائمة الأذكار بنجاح', GAP_X * 4, Y, { dark: false, gap: 18 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const center = vstack('Center', 16, 0, 36); center.counterAxisAlignItems = 'CENTER';
    const halo = hstack('Halo', 0, 26, 26); halo.cornerRadius = 999; bindFill(halo, 'bg/surface-emerald'); bindStroke(halo, 'brand/accent-gold', 2);
    halo.appendChild(createLogoNode('light', 74));
    center.appendChild(halo);
    center.appendChild(pill('تقبّل الله منك', 'bg/surface-gold', 'brand/accent-gold', 'sparkles', '#C4A46B'));
    center.appendChild(txt('أتممت قائمة أذكارك!', { size: 25, weight: 'bold', align: 'CENTER' }));
    const sub = txt('تمت إضافة ١٩٩ ذكراً تلقائياً إلى سجل أذكارك اليوم (الإجمالي الآن ٤٦٥ ذكراً).', { size: 14, token: 'text/secondary', align: 'CENTER', lineHeight: 22, wrap: true });
    center.appendChild(sub); sub.layoutSizingHorizontal = 'FILL';
    body.appendChild(center); center.layoutSizingHorizontal = 'FILL';

    const acts = vstack('Acts', 10, 0, 6);
    const b1 = btn('عرض سجل أذكار اليوم', 'primary', { icon: 'sparkles' });
    const b2 = btn('العودة للرئيسية', 'ghost');
    acts.appendChild(b1); b1.layoutSizingHorizontal = 'FILL';
    acts.appendChild(b2); b2.layoutSizingHorizontal = 'FILL';
    body.appendChild(acts); acts.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // 13 & 13b Daily Adhkar Count Log (Light & Dark)
  function populateDailyLog(body, isDark) {
    const head = hstack('Head', 8, 0, 4); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(head, [txt('سجل أذكار اليوم', { size: 21, weight: 'bold' }), pill('الخميس • ٩٣٪', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    const tot = card('Total', { bg: 'bg/surface-emerald', padH: 18, padV: 18, gap: 6, radius: 22 });
    tot.counterAxisAlignItems = 'CENTER';
    tot.appendChild(txt('٤٦٥ ذكراً', { size: 36, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    tot.appendChild(txt('إجمالي تسبيحاتك وأذكارك اليوم • بارك الله فيك', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(tot); tot.layoutSizingHorizontal = 'FILL';

    const log = card('Breakdown', { padH: 16, padV: 14, gap: 10, radius: 20 }); log.counterAxisAlignItems = 'MAX';
    log.appendChild(txt('تفصيل الأذكار المنجزة اليوم', { size: 14, weight: 'bold' }));
    const items = [
      ['سبحان الله وبحمده', '١٠٠ / ١٠٠ ✓'],
      ['أستغفر الله العظيم', '١٠٠ / ١٠٠ ✓'],
      ['اللهم صلّ على محمد', '١٠٠ / ١٠٠ ✓'],
      ['أذكار الصباح والمساء', '١٦٥ / ٢٠٠'],
    ];
    for (const [name, cnt] of items) {
      const r = hstack(name, 8, 0, 6); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      appendRTL(r, [txt(name, { size: 13, weight: 'semibold' }), pill(cnt, cnt.includes('✓') ? 'bg/surface-emerald' : 'bg/surface-gold', cnt.includes('✓') ? 'status/success' : 'brand/accent-gold')]);
      log.appendChild(r); r.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(log); log.layoutSizingHorizontal = 'FILL';

    const prev = card('Prev', { bg: 'bg/surface-subtle', padH: 14, padV: 12, gap: 4, radius: 16 });
    const pr = hstack('PR', 8, 0, 0); pr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(pr, [txt('أمس (الأربعاء)', { size: 12, token: 'text/secondary' }), txt('٥١٠ أذكار ✓', { size: 12, weight: 'bold', token: 'brand/primary' })]);
    prev.appendChild(pr); pr.layoutSizingHorizontal = 'FILL';
    body.appendChild(prev); prev.layoutSizingHorizontal = 'FILL';

    // 7-Day Calm Adhkar Rhythm Strip
    const wk = card('Week Rhythm', { padH: 14, padV: 12, gap: 8, radius: 16 }); wk.counterAxisAlignItems = 'MAX';
    wk.appendChild(txt('التزام الأذكار هذا الأسبوع', { size: 12, weight: 'bold', token: 'text/secondary' }));
    const dRow = hstack('DR', 6, 0, 0);
    const days = [['س', true], ['ح', true], ['ن', true], ['ث', true], ['ر', true], ['خ', true], ['ج', false]];
    const dNodes = days.map(([d, ok]) => {
      const box = hstack(d, 0, 0, 0); box.resize(38, 32); box.primaryAxisSizingMode = 'FIXED'; box.counterAxisSizingMode = 'FIXED';
      box.primaryAxisAlignItems = 'CENTER'; box.counterAxisAlignItems = 'CENTER'; box.cornerRadius = 10;
      bindFill(box, ok ? 'bg/surface-emerald' : 'bg/canvas');
      box.appendChild(txt(ok ? `${d} ✓` : d, { size: 11, weight: 'bold', token: ok ? 'brand/primary' : 'text/tertiary', align: 'CENTER' }));
      return box;
    });
    appendRTL(dRow, dNodes);
    wk.appendChild(dRow);
    body.appendChild(wk); wk.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('13 — سجل أذكار آخر اليوم (فاتح)', GAP_X * 5, Y, { dark: false, activeTab: 'adhkar', gap: 14 });
    populateDailyLog(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('13b — سجل أذكار آخر اليوم (داكن)', GAP_X * 6, Y, { dark: true, activeTab: 'adhkar', gap: 14 });
    populateDailyLog(body, true);
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 12. ROW 5 — SIMPLE SETTINGS & UI STATES (3 SCREENS)
// ----------------------------------------------------------------------------
async function buildSettingsAndStatesRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader('05 — الإعدادات البسيطة والحالات الخاصة (3 شاشات)', 'تحكم مباشر في المظهر (فاتح/داكن)، اللغة (عربي/إنجليزي)، القارئ، والعمل بدون إنترنت.', false));

  const GAP_X = 460;
  const Y = 105;

  function populateSettings(body, isDark) {
    const ic = isDark ? '#8DCBB5' : '#1F5642';
    const mut = isDark ? '#6E7B75' : '#88938E';
    body.appendChild(txt('الإعدادات', { size: 22, weight: 'bold' }));

    // Appearance Segmented
    const th = card('Theme', { padH: 16, padV: 14, gap: 10, radius: 18 });
    const thH = hstack('TH', 8, 0, 0); appendRTL(thH, [iconNode('moon', ic, 18), txt('المظهر', { size: 14, weight: 'bold' })]);
    th.appendChild(thH); thH.layoutSizingHorizontal = 'FILL';
    const seg = hstack('Seg', 6, 4, 4); seg.cornerRadius = 12; bindFill(seg, 'bg/canvas');
    const mNodes = [['فاتح', !isDark], ['داكن', isDark], ['تلقائي', false]].map(([m, act]) => {
      const b = hstack(m, 0, 10, 8); b.primaryAxisAlignItems = 'CENTER'; b.cornerRadius = 9;
      if (act) bindFill(b, 'bg/surface');
      b.appendChild(txt(m, { size: 12, weight: act ? 'bold' : 'medium', token: act ? 'brand/primary' : 'text/secondary', align: 'CENTER' }));
      return b;
    });
    appendRTL(seg, mNodes); for (const n of mNodes) n.layoutSizingHorizontal = 'FILL';
    th.appendChild(seg); seg.layoutSizingHorizontal = 'FILL';
    body.appendChild(th); th.layoutSizingHorizontal = 'FILL';

    // Language Segmented
    const lg = card('Lang', { padH: 16, padV: 14, gap: 10, radius: 18 });
    const lgH = hstack('LH', 8, 0, 0); appendRTL(lgH, [iconNode('globe', ic, 18), txt('اللغة', { size: 14, weight: 'bold' })]);
    lg.appendChild(lgH); lgH.layoutSizingHorizontal = 'FILL';
    const lSeg = hstack('LSeg', 6, 4, 4); lSeg.cornerRadius = 12; bindFill(lSeg, 'bg/canvas');
    const lNodes = [['العربية (RTL)', true], ['English (LTR)', false]].map(([m, act]) => {
      const b = hstack(m, 0, 10, 8); b.primaryAxisAlignItems = 'CENTER'; b.cornerRadius = 9;
      if (act) bindFill(b, 'bg/surface');
      b.appendChild(txt(m, { size: 12, weight: act ? 'bold' : 'medium', token: act ? 'brand/primary' : 'text/secondary', align: 'CENTER' }));
      return b;
    });
    appendRTL(lSeg, lNodes); for (const n of lNodes) n.layoutSizingHorizontal = 'FILL';
    lg.appendChild(lSeg); lSeg.layoutSizingHorizontal = 'FILL';
    body.appendChild(lg); lg.layoutSizingHorizontal = 'FILL';

    // Core Preferences List
    const list = card('Prefs', { padH: 16, padV: 10, gap: 4, radius: 18 });
    const rows = [
      ['وضع الاستخدام', 'متوازن (طفل / شباب / كبار السن)', 'sparkles'],
      ['الشيخ المفضّل للترديد', 'الشيخ الحصري', 'play'],
      ['حجم خط المصحف الافتراضي', 'كبير (26px)', 'book'],
      ['تذكير أذكار الصباح والمساء', '٠٦:٠٠ ص • ٠٥:٠٠ م', 'bell'],
    ];
    for (const [k, v, icon] of rows) {
      const r = hstack(k, 8, 0, 10); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      const rs = hstack('R', 8, 0, 0); appendRTL(rs, [iconNode(icon, ic, 16), txt(k, { size: 13, weight: 'semibold' })]);
      const ls = hstack('L', 4, 0, 0); appendRTL(ls, [txt(v, { size: 11, token: 'text/secondary' }), iconNode('chevronLeft', mut, 14)]);
      appendRTL(r, [rs, ls]); list.appendChild(r); r.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(list); list.layoutSizingHorizontal = 'FILL';

    // Clean Offline & App Version Footer Card
    const ver = card('App Info', { bg: 'bg/surface-subtle', padH: 14, padV: 12, gap: 2, radius: 16 });
    const vr = hstack('VR', 8, 0, 0); vr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(vr, [txt('طمأنينة • الإصدار ١.٠', { size: 12, weight: 'bold' }), pill('يعمل بدون إنترنت ✓', 'bg/surface-emerald', 'status/success')]);
    ver.appendChild(vr); vr.layoutSizingHorizontal = 'FILL';
    body.appendChild(ver); ver.layoutSizingHorizontal = 'FILL';
  }

  {
    const { group, body } = createPhoneScreen('14 — الإعدادات البسيطة (فاتح)', 0, Y, { dark: false, activeTab: 'settings', gap: 14 });
    populateSettings(body, false);
    page.appendChild(group);
  }
  {
    const { group, body } = createPhoneScreen('14b — الإعدادات البسيطة (داكن)', GAP_X, Y, { dark: true, activeTab: 'settings', gap: 14 });
    populateSettings(body, true);
    page.appendChild(group);
  }

  // 15 UI States (Loading, Empty Custom Adhkar, Offline)
  {
    const { group, body } = createPhoneScreen('15 — الحالات الخاصة (تحميل / فارغ / أوفلاين)', GAP_X * 2, Y, { dark: false, gap: 14 });
    body.appendChild(txt('حالات الواجهة (UI States)', { size: 18, weight: 'bold' }));

    const lCard = card('Loading', { padH: 20, padV: 22, gap: 10, radius: 20 }); lCard.counterAxisAlignItems = 'CENTER';
    lCard.appendChild(createLogoNode('light', 58, 0.85, 1.08));
    lCard.appendChild(txt('جاري فتح المصحف...', { size: 14, weight: 'semibold', align: 'CENTER' }));
    lCard.appendChild(txt('مؤشر تنفّس هادئ (3.2 ثانية) بدون دوران', { size: 11, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(lCard); lCard.layoutSizingHorizontal = 'FILL';

    const eCard = card('Empty', { bg: 'bg/surface-emerald', padH: 20, padV: 22, gap: 8, radius: 20 }); eCard.counterAxisAlignItems = 'CENTER';
    eCard.appendChild(iconNode('sparkles', '#C4A46B', 26));
    eCard.appendChild(txt('لم تضف أذكاراً مخصصة بعد', { size: 15, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    const et = txt('اضغط «اكتب ذكراً» لإضافة أذكارك وتحديد العدد والانتقال التلقائي.', { size: 12, token: 'text/secondary', align: 'CENTER', wrap: true });
    eCard.appendChild(et); et.layoutSizingHorizontal = 'FILL';
    body.appendChild(eCard); eCard.layoutSizingHorizontal = 'FILL';

    const oCard = card('Offline', { bg: 'bg/surface-subtle', padH: 18, padV: 16, gap: 6, radius: 18 }); oCard.counterAxisAlignItems = 'MAX';
    oCard.appendChild(txt('يعمل بالكامل بدون إنترنت', { size: 14, weight: 'bold' }));
    const ot = txt('المصحف والتجويد الملوّن والأذكار وسجل اليوم محفوظة على جهازك دائماً.', { size: 12, token: 'text/secondary', wrap: true });
    oCard.appendChild(ot); ot.layoutSizingHorizontal = 'FILL';
    body.appendChild(oCard); oCard.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 13. ROW 6 — ENGLISH EDITION (LTR • LIGHT & DARK — 8 FOCUSED SCREENS)
// ----------------------------------------------------------------------------
async function buildEnglishEditionRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader('06 — English Edition (LTR • Light & Dark • 8 Screens)', 'Full bilingual LTR adaptation of Tuma’ninah v1: Mushaf Tajweed, Listen & Repeat, Smart Auto-Advance Adhkar & Daily Log.', true));

  const GAP_X = 460;
  const Y1 = 105;
  const Y2 = 1015;

  // EN-01 Splash Dark
  {
    const { group, body } = createPhoneScreen('EN-01 — Splash (Dark)', 0, Y1, { dark: true, ltr: true });
    body.primaryAxisAlignItems = 'CENTER'; body.counterAxisAlignItems = 'CENTER'; body.itemSpacing = 18;
    body.appendChild(createLogoNode('dark', 112));
    body.appendChild(txt('Tuma’ninah', { size: 30, weight: 'bold', align: 'CENTER', token: 'brand/primary' }));
    body.appendChild(txt('Calm Quran Reading & Smart Daily Adhkar', { size: 13, token: 'text/secondary', align: 'CENTER' }));
    page.appendChild(group);
  }

  // EN-02 Home Light
  {
    const { group, body } = createPhoneScreen('EN-02 — Home (Light)', GAP_X, Y1, { dark: false, ltr: true, activeTab: 'home', gap: 14 });
    body.appendChild(txt('As-salamu alaykum', { size: 21, weight: 'bold', align: 'LEFT' }));

    const mCard = card('EN Mushaf', { padH: 18, padV: 18, gap: 10, radius: 22, shadow: true });
    mCard.appendChild(pill('Mushaf • Color Tajweed', 'bg/surface-emerald', 'brand/primary', 'book', '#1F5642', true));
    mCard.appendChild(txt('Continue: Surah Al-Mulk (p. 562)', { size: 17, weight: 'bold', align: 'LEFT' }));
    mCard.appendChild(txt('Verse-by-Verse • Sheikh Al-Husary', { size: 12, token: 'text/secondary', align: 'LEFT' }));
    const mb = btn('Open Mushaf Now', 'primary', { icon: 'book', ltr: true });
    mCard.appendChild(mb); mb.layoutSizingHorizontal = 'FILL';
    body.appendChild(mCard); mCard.layoutSizingHorizontal = 'FILL';

    const aCard = card('EN Adhkar', { bg: 'bg/surface-gold', padH: 18, padV: 16, gap: 10, radius: 20 });
    const ah = hstack('AH', 8, 0, 0); ah.primaryAxisAlignItems = 'SPACE_BETWEEN';
    ah.appendChild(txt('Today’s Adhkar', { size: 15, weight: 'bold', align: 'LEFT' }));
    ah.appendChild(txt('365 / 500', { size: 14, weight: 'bold', token: 'brand/primary', align: 'RIGHT' }));
    aCard.appendChild(ah); ah.layoutSizingHorizontal = 'FILL';
    aCard.appendChild(progressBar(73, 314, 8, 'brand/primary', true));
    const ab = btn('Resume Auto-Counter', 'secondary', { icon: 'sparkles', ltr: true });
    aCard.appendChild(ab); ab.layoutSizingHorizontal = 'FILL';
    body.appendChild(aCard); aCard.layoutSizingHorizontal = 'FILL';

    const enQuick = hstack('ENQuick', 10, 0, 0);
    const eq1 = card('EQ1', { padH: 14, padV: 14, gap: 3, radius: 16 });
    eq1.appendChild(txt('Morning Adhkar', { size: 13, weight: 'bold', align: 'LEFT' }));
    eq1.appendChild(txt('Completed ✓', { size: 11, token: 'status/success', align: 'LEFT' }));
    const eq2 = card('EQ2', { padH: 14, padV: 14, gap: 3, radius: 16 });
    eq2.appendChild(txt('Evening Adhkar', { size: 13, weight: 'bold', align: 'LEFT' }));
    eq2.appendChild(txt('12 items • Start', { size: 11, token: 'brand/accent-gold', align: 'LEFT' }));
    enQuick.appendChild(eq1); enQuick.appendChild(eq2);
    eq1.layoutSizingHorizontal = 'FILL'; eq2.layoutSizingHorizontal = 'FILL';
    body.appendChild(enQuick); enQuick.layoutSizingHorizontal = 'FILL';

    const enFoot = card('ENFoot', { bg: 'bg/surface-subtle', padH: 14, padV: 11, gap: 2, radius: 16 });
    enFoot.appendChild(txt('Today: 15 min reading • 465 Adhkar • 7-day streak', { size: 11, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(enFoot); enFoot.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-03 Mushaf Verse-by-Verse + Tajweed (Light)
  {
    const { group, body } = createPhoneScreen('EN-03 — Mushaf Verse + Tajweed (Light)', GAP_X * 2, Y1, { dark: false, ltr: true, activeTab: 'mushaf', gap: 12 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const top = hstack('T', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    top.appendChild(txt('Surah Al-Mulk', { size: 16, weight: 'bold', align: 'LEFT' }));
    top.appendChild(pill('Verse | Page  •  A+', 'bg/surface-subtle', 'brand/primary', null, '#1F5642', true));
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const leg = tajweedLegendStrip(false, true);
    body.appendChild(leg); leg.layoutSizingHorizontal = 'FILL';

    for (const [n, rule, clr] of [['1', 'Qalqalah + Madd', '#C44536'], ['2', 'Idgham', '#1F7A53'], ['3', 'Ikhfa', '#2B6CB0']]) {
      const vc = card(`V${n}`, { bg: n === '1' ? 'bg/surface-emerald' : 'bg/surface', padH: 14, padV: 14, gap: 6, radius: 18 });
      const vr = hstack('VR', 8, 0, 0); vr.primaryAxisAlignItems = 'SPACE_BETWEEN';
      vr.appendChild(txt(`Ayah ${n}`, { size: 12, weight: 'bold', token: 'brand/primary', align: 'LEFT' }));
      const rt = hstack('RT', 4, 8, 3); rt.cornerRadius = 99; rt.fills = solidPaint(clr, 0.14);
      rt.appendChild(txt(rule, { size: 10, weight: 'bold', color: clr, align: 'CENTER' }));
      vr.appendChild(rt); vc.appendChild(vr); vr.layoutSizingHorizontal = 'FILL';
      const vt = txt('Clear resizable Quran script with color-coded Tajweed & tap-to-repeat.', { size: 13, align: 'LEFT', wrap: true });
      vc.appendChild(vt); vt.layoutSizingHorizontal = 'FILL';
      body.appendChild(vc); vc.layoutSizingHorizontal = 'FILL';
    }
    const pb = btn('Listen & Repeat (3×)', 'primary', { icon: 'play', ltr: true });
    body.appendChild(pb); pb.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-03b Mushaf Full Page (Dark)
  {
    const { group, body } = createPhoneScreen('EN-03b — Mushaf Full Page (Dark)', GAP_X * 3, Y1, { dark: true, ltr: true, activeTab: 'mushaf', gap: 12 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const top = hstack('T', 8, 0, 2); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    top.appendChild(txt('Page 562 • Juz 29', { size: 15, weight: 'bold', align: 'LEFT' }));
    top.appendChild(pill('Page Mode', 'bg/surface-emerald', 'brand/primary', null, '#8DCBB5', true));
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';
    const leg = tajweedLegendStrip(true, true);
    body.appendChild(leg); leg.layoutSizingHorizontal = 'FILL';
    const pc = card('Dark Page', { padH: 18, padV: 22, gap: 12, radius: 22 }); pc.counterAxisAlignItems = 'CENTER';
    pc.appendChild(txt('Surah Al-Mulk • Night Tajweed Mode', { size: 13, weight: 'bold', color: '#E8CFA0', align: 'CENTER' }));
    for (const [ln, c] of [
      ['Line 1 — Calm night-reading Mushaf page', '#F4F1EA'],
      ['Line 2 — Idgham highlighted in soft emerald', '#4AC28B'],
      ['Line 3 — Ikhfa highlighted in serene blue', '#63B3ED'],
      ['Line 4 — Tap any verse to repeat after Sheikh', '#A6B1AC'],
    ]) {
      const t = txt(ln, { size: 13, color: c, align: 'CENTER', wrap: true });
      pc.appendChild(t); t.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(pc); pc.layoutSizingHorizontal = 'FILL';
    const pb = btn('Play & Repeat Page', 'primary', { icon: 'play', isDark: true, ltr: true });
    body.appendChild(pb); pb.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-04 Listen & Repeat After Sheikh
  {
    const { group, body } = createPhoneScreen('EN-04 — Listen & Repeat with Sheikh', 0, Y2, { dark: false, ltr: true, gap: 16 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    body.appendChild(txt('Repeat After Sheikh', { size: 19, weight: 'bold', align: 'LEFT' }));
    const st = card('Stage', { padH: 20, padV: 24, gap: 14, radius: 24, shadow: true }); st.counterAxisAlignItems = 'CENTER';
    const h = hstack('H', 0, 24, 24); h.cornerRadius = 999; bindFill(h, 'bg/surface-emerald'); bindStroke(h, 'brand/accent-gold', 2);
    h.appendChild(iconNode('mic', '#1F5642', 34)); st.appendChild(h);
    st.appendChild(pill('Your Turn — Repeat Ayah 1', 'bg/surface-emerald', 'brand/primary', null, '#1F5642', true));
    st.appendChild(txt('Repeat 2 of 3', { size: 22, weight: 'bold', align: 'CENTER' }));
    const d = txt('Sheikh Al-Husary recites, pauses for you to repeat, then advances automatically.', { size: 12, token: 'text/secondary', align: 'CENTER', wrap: true });
    st.appendChild(d); d.layoutSizingHorizontal = 'FILL';
    body.appendChild(st); st.layoutSizingHorizontal = 'FILL';
    const b = btn('Pause / Next Ayah', 'primary', { icon: 'play', ltr: true });
    body.appendChild(b); b.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-05 Adhkar Hub & Custom Dhikr
  {
    const { group, body } = createPhoneScreen('EN-05 — Adhkar Hub & Custom List', GAP_X, Y2, { dark: false, ltr: true, activeTab: 'adhkar', gap: 12 });
    const head = hstack('H', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    head.appendChild(txt('Daily Adhkar', { size: 21, weight: 'bold', align: 'LEFT' }));
    head.appendChild(pill('+ Write Dhikr', 'bg/surface-emerald', 'brand/primary', null, '#1F5642', true));
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    for (const [t, s, st] of [
      ['Morning Adhkar', '12 items • Auto-advance', 'Done ✓'],
      ['Evening Adhkar', '12 items • 5 min', 'Start'],
      ['My Custom Dhikr List', 'SubhanAllah (33) → Alhamdulillah (33) → Astaghfirullah (100)', '3 items'],
    ]) {
      const cc = card(t, { padH: 14, padV: 14, gap: 4, radius: 16 });
      const tr = hstack('TR', 8, 0, 0); tr.primaryAxisAlignItems = 'SPACE_BETWEEN';
      tr.appendChild(txt(t, { size: 14, weight: 'bold', align: 'LEFT' }));
      tr.appendChild(pill(st, 'bg/surface-gold', 'brand/accent-gold', null, '#C4A46B', true));
      cc.appendChild(tr); tr.layoutSizingHorizontal = 'FILL';
      cc.appendChild(txt(s, { size: 11, token: 'text/secondary', align: 'LEFT', wrap: true }));
      body.appendChild(cc); cc.layoutSizingHorizontal = 'FILL';
    }

    const enLogBtn = btn('View Today’s Adhkar Log (465)', 'secondary', { icon: 'sparkles', ltr: true });
    body.appendChild(enLogBtn); enLogBtn.layoutSizingHorizontal = 'FILL';
    const enAddBtn = btn('+ Write Custom Dhikr', 'primary', { icon: 'plus', ltr: true });
    body.appendChild(enAddBtn); enAddBtn.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-06 Smart Auto-Advance Counter (Dark)
  {
    const { group, body } = createPhoneScreen('EN-06 — Auto-Advance Counter (Dark)', GAP_X * 2, Y2, { dark: true, ltr: true, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const top = hstack('T', 8, 0, 4); top.primaryAxisAlignItems = 'SPACE_BETWEEN';
    top.appendChild(txt('Dhikr 2 of 4', { size: 13, weight: 'bold', token: 'text/secondary', align: 'LEFT' }));
    top.appendChild(pill('Auto-Advance ON ✓', 'bg/surface-emerald', 'brand/primary', null, '#8DCBB5', true));
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const dc = card('D', { padH: 20, padV: 18, gap: 6, radius: 22 }); dc.counterAxisAlignItems = 'CENTER';
    dc.appendChild(txt('SubhanAllahi wa bihamdihi', { size: 20, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    dc.appendChild(txt('Tap anywhere on the circle to count', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(dc); dc.layoutSizingHorizontal = 'FILL';

    const tw = vstack('TW', 10, 0, 4); tw.counterAxisAlignItems = 'CENTER';
    const c = vstack('C', 4, 0, 0); c.resize(200, 200); c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED';
    c.primaryAxisAlignItems = 'CENTER'; c.counterAxisAlignItems = 'CENTER'; c.cornerRadius = 999;
    bindFill(c, 'bg/surface-emerald'); bindStroke(c, 'brand/accent-gold', 3.5);
    c.appendChild(txt('28', { size: 60, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    c.appendChild(txt('of 33', { size: 15, weight: 'semibold', color: '#E8CFA0', align: 'CENTER' }));
    tw.appendChild(c); body.appendChild(tw); tw.layoutSizingHorizontal = 'FILL';

    const ns = card('Next', { padH: 16, padV: 12, gap: 2, radius: 16 });
    ns.appendChild(txt('Up next automatically: Alhamdulillah (33)', { size: 12, weight: 'bold', align: 'LEFT' }));
    body.appendChild(ns); ns.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // EN-07 Daily Adhkar Count Log & Settings (Light)
  {
    const { group, body } = createPhoneScreen('EN-07 — Daily Adhkar Log (Light)', GAP_X * 3, Y2, { dark: false, ltr: true, activeTab: 'settings', gap: 14 });
    body.appendChild(txt('Today’s Adhkar Log', { size: 21, weight: 'bold', align: 'LEFT' }));
    const tot = card('Tot', { bg: 'bg/surface-emerald', padH: 18, padV: 18, gap: 4, radius: 22 }); tot.counterAxisAlignItems = 'CENTER';
    tot.appendChild(txt('465 Total', { size: 34, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    tot.appendChild(txt('Completed today • Offline synced', { size: 12, token: 'text/secondary', align: 'CENTER' }));
    body.appendChild(tot); tot.layoutSizingHorizontal = 'FILL';

    const log = card('Log', { padH: 16, padV: 14, gap: 10, radius: 20 });
    for (const [k, v] of [['SubhanAllah', '100 / 100 ✓'], ['Astaghfirullah', '100 / 100 ✓'], ['Salawat', '100 / 100 ✓'], ['Morning & Evening', '165 / 200']]) {
      const r = hstack(k, 8, 0, 5); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      r.appendChild(txt(k, { size: 13, weight: 'semibold', align: 'LEFT' }));
      r.appendChild(pill(v, v.includes('✓') ? 'bg/surface-emerald' : 'bg/surface-gold', v.includes('✓') ? 'status/success' : 'brand/accent-gold', null, '#1F7A53', true));
      log.appendChild(r); r.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(log); log.layoutSizingHorizontal = 'FILL';

    const enVer = card('ENVer', { bg: 'bg/surface-subtle', padH: 14, padV: 12, gap: 2, radius: 16 });
    const evr = hstack('EVR', 8, 0, 0); evr.primaryAxisAlignItems = 'SPACE_BETWEEN';
    evr.appendChild(txt('Tuma’ninah v1.0', { size: 12, weight: 'bold', align: 'LEFT' }));
    evr.appendChild(pill('100% Offline Ready ✓', 'bg/surface-emerald', 'status/success', null, '#1F7A53', true));
    enVer.appendChild(evr); evr.layoutSizingHorizontal = 'FILL';
    body.appendChild(enVer); enVer.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 13b. ROW 7 — PHASE 2 (v2): PARENT-POWERED KIDS REWARDS & FAMILY/FRIENDS CIRCLES (4 SCREENS)
// ----------------------------------------------------------------------------
async function buildParentRewardsAndCirclesRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader(
    '07 — تصميم المرحلة الثانية (v2): هدايا الأطفال مع ولي الأمر + حساب العائلة والأصحاب (4 شاشات)',
    'نظام النقاط والهدايا البسيطة (شوكولاتة، كيكة، كاندي، لعبة بطل خارق / عروسة) بإشراف ولي الأمر + إضافة أطفال وأصدقاء ومجموعات.',
    false
  ));

  const GAP_X = 460;
  const Y = 105;

  // P-01: First-Time Parent Explainer for Kids Rewards
  {
    const { group, body } = createPhoneScreen('P-01 — رسالة لولي الأمر عند تفعيل وضع الطفل', 0, Y, { dark: false, gap: 14 });
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';

    const top = vstack('ParentIntro', 14, 0, 6); top.counterAxisAlignItems = 'MAX';
    top.appendChild(pill('لوحة ولي الأمر • المرحلة الثانية v2', 'bg/surface-gold', 'brand/accent-gold', 'sparkles', '#C4A46B'));
    top.appendChild(txt('شجّع طفلك بالهدايا التي يحبها 🎁', { size: 21, weight: 'bold' }));
    const exp = txt('كلما قرأ طفلك أو ردّد آيات أو سبّح، يجمع نقاطاً ونجوماً — ويمكنه استبدالها بهدايا بسيطة تحددها أنت وتُحضرها له بنفسك!', {
      size: 13, token: 'text/secondary', lineHeight: 21, wrap: true,
    });
    top.appendChild(exp); exp.layoutSizingHorizontal = 'FILL';

    // Boy / Girl selector for tailored toy suggestions
    const gCard = card('ChildType', { padH: 16, padV: 14, gap: 10, radius: 18 }); gCard.counterAxisAlignItems = 'MAX';
    gCard.appendChild(txt('تخصيص هدايا الطفل', { size: 13, weight: 'bold', token: 'text/secondary' }));
    const gRow = hstack('GR', 10, 0, 0);
    const boy = card('Boy', { bg: 'bg/surface-emerald', padH: 12, padV: 12, gap: 3, radius: 14, borderToken: 'brand/primary' });
    boy.strokeWeight = 2; boy.counterAxisAlignItems = 'CENTER';
    boy.appendChild(txt('ولد 🦸‍♂️', { size: 15, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    boy.appendChild(txt('هدايا: بطل خارق، شوكولاتة...', { size: 10, token: 'text/secondary', align: 'CENTER' }));
    const girl = card('Girl', { bg: 'bg/canvas', padH: 12, padV: 12, gap: 3, radius: 14 });
    girl.counterAxisAlignItems = 'CENTER';
    girl.appendChild(txt('بنت 🪆', { size: 15, weight: 'bold', align: 'CENTER' }));
    girl.appendChild(txt('هدايا: عروسة لعبة، كيكة...', { size: 10, token: 'text/secondary', align: 'CENTER' }));
    appendRTL(gRow, [boy, girl]); boy.layoutSizingHorizontal = 'FILL'; girl.layoutSizingHorizontal = 'FILL';
    gCard.appendChild(gRow); gRow.layoutSizingHorizontal = 'FILL';
    top.appendChild(gCard); gCard.layoutSizingHorizontal = 'FILL';

    // How it works 3 crisp steps
    const how = card('How', { bg: 'bg/surface-emerald', padH: 16, padV: 14, gap: 8, radius: 18 }); how.counterAxisAlignItems = 'MAX';
    how.appendChild(txt('كيف يعمل نظام الهدايا؟', { size: 13, weight: 'bold', token: 'brand/primary' }));
    for (const step of ['١. الطفل يقرأ ويردّد فيجمع النقاط تلقائياً.', '٢. يختار هدية من المتجر (مثل شوكولاتة أو لعبة) ويطلبها.', '٣. يصلك تنبيه لتوافق عليها وتفرحه بها بنفسك!']) {
      how.appendChild(txt(step, { size: 12, token: 'text/secondary', wrap: true }));
    }
    top.appendChild(how); how.layoutSizingHorizontal = 'FILL';
    body.appendChild(top); top.layoutSizingHorizontal = 'FILL';

    const ok = btn('تفعيل نظام الهدايا لطفلي', 'primary', { icon: 'check' });
    body.appendChild(ok); ok.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // P-02: Kids Reward Store ("متجر هدايا البطل — استبدال النقاط")
  {
    const { group, body } = createPhoneScreen('P-02 — متجر هدايا الطفل (استبدال النقاط)', GAP_X, Y, { dark: false, gap: 12 });

    const head = hstack('H', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(head, [txt('متجر هداياي 🎁', { size: 20, weight: 'bold' }), pill('رصيدك: ١٢٠ نقطة ⭐', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    const note = txt('اختر الهدية التي تريدها وسنرسل طلباً لماما أو بابا لإحضارها لك!', { size: 12, token: 'text/secondary', wrap: true });
    body.appendChild(note); note.layoutSizingHorizontal = 'FILL';

    const gifts = [
      { icon: '🍭', name: 'مصاصة أو كاندي', pts: '٢٠ نقطة', ready: true },
      { icon: '🍫', name: 'شوكولاتة لذيذة', pts: '٣٠ نقطة', ready: true },
      { icon: '🍰', name: 'قطعة كيكة', pts: '٥٠ نقطة', ready: true },
      { icon: '🦸‍♂️', name: 'لعبة بطل خارق (أو عروسة 🪆)', pts: '١٥٠ نقطة • باقي ٣٠', ready: false },
    ];
    for (const g of gifts) {
      const gc = card(g.name, { bg: g.ready ? 'bg/surface' : 'bg/surface-subtle', padH: 14, padV: 13, gap: 0, radius: 18, shadow: g.ready });
      const r = hstack('R', 10, 0, 0); r.primaryAxisAlignItems = 'SPACE_BETWEEN';

      const em = hstack('Em', 0, 0, 0); em.resize(42, 42); em.primaryAxisSizingMode = 'FIXED'; em.counterAxisSizingMode = 'FIXED';
      em.primaryAxisAlignItems = 'CENTER'; em.counterAxisAlignItems = 'CENTER'; em.cornerRadius = 14;
      bindFill(em, g.ready ? 'bg/surface-gold' : 'bg/canvas');
      em.appendChild(txt(g.icon, { size: 22, align: 'CENTER' }));

      const info = vstack('I', 2, 0, 0); info.counterAxisAlignItems = 'MAX';
      info.appendChild(txt(g.name, { size: 13, weight: 'bold' }));
      info.appendChild(txt(g.pts, { size: 11, token: g.ready ? 'brand/primary' : 'text/tertiary' }));

      const rg = hstack('RG', 10, 0, 0); appendRTL(rg, [em, info]);
      const act = g.ready
        ? pill('اطلبها الآن', 'bg/surface-emerald', 'brand/primary')
        : pill('قريباً 🔒', 'bg/canvas', 'text/tertiary');

      appendRTL(r, [rg, act]);
      gc.appendChild(r); r.layoutSizingHorizontal = 'FILL';
      body.appendChild(gc); gc.layoutSizingHorizontal = 'FILL';
    }

    const customGiftBtn = btn('اطلب هدية خاصة من ماما أو بابا 💌', 'primary', { icon: 'sparkles' });
    body.appendChild(customGiftBtn); customGiftBtn.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // P-03: Parent Approval & Custom Gift Manager ("موافقة ولي الأمر على الهدايا")
  {
    const { group, body } = createPhoneScreen('P-03 — إدارة وموافقة ولي الأمر', GAP_X * 2, Y, { dark: false, gap: 14 });

    const head = hstack('H', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(head, [txt('إشراف ولي الأمر', { size: 20, weight: 'bold' }), pill('طلب جديد (١)', 'bg/surface-gold', 'brand/accent-gold')]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    // Pending Gift Request Card
    const req = card('Pending Request', { bg: 'bg/surface-gold', padH: 16, padV: 16, gap: 10, radius: 20, borderToken: 'brand/accent-gold' });
    req.strokeWeight = 1.5; req.counterAxisAlignItems = 'MAX';
    req.appendChild(pill('طلب هدية من آدم (٧ سنوات)', 'bg/surface', 'brand/accent-gold'));
    req.appendChild(txt('🍫 شوكولاتة لذيذة (٣٠ نقطة)', { size: 16, weight: 'bold' }));
    req.appendChild(txt('أتمّ آدم ترديد سورة الإخلاص و ٧ أذكار اليوم بنجاح!', { size: 12, token: 'text/secondary', wrap: true }));
    const appBtn = btn('موافقة وتسليم الهدية ✓', 'primary', { icon: 'check' });
    req.appendChild(appBtn); appBtn.layoutSizingHorizontal = 'FILL';
    body.appendChild(req); req.layoutSizingHorizontal = 'FILL';

    // Parent Gift Price Customization
    const cust = card('Custom Gifts', { padH: 16, padV: 14, gap: 10, radius: 18 }); cust.counterAxisAlignItems = 'MAX';
    cust.appendChild(txt('هدايا الأطفال النشطة (قابلة للتعديل)', { size: 13, weight: 'bold' }));
    for (const [n, p] of [['🍭 مصاصة / كاندي', '٢٠ نقطة'], ['🍫 شوكولاتة', '٣٠ نقطة'], ['🍰 قطعة كيكة', '٥٠ نقطة'], ['🦸‍♂️ بطل خارق / 🪆 عروسة', '١٥٠ نقطة']]) {
      const r = hstack(n, 8, 0, 4); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      appendRTL(r, [txt(n, { size: 13, weight: 'medium' }), txt(p, { size: 12, weight: 'bold', token: 'brand/primary' })]);
      cust.appendChild(r); r.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(cust); cust.layoutSizingHorizontal = 'FILL';

    const addG = btn('+ أضف هدية مخصصة جديدة', 'ghost');
    body.appendChild(addG); addG.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // P-04: Account Hub — Kids, Friends & Study Circles (v2 Social & Family)
  {
    const { group, body } = createPhoneScreen('P-04 — حساب العائلة والأصحاب والمجموعات', GAP_X * 3, Y, { dark: false, activeTab: 'settings', gap: 12 });

    const head = hstack('H', 8, 0, 2); head.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(head, [txt('العائلة والأصحاب', { size: 20, weight: 'bold' }), pill('إضافة اختيارية • v2', 'bg/surface-emerald', 'brand/primary')]);
    body.appendChild(head); head.layoutSizingHorizontal = 'FILL';

    // My Children Section
    const kidsSec = card('Kids List', { padH: 15, padV: 14, gap: 10, radius: 18, shadow: true }); kidsSec.counterAxisAlignItems = 'MAX';
    const kh = hstack('KH', 8, 0, 0); kh.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(kh, [txt('أطفالي (حسابات فرعية)', { size: 14, weight: 'bold' }), txt('+ إضافة طفل', { size: 12, weight: 'bold', token: 'brand/primary' })]);
    kidsSec.appendChild(kh); kh.layoutSizingHorizontal = 'FILL';

    for (const [nm, info, pts] of [['آدم (ولد • ٧ سنوات)', 'سورة الإخلاص • ١ طلب هدية', '١٢٠ ⭐'], ['مريم (بنت • ٥ سنوات)', 'سورة الفاتحة • أذكار الصباح', '٨٥ ⭐']]) {
      const kr = hstack(nm, 8, 10, 8); kr.cornerRadius = 12; kr.primaryAxisAlignItems = 'SPACE_BETWEEN'; bindFill(kr, 'bg/canvas');
      const ki = vstack('KI', 1, 0, 0); ki.counterAxisAlignItems = 'MAX';
      ki.appendChild(txt(nm, { size: 13, weight: 'bold' }));
      ki.appendChild(txt(info, { size: 10, token: 'text/secondary' }));
      appendRTL(kr, [ki, pill(pts, 'bg/surface-gold', 'brand/accent-gold')]);
      kidsSec.appendChild(kr); kr.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(kidsSec); kidsSec.layoutSizingHorizontal = 'FILL';

    // Friends & Circles Section
    const grpSec = card('Circles', { padH: 15, padV: 14, gap: 10, radius: 18 }); grpSec.counterAxisAlignItems = 'MAX';
    const gh = hstack('GH', 8, 0, 0); gh.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(gh, [txt('أصحابي ومجموعاتي', { size: 14, weight: 'bold' }), txt('+ إنشاء مجموعة', { size: 12, weight: 'bold', token: 'brand/primary' })]);
    grpSec.appendChild(gh); gh.layoutSizingHorizontal = 'FILL';

    for (const [gn, gi] of [['مجموعة زملاء الفجر', '٦ أصدقاء • ٥ أتمّوا أذكار الصباح اليوم'], ['عائلة بدير', '٤ أفراد • قراءة سورة الكهف يوم الجمعة']]) {
      const gr = hstack(gn, 8, 10, 8); gr.cornerRadius = 12; gr.primaryAxisAlignItems = 'SPACE_BETWEEN'; bindFill(gr, 'bg/surface-emerald');
      const giCol = vstack('GIC', 1, 0, 0); giCol.counterAxisAlignItems = 'MAX';
      giCol.appendChild(txt(gn, { size: 13, weight: 'bold', token: 'brand/primary' }));
      giCol.appendChild(txt(gi, { size: 10, token: 'text/secondary' }));
      appendRTL(gr, [giCol, iconNode('chevronLeft', '#1F5642', 14)]);
      grpSec.appendChild(gr); gr.layoutSizingHorizontal = 'FILL';
    }
    body.appendChild(grpSec); grpSec.layoutSizingHorizontal = 'FILL';

    const inviteBtn = btn('دعوة صديق أو فرد من العائلة', 'primary', { icon: 'plus' });
    body.appendChild(inviteBtn); inviteBtn.layoutSizingHorizontal = 'FILL';

    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 13c. ROW 8 — TABLET / IPAD LANDSCAPE EDITION (1024 x 768 — 4 FLAGSHIP SCREENS)
// ----------------------------------------------------------------------------
function createTabletScreen(title, x, y, opts = {}) {
  const isDark = !!opts.dark;
  const group = vstack(`Tablet / ${title}`, 14, 0, 0);
  group.x = x; group.y = y;

  CTX.currentTheme = 'light';
  const header = hstack('Tablet Label', 8, 4, 0);
  const badge = pill('iPad • 1024×768 • ' + (isDark ? 'Dark' : 'Light'), isDark ? 'bg/surface-emerald' : 'bg/surface-subtle', 'text/secondary');
  const titleTxt = txt(title, { size: 16, weight: 'bold', color: '#141917', align: 'RIGHT' });
  appendRTL(header, [titleTxt, badge]);
  group.appendChild(header); header.layoutSizingHorizontal = 'FILL';

  CTX.currentTheme = isDark ? 'dark' : 'light';
  const tab = figma.createFrame();
  tab.name = title; tab.resize(1024, 768); tab.cornerRadius = 32; tab.clipsContent = true;
  tab.layoutMode = 'VERTICAL'; tab.primaryAxisSizingMode = 'FIXED'; tab.counterAxisSizingMode = 'FIXED'; tab.itemSpacing = 0;
  bindFill(tab, 'bg/canvas'); bindStroke(tab, 'border/strong', 2);
  if (CTX.effects.phone) CTX.pendingEffects.push({ node: tab, styleId: CTX.effects.phone.id });
  if (CTX.hasMultiMode && CTX.colorCollection) {
    tab.setExplicitVariableModeForCollection(CTX.colorCollection, isDark ? CTX.darkModeId : CTX.lightModeId);
  }

  // Minimal iPad Status Bar
  const sbar = hstack('iPad Status Bar', 0, 28, 10);
  sbar.resize(1024, 34); sbar.primaryAxisSizingMode = 'FIXED'; sbar.counterAxisSizingMode = 'FIXED';
  sbar.primaryAxisAlignItems = 'SPACE_BETWEEN'; sbar.counterAxisAlignItems = 'CENTER';
  sbar.appendChild(txt('9:41 AM  •  Thu Dec 17', { size: 12, weight: 'semibold', align: 'LEFT', token: 'text/secondary' }));
  sbar.appendChild(txt('100%  🔋', { size: 12, weight: 'semibold', align: 'RIGHT', token: 'text/secondary' }));
  tab.appendChild(sbar);

  const body = vstack('Tablet Content', opts.gap ?? 12, opts.padH ?? 24, opts.padV ?? 12);
  tab.appendChild(body);
  body.layoutSizingHorizontal = 'FILL'; body.layoutSizingVertical = 'FILL';
  group.appendChild(tab);
  return { group, tab, body };
}

async function buildTabletLandscapeRow(page) {
  CTX.currentTheme = 'light';
  page.appendChild(sectionHeader(
    '08 — تصميم التابلت والآيباد (iPad Landscape • 1024×768 — 4 شاشات)',
    'عرض المصحف بصفحتين متقابلتين (فاتح وداكن) مثل المصحف المطبوع تماماً + شاشة الأذكار المقسومة + شاشة الطفل والهدايا على التابلت.',
    false
  ));

  const GAP_X = 1100;
  const Y1 = 105;
  const Y2 = 960;

  function populateTabletMushafSpread(body, isDark) {
    body.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const cIdgham = isDark ? '#4AC28B' : '#1F7A53';
    const cIkhfa = isDark ? '#63B3ED' : '#2B6CB0';
    const cQalqalah = isDark ? '#FC8181' : '#C44536';
    const icColor = isDark ? '#F4F1EA' : '#141917';
    const goldTxt = isDark ? '#E8CFA0' : '#8A6D3B';

    function tBtn(ic, bg = 'bg/surface', hex = icColor, sz = 38) {
      const b = hstack(ic, 0, 0, 0); b.resize(sz, sz); b.primaryAxisSizingMode = 'FIXED'; b.counterAxisSizingMode = 'FIXED';
      b.primaryAxisAlignItems = 'CENTER'; b.counterAxisAlignItems = 'CENTER'; b.cornerRadius = 999;
      bindFill(b, bg); bindStroke(b, 'border/subtle', 1); b.appendChild(iconNode(ic, hex, 17));
      return b;
    }

    // 1. Floating iPad Top Bar
    const topBar = hstack('iPad Top Bar', 12, 0, 0); topBar.primaryAxisAlignItems = 'SPACE_BETWEEN';
    const infoPill = vstack('Info', 1, 28, 6); infoPill.cornerRadius = 999; infoPill.counterAxisAlignItems = 'CENTER';
    bindFill(infoPill, 'bg/surface'); bindStroke(infoPill, 'border/subtle', 1);
    infoPill.appendChild(txt('سورة الإسراء والكهف', { size: 13, weight: 'bold', align: 'CENTER' }));
    infoPill.appendChild(txt('صفحة ٢٩٣ – ٢٩٤  •  الجزء ١٥  •  الحزب ٣٠', { size: 10, token: 'text/secondary', align: 'CENTER' }));

    const rightTools = hstack('RT', 8, 0, 0); appendRTL(rightTools, [tBtn('settings'), tBtn('bookmark', 'bg/surface', '#C4A46B')]);
    const leftTools = hstack('LT', 8, 0, 0); appendRTL(leftTools, [tBtn('book', 'brand/primary', isDark ? '#111513' : '#FFFFFF'), tBtn('mic')]);
    appendRTL(topBar, [rightTools, infoPill, leftTools]);
    body.appendChild(topBar); topBar.layoutSizingHorizontal = 'FILL';

    // 2. TWO-PAGE OPEN MUSHAF SPREAD (Right Page 293 | Center Spine | Left Page 294)
    const spread = hstack('Open Mushaf Spread', 0, 0, 0);
    spread.counterAxisAlignItems = 'MIN';

    // Right Page (Page 293 — Ending Al-Isra + Opening Al-Kahf + Active Golden Focus Pill)
    const rightPg = vstack('Page 293 (Right)', 10, 24, 16);
    rightPg.counterAxisAlignItems = 'CENTER';
    const rLines = [
      'وَبِالْحَقِّ أَنزَلْنَاهُ وَبِالْحَقِّ نَزَلَ ۗ وَمَا أَرْسَلْنَاكَ إِلَّا مُبَشِّرًا وَنَذِيرًا ﴿١٠٥﴾',
      'وَقُرْآنًا فَرَقْنَاهُ لِتَقْرَأَهُ عَلَى النَّاسِ عَلَىٰ مُكْثٍ وَنَزَّلْنَاهُ تَنزِيلًا ﴿١٠٦﴾',
      'قُلِ ادْعُوا اللَّهَ أَوِ ادْعُوا الرَّحْمَٰنَ ۖ أَيًّا مَّا تَدْعُوا فَلَهُ الْأَسْمَاءُ الْحُسْنَىٰ ﴿١١٠﴾',
      'وَقُلِ الْحَمْدُ لِلَّهِ الَّذِي لَمْ يَتَّخِذْ وَلَدًا وَلَمْ يَكُن لَّهُ شَرِيكٌ فِي الْمُلْكِ ﴿١١١﴾',
    ];
    for (const ln of rLines) {
      const t = txt(ln, { size: 15, weight: 'medium', align: 'CENTER', lineHeight: 28, wrap: true });
      rightPg.appendChild(t); t.layoutSizingHorizontal = 'FILL';
    }

    // Ornamental Surah Al-Kahf Header
    const sBar = hstack('Surah Kahf Bar', 8, 20, 9); sBar.cornerRadius = 10; sBar.primaryAxisAlignItems = 'CENTER';
    bindFill(sBar, 'bg/surface-gold'); bindStroke(sBar, 'brand/accent-gold', 1.4);
    sBar.appendChild(txt('❖   سُورَةُ الكَهْفِ   ❖', { size: 15, weight: 'bold', color: goldTxt, align: 'CENTER' }));
    rightPg.appendChild(sBar); sBar.layoutSizingHorizontal = 'FILL';
    rightPg.appendChild(txt('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', { size: 16, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));

    // Golden Active-Verse Focus Pill (exactly like the reference!)
    const focus = vstack('Golden Active Focus Pill', 4, 18, 12);
    focus.cornerRadius = 24; focus.counterAxisAlignItems = 'CENTER';
    bindFill(focus, 'bg/surface'); focus.strokes = solidPaint('#E2A93B'); focus.strokeWeight = 2.5;
    if (CTX.effects.card) CTX.pendingEffects.push({ node: focus, styleId: CTX.effects.card.id });
    const fStr = 'الْحَمْدُ لِلَّهِ الَّذِي أَنزَلَ عَلَىٰ عَبْدِهِ الْكِتَابَ وَلَمْ يَجْعَل لَّهُ عِوَجَا ﴿١﴾';
    const fTxt = coloredTajweedText(fStr, [[24, 30, cIkhfa], [38, 44, cQalqalah], [61, 71, cIdgham]], { size: 18, weight: 'bold', align: 'CENTER', lineHeight: 32, wrap: true });
    focus.appendChild(fTxt); fTxt.layoutSizingHorizontal = 'FILL';
    rightPg.appendChild(focus); focus.layoutSizingHorizontal = 'FILL';

    rightPg.appendChild(txt('قَيِّمًا لِّيُنذِرَ بَأْسًا شَدِيدًا مِّن لَّدُنْهُ وَيُبَشِّرَ الْمُؤْمِنِينَ الَّذِينَ يَعْمَلُونَ الصَّالِحَاتِ ﴿٢﴾', { size: 15, weight: 'medium', align: 'CENTER', lineHeight: 28, wrap: true }));
    rightPg.appendChild(txt('مَّاكِثِينَ فِيهِ أَبَدًا ﴿٣﴾   وَيُنذِرَ الَّذِينَ قَالُوا اتَّخَذَ اللَّهُ وَلَدًا ﴿٤﴾', { size: 15, weight: 'medium', align: 'CENTER', lineHeight: 28, wrap: true }));
    rightPg.appendChild(pill('٢٩٣', 'bg/surface-gold', 'brand/accent-gold'));

    // Center Book Spine Divider
    const spine = figma.createFrame();
    spine.name = 'Book Spine'; spine.resize(2, 560);
    spine.fills = solidPaint(isDark ? '#2A332E' : '#DED6C6');

    // Left Page (Page 294 — Continuing Surah Al-Kahf)
    const leftPg = vstack('Page 294 (Left)', 13, 24, 16);
    leftPg.counterAxisAlignItems = 'CENTER';
    const lLines = [
      'مَّا لَهُم بِهِ مِنْ عِلْمٍ وَلَا لِآبَائِهِمْ ۚ كَبُرَتْ كَلِمَةً تَخْرُجُ مِنْ أَفْوَاهِهِمْ ﴿٥﴾',
      'فَلَعَلَّكَ بَاخِعٌ نَّفْسَكَ عَلَىٰ آثَارِهِمْ إِن لَّمْ يُؤْمِنُوا بِهَٰذَا الْحَدِيثِ أَسَفًا ﴿٦﴾',
      'إِنَّا جَعَلْنَا مَا عَلَى الْأَرْضِ زِينَةً لَّهَا لِنَبْلُوَهُمْ أَيُّهُمْ أَحْسَنُ عَمَلًا ﴿٧﴾',
      'وَإِنَّا لَجَاعِلُونَ مَا عَلَيْهَا صَعِيدًا جُرُزًا ﴿٨﴾  أَمْ حَسِبْتَ أَنَّ أَصْحَابَ الْكَهْفِ ﴿٩﴾',
      'إِذْ أَوَى الْفِتْيَةُ إِلَى الْكَهْفِ فَقَالُوا رَبَّنَا آتِنَا مِن لَّدُنكَ رَحْمَةً ﴿١٠﴾',
      'فَضَرَبْنَا عَلَىٰ آذَانِهِمْ فِي الْكَهْفِ سِنِينَ عَدَدًا ﴿١١﴾  ثُمَّ بَعَثْنَاهُمْ ﴿١٢﴾',
      'نَّحْنُ نَقُصُّ عَلَيْكَ نَبَأَهُم بِالْحَقِّ ۚ إِنَّهُمْ فِتْيَةٌ آمَنُوا بِرَبِّهِمْ وَزِدْنَاهُمْ هُدًى ﴿١٣﴾',
      'وَرَبَطْنَا عَلَىٰ قُلُوبِهِمْ إِذْ قَامُوا فَقَالُوا رَبُّنَا رَبُّ السَّمَاوَاتِ وَالْأَرْضِ ﴿١٤﴾',
      'هَٰؤُلَاءِ قَوْمُنَا اتَّخَذُوا مِن دُونِهِ آلِهَةً ۖ لَّوْلَا يَأْتُونَ عَلَيْهِم بِسُلْطَانٍ بَيِّنٍ ﴿١٥﴾',
    ];
    for (const ln of lLines) {
      const t = coloredTajweedText(ln, [[0, 14, cIdgham], [15, 25, cIkhfa]], { size: 15, weight: 'medium', align: 'CENTER', lineHeight: 30, wrap: true });
      leftPg.appendChild(t); t.layoutSizingHorizontal = 'FILL';
    }
    leftPg.appendChild(pill('٢٩٤', 'bg/surface-gold', 'brand/accent-gold'));

    appendRTL(spread, [rightPg, spine, leftPg]);
    rightPg.layoutSizingHorizontal = 'FILL';
    leftPg.layoutSizingHorizontal = 'FILL';
    body.appendChild(spread); spread.layoutSizingHorizontal = 'FILL';

    // 3. Floating Minimal Circular Bottom Dock (Centered)
    const dock = hstack('iPad Bottom Dock', 14, 16, 6); dock.primaryAxisAlignItems = 'CENTER'; dock.counterAxisAlignItems = 'CENTER';
    const dMain = hstack('Rec', 0, 0, 0); dMain.resize(50, 50); dMain.primaryAxisSizingMode = 'FIXED'; dMain.counterAxisSizingMode = 'FIXED';
    dMain.primaryAxisAlignItems = 'CENTER'; dMain.counterAxisAlignItems = 'CENTER'; dMain.cornerRadius = 999; bindFill(dMain, 'brand/primary');
    dMain.appendChild(iconNode('mic', isDark ? '#111513' : '#FFFFFF', 20));
    appendRTL(dock, [
      tBtn('sparkles', 'bg/surface', '#C4A46B', 42),
      tBtn('play', 'bg/surface-gold', '#8A6D3B', 44),
      dMain,
      tBtn('search', 'bg/surface', icColor, 42),
      pill('ص ٢٩٣ – ٢٩٤', 'bg/surface', 'text/secondary'),
    ]);
    body.appendChild(dock); dock.layoutSizingHorizontal = 'FILL';
  }

  // TAB-01: iPad Double-Page Mushaf Spread (Light)
  {
    const { group, body } = createTabletScreen('TAB-01 — المصحف على التابلت: صفحتين متقابلتين (فاتح)', 0, Y1, { dark: false, gap: 10 });
    populateTabletMushafSpread(body, false);
    page.appendChild(group);
  }

  // TAB-01b: iPad Double-Page Mushaf Spread (Dark)
  {
    const { group, body } = createTabletScreen('TAB-01b — المصحف على التابلت: صفحتين متقابلتين (داكن)', GAP_X, Y1, { dark: true, gap: 10 });
    populateTabletMushafSpread(body, true);
    page.appendChild(group);
  }

  // TAB-02: iPad Split-View Smart Auto-Advance Adhkar + Daily Log
  {
    const { group, body } = createTabletScreen('TAB-02 — الأذكار الذكية وسجل اليوم (Split-View التابلت)', 0, Y2, { dark: false, gap: 16 });
    const split = hstack('Adhkar Split', 20, 0, 6); split.counterAxisAlignItems = 'MIN';

    // Right Sidebar (340px): Adhkar Categories + Today's Count Summary
    const side = card('Adhkar Sidebar', { padH: 18, padV: 18, gap: 12, radius: 22, shadow: true });
    side.resize(340, 660); side.primaryAxisSizingMode = 'FIXED'; side.counterAxisSizingMode = 'FIXED';
    side.counterAxisAlignItems = 'MAX';
    side.appendChild(txt('الأذكار وسجل اليوم', { size: 20, weight: 'bold' }));

    const sum = card('Sum', { bg: 'bg/surface-emerald', padH: 14, padV: 14, gap: 6, radius: 16 }); sum.counterAxisAlignItems = 'CENTER';
    sum.appendChild(txt('٤٦٥ ذكراً اليوم', { size: 26, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    sum.appendChild(progressBar(78, 270, 8));
    side.appendChild(sum); sum.layoutSizingHorizontal = 'FILL';

    for (const [t, s, act] of [
      ['أذكار الصباح', '١٢ ذكراً • أنجزت ✓', false],
      ['قائمة أذكاري المخصصة', 'سبحان الله (٣٣) ← الحمد لله (٣٣)', true],
      ['أذكار المساء', '١٢ ذكراً • ٥ دقائق', false],
      ['أذكار النوم وبعد الصلاة', 'تسبيح متسلسل ٣٣–٣٣–٣٤', false],
    ]) {
      const item = card(t, { bg: act ? 'bg/surface-gold' : 'bg/canvas', padH: 14, padV: 12, gap: 3, radius: 14, borderToken: act ? 'brand/accent-gold' : 'border/subtle' });
      item.counterAxisAlignItems = 'MAX';
      item.appendChild(txt(t, { size: 14, weight: 'bold', token: act ? 'brand/primary' : 'text/primary' }));
      item.appendChild(txt(s, { size: 11, token: 'text/secondary' }));
      side.appendChild(item); item.layoutSizingHorizontal = 'FILL';
    }
    const addBtn = btn('+ اكتب ذكراً مخصصاً', 'primary', { icon: 'plus' });
    side.appendChild(addBtn); addBtn.layoutSizingHorizontal = 'FILL';

    // Left Main Stage: Giant Auto-Advance Counter Circle (Full 660px height matching sidebar!)
    const stage = card('Counter Stage', { padH: 32, padV: 28, gap: 18, radius: 24, shadow: true });
    stage.resize(616, 660); stage.primaryAxisSizingMode = 'FIXED'; stage.counterAxisSizingMode = 'FIXED';
    stage.primaryAxisAlignItems = 'SPACE_BETWEEN'; stage.counterAxisAlignItems = 'CENTER';
    stage.appendChild(pill('الذكر ٢ من ٤ • الانتقال التلقائي مفعّل ✓', 'bg/surface-emerald', 'brand/primary'));

    const dHead = vstack('DH', 6, 0, 0); dHead.counterAxisAlignItems = 'CENTER';
    dHead.appendChild(txt('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', { size: 36, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    dHead.appendChild(txt('انقر في أي مكان على الدائرة للتسبيح — ينتقل تلقائياً عند إتمام ٣٣', { size: 13, token: 'text/secondary', align: 'CENTER' }));
    stage.appendChild(dHead);

    const outer = hstack('O', 0, 18, 18); outer.cornerRadius = 999; bindFill(outer, 'bg/surface-gold'); bindStroke(outer, 'brand/accent-gold', 2.5);
    const circle = vstack('C', 6, 0, 0); circle.resize(250, 250); circle.primaryAxisSizingMode = 'FIXED'; circle.counterAxisSizingMode = 'FIXED';
    circle.primaryAxisAlignItems = 'CENTER'; circle.counterAxisAlignItems = 'CENTER'; circle.cornerRadius = 999;
    bindFill(circle, 'bg/surface-emerald'); bindStroke(circle, 'brand/primary', 5);
    circle.appendChild(txt('٢٨', { size: 82, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    circle.appendChild(txt('من ٣٣', { size: 18, weight: 'semibold', color: '#8A6D3B', align: 'CENTER' }));
    outer.appendChild(circle); stage.appendChild(outer);

    const bottomZone = vstack('BZ', 10, 0, 0);
    const miniOpts = hstack('MO', 10, 0, 0); miniOpts.primaryAxisAlignItems = 'CENTER';
    appendRTL(miniOpts, [
      pill('اهتزاز لطيف ✓', 'bg/surface-subtle', 'text/secondary'),
      pill('تصفير العداد', 'bg/surface-subtle', 'text/secondary'),
      pill('تعديل العدد المستهدف', 'bg/surface-subtle', 'brand/primary'),
    ]);
    bottomZone.appendChild(miniOpts); miniOpts.layoutSizingHorizontal = 'FILL';

    const next = card('Next', { bg: 'bg/canvas', padH: 20, padV: 14, gap: 2, radius: 16 });
    next.appendChild(txt('التالي تلقائياً عند الوصول لـ ٣٣: الحَمْدُ لِلَّهِ (٣٣ مرة)', { size: 14, weight: 'bold', align: 'CENTER' }));
    bottomZone.appendChild(next); next.layoutSizingHorizontal = 'FILL';
    stage.appendChild(bottomZone); bottomZone.layoutSizingHorizontal = 'FILL';

    appendRTL(split, [side, stage]);
    stage.layoutSizingHorizontal = 'FILL';
    body.appendChild(split); split.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }

  // TAB-03: iPad Kids Split-View (Mushaf Repeat & Stars + Gift Store Side by Side!)
  {
    const { group, body } = createPhoneScreen ? createTabletScreen('TAB-03 — وضع الطفل ومتجر الهدايا على التابلت', GAP_X, Y2, { dark: false, gap: 16 }) : null;
    const split = hstack('Kids Split', 20, 0, 6); split.counterAxisAlignItems = 'MIN';

    // Right Main Panel: Big Kids Repeat Stage (Full 660px height matching Gift Store!)
    const kMain = card('Kids Repeat Panel', { padH: 28, padV: 26, gap: 16, radius: 24, borderToken: 'brand/accent-gold', shadow: true });
    kMain.resize(596, 660); kMain.primaryAxisSizingMode = 'FIXED'; kMain.counterAxisSizingMode = 'FIXED';
    kMain.strokeWeight = 2; kMain.primaryAxisAlignItems = 'SPACE_BETWEEN'; kMain.counterAxisAlignItems = 'CENTER';

    const kTop = hstack('KT', 10, 0, 0); kTop.primaryAxisAlignItems = 'SPACE_BETWEEN';
    appendRTL(kTop, [pill('أهلاً يا آدم! 🌟 • المصحف المعلّم (المنشاوي)', 'bg/surface-emerald', 'brand/primary'), pill('سورة الإخلاص • آية ١', 'bg/surface-gold', 'brand/accent-gold')]);
    kMain.appendChild(kTop); kTop.layoutSizingHorizontal = 'FILL';

    const kCenter = vstack('KC', 14, 0, 0); kCenter.counterAxisAlignItems = 'CENTER';
    kCenter.appendChild(txt('⭐  ⭐  ☆', { size: 40, weight: 'bold', color: '#E2A93B', align: 'CENTER' }));
    kCenter.appendChild(txt('قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾', { size: 42, weight: 'bold', token: 'brand/primary', align: 'CENTER' }));
    kCenter.appendChild(txt('ردّد الآية مرة واحدة لتحصل على النجمة الثالثة وتقترب من هديتك!', { size: 15, token: 'text/secondary', align: 'CENTER' }));
    kMain.appendChild(kCenter);

    // Mini Badges Earned Today Strip
    const badgeRow = hstack('KBadges', 10, 0, 0);
    for (const [bTitle, bSub] of [['وسام الفاتحة 🌟', 'مكتمل ✓'], ['نجم الأذكار ✨', '٧ أيام'], ['السورة القادمة', 'سورة الفلق']]) {
      const bCard = card(bTitle, { bg: 'bg/canvas', padH: 12, padV: 12, gap: 3, radius: 14 });
      bCard.counterAxisAlignItems = 'CENTER';
      bCard.appendChild(txt(bTitle, { size: 13, weight: 'bold', align: 'CENTER' }));
      bCard.appendChild(txt(bSub, { size: 11, token: 'brand/primary', align: 'CENTER' }));
      badgeRow.appendChild(bCard); bCard.layoutSizingHorizontal = 'FILL';
    }
    kMain.appendChild(badgeRow); badgeRow.layoutSizingHorizontal = 'FILL';

    const kBtns = vstack('KBs', 10, 0, 0);
    const kBtn = btn('ردّد الآية الآن بصوتك الجميل 🎙', 'primary', { size: 18, padV: 18, radius: 20 });
    const kListen = btn('اسمع الشيخ المنشاوي مرة أخرى (٠.٨٥×)', 'secondary', { icon: 'play', size: 15, padV: 14, radius: 16 });
    kBtns.appendChild(kBtn); kBtn.layoutSizingHorizontal = 'FILL';
    kBtns.appendChild(kListen); kListen.layoutSizingHorizontal = 'FILL';
    kMain.appendChild(kBtns); kBtns.layoutSizingHorizontal = 'FILL';

    // Left Panel (360px): Live Gift Store Motivation!
    const gSide = card('Kids Gift Side', { bg: 'bg/surface-gold', padH: 18, padV: 18, gap: 12, radius: 22 });
    gSide.resize(360, 660); gSide.primaryAxisSizingMode = 'FIXED'; gSide.counterAxisSizingMode = 'FIXED';
    gSide.counterAxisAlignItems = 'MAX';
    gSide.appendChild(txt('هداياي القادمة 🎁', { size: 20, weight: 'bold' }));
    gSide.appendChild(pill('رصيدك الحالي: ١٢٠ نقطة ⭐', 'bg/surface', 'brand/primary'));

    for (const [em, nm, pts, ok] of [
      ['🍭', 'مصاصة أو كاندي', '٢٠ نقطة • جاهز!', true],
      ['🍫', 'شوكولاتة لذيذة', '٣٠ نقطة • جاهز!', true],
      ['🍰', 'قطعة كيكة', '٥٠ نقطة • جاهز!', true],
      ['🦸‍♂️', 'لعبة بطل خارق / 🪆 عروسة', '١٥٠ نقطة • باقي ٣٠', false],
    ]) {
      const gc = card(nm, { bg: 'bg/surface', padH: 14, padV: 12, gap: 2, radius: 16 });
      const r = hstack('R', 10, 0, 0); r.primaryAxisAlignItems = 'SPACE_BETWEEN';
      appendRTL(r, [txt(`${em}  ${nm}`, { size: 13, weight: 'bold' }), pill(ok ? 'اطلبها' : '🔒', ok ? 'bg/surface-emerald' : 'bg/canvas', ok ? 'brand/primary' : 'text/tertiary')]);
      gc.appendChild(r); r.layoutSizingHorizontal = 'FILL';
      gc.appendChild(txt(pts, { size: 11, token: 'text/secondary' }));
      gSide.appendChild(gc); gc.layoutSizingHorizontal = 'FILL';
    }

    appendRTL(split, [kMain, gSide]);
    kMain.layoutSizingHorizontal = 'FILL';
    body.appendChild(split); split.layoutSizingHorizontal = 'FILL';
    page.appendChild(group);
  }
}

// ----------------------------------------------------------------------------
// 14. MAIN ORCHESTRATOR — ONE CLEAN MASTER PAGE FOR TUMA'NINAH v1
// ----------------------------------------------------------------------------
async function getMasterPage(name) {
  let p = figma.root.children.find((pg) => pg.name === name) || figma.root.children[0];
  p.name = name;
  await figma.setCurrentPageAsync(p);
  await p.loadAsync();
  for (const ch of [...p.children]) ch.remove();
  for (const pg of [...figma.root.children]) {
    if (pg.id !== p.id) pg.remove();
  }
  p.backgrounds = solidPaint('#F3EFE7');
  return p;
}

async function appendRow(masterPage, cursorY, builderFn) {
  const before = masterPage.children.length;
  await builderFn(masterPage);
  const added = masterPage.children.slice(before);
  if (added.length === 0) return cursorY;
  let minY = Infinity;
  let maxBottom = -Infinity;
  for (const n of added) {
    if (n.y < minY) minY = n.y;
    if (n.y + n.height > maxBottom) maxBottom = n.y + n.height;
  }
  const dy = cursorY - minY;
  for (const n of added) n.y += dy;
  return maxBottom + dy + 160;
}

figma.ui.onmessage = async (msg) => {
  if (msg.type !== 'BUILD_ALL') return;
  try {
    CTX.pendingEffects = [];
    postProgress(10, 'جاري تحميل الخطوط العربية والإنجليزية...');
    const fontUsed = await resolveAndLoadFonts();

    postProgress(20, 'جاري إنشاء متغيرات Light / Dark وألوان التجويد...');
    await createTokensAndStyles();

    const masterPage = await getMasterPage('طمأنينة (Tuma’ninah) v1 — Master UI Board');
    let cursorY = 0;

    postProgress(32, 'بناء الغلاف والهوية البصرية المعتمدة...');
    cursorY = await appendRow(masterPage, cursorY, buildCoverAndBrand);

    postProgress(44, 'بناء نظام التصميم والمكونات (4 تبويبات)...');
    cursorY = await appendRow(masterPage, cursorY, buildDesignSystemRow);

    postProgress(52, 'تصميم البداية، الأوضاع الذكية، والرئيسية (8 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildEntryAndHomeRow);

    postProgress(60, 'تصميم تجربة الأطفال التشجيعية بالنجوم والأوسمة (3 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildKidsEncouragementRow);

    postProgress(72, 'تصميم المصحف الحقيقي: التظليل، التجويد، التنقل والترديد (8 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildMushafPillarRow);

    postProgress(84, 'تصميم الأذكار الذكية: عدّاد تلقائي + كتابة ذكر + سجل اليوم (7 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildAdhkarPillarRow);

    postProgress(92, 'تصميم الإعدادات البسيطة والحالات الخاصة (3 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildSettingsAndStatesRow);

    postProgress(92, 'تصميم النسخة الإنجليزية الكاملة LTR — Light & Dark (8 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildEnglishEditionRow);

    postProgress(94, 'تصميم المرحلة الثانية (v2): هدايا الأطفال والعائلة والمجموعات (4 شاشات)...');
    cursorY = await appendRow(masterPage, cursorY, buildParentRewardsAndCirclesRow);

    postProgress(97, 'تصميم التابلت والآيباد Landscape (4 شاشات — صفحتين متقابلتين + Split-View)...');
    cursorY = await appendRow(masterPage, cursorY, buildTabletLandscapeRow);

    postProgress(99, 'تطبيق الظلال واللمسات النهائية...');
    for (const item of CTX.pendingEffects) {
      await item.node.setEffectStyleIdAsync(item.styleId);
    }

    await figma.setCurrentPageAsync(masterPage);
    figma.viewport.scrollAndZoomIntoView(masterPage.children.slice(0, 2));

    figma.ui.postMessage({
      type: 'DONE',
      text: `تم بناء «طمأنينة» بالكامل في صفحة واحدة! (41 شاشة موبايل + 4 شاشات تابلت iPad • AR/EN • Light & Dark • الخط: ${fontUsed})`,
    });
  } catch (err) {
    figma.ui.postMessage({
      type: 'ERROR',
      text: err && err.message ? err.message : String(err),
    });
  }
};
