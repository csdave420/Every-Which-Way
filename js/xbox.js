// Xbox-style controllers: sticks, triggers, buttons, the menus and rumble.
import { view, clamp } from './core.js';
import { G, save, roll, footed } from './play.js';
import { wheel, pickAt, shut as shutWheel, step as stepWheel } from './wheel.js';
import * as UI from './ui.js';
const $ = q => document.querySelector(q), NAMES = ['A', 'B', 'X', 'Y', 'LB', 'RB', 'LT', 'RT', 'view', 'menu', 'LS', 'RS', 'up', 'down', 'left', 'right'];
export const XB = { on: false, name: '', blocked: false, x: 0, y: 0, index: -1 };

/* ---------- which button does what ---------- */
// for each mode, the on-screen buttons each control presses: the first one that's showing wins, and the order here decides which letter is drawn on it
const MAP = {
  foot: { RT: ['sprint'], RB: ['join'], A: ['jump'], X: ['heal'], Y: ['use', 'ride'], menu: ['gear'] },
  roll: { RT: ['push'], A: ['jump', 'tb'], X: ['front', 'tc'], B: ['back', 'ta'], LB: ['mode'], RB: ['ts', 'join'], Y: ['use'] },
  drive: { RT: ['gas'], LT: ['brake'], X: ['boost'], A: ['hand'], RB: ['join', 'hand'], LS: ['horn'], Y: ['use'] },
  boat: { RT: ['gas'], LT: ['brake'], A: ['hoist', 'boost'], X: ['rod'], B: ['scuba'], LS: ['horn'], Y: ['use'] },
  train: { RT: ['power'], LT: ['brakeN'], A: ['doors'], LS: ['horn'], Y: ['use'] },
  fly: { RT: ['thrUp'], LT: ['thrDn', 'spoil'], A: ['launch', 'barrel'], Y: ['use'] },
  balloon: { RT: ['burn'], LT: ['vent'], A: ['burn'], Y: ['use'] },
  fall: { A: ['open'], X: ['flip'] }, chute: { A: ['flare'], RT: ['flare'] }, lift: { A: ['skip'] },
  climb: { A: ['jump'], B: ['use'], Y: ['use'] },
  hang: { A: ['jump', 'loop'], Y: ['use'] },
  kite: { RT: ['out'], LT: ['reel'], A: ['jump'], X: ['loop'], B: ['dive'], RB: ['eight'], Y: ['use'] },
  bunch: { RT: ['blow'], LT: ['popone'], A: ['jump', 'dash'], Y: ['use'] },
  swim: { RT: ['up'], LT: ['down'], A: ['sprint'], X: ['out'], B: ['down'], Y: ['use', 'quit'] },
  dive: { RT: ['up'], LT: ['down'], A: ['kick', 'jump'], Y: ['use'] },
  sub: { RT: ['up'], LT: ['down'], A: ['ping'], Y: ['use'] },
  fish: { A: ['cast'], RT: ['cast'], Y: ['use'] },
  golf: { A: ['swing'], LB: ['clubDn'], RB: ['clubUp'], X: ['again'], menu: ['use'] }, putt: { A: ['swing'], X: ['again'], menu: ['use'] },
  disc: { A: ['throw'], RT: ['throw'], X: ['flip'], Y: ['use'] },
  hunt: { RT: ['draw'], A: ['draw'], B: ['letdown', 'sneak'], X: ['call'], Y: ['use'], LS: ['sneak'] },
  archery: { RT: ['draw'], A: ['draw'], B: ['letdown'], Y: ['use'] },
  sport: { A: ['pass', 'call', 'hike', 't1', 'dive', 'kick', 'now', 'tuck', 'm2', 'hop', 'slow', 'p_fast', 'go', 'swing', 'jump', 'shoot', 'tackle', 'draw', 'out'], B: ['letdown', 'out', 'm3', 'b2', 'hug', 'cross', 'steal', 't2', 'p2', 'juke', 'p_curve', 'shoot', 'tackle'], X: ['t3', 'p0', 'spread', 'm1', 'b0', 'wave', 'skip', 'p_change', 'shoot', 'tackle'], Y: ['p1', 'p_slider', 'b1', 'spin'], RT: ['sprint', 'draw', 'slow'], RB: ['step', 'more', 'm4', 'b3'], LB: ['sprint', 'less', 'eyes', 'm0', 'gates'], menu: ['use'] },
};
const find = n => { for (const k of MAP[G.mode]?.[n] ?? []) { const b = UI.live.find(b => b.k === k); if (b) return b; } return null; };
const ART = { menu: '<svg viewBox="0 0 12 12" aria-label="Menu button"><path d="M1.500 3h9M1.500 6h9M1.500 9h9" stroke="currentColor" stroke-width="1.700"/></svg>', view: '<svg viewBox="0 0 12 12" aria-label="View button"><path d="M1.500 1.500h6v6h-6zM4.500 7.500v3h6v-6h-3" fill="none" stroke="currentColor" stroke-width="1.500"/></svg>', up: '▲', down: '▼' };
export const chip = n => `<kbd class="cx x${n}">${ART[n] ?? n}</kbd>`;
export const glyph = k => { const M = MAP[G.mode]; for (const n in M) if (find(n)?.k === k) return n; return ''; };

/* ---------- reading it ---------- */
const DEAD = .16, dead = (x, y) => { const m = Math.hypot(x, y); if (m < DEAD) return [0, 0]; const k = (Math.min(m, 1) - DEAD) / (1 - DEAD) / m; return [x * k, y * k]; };
let base = null, was = {}, now = {}, v = {}, ax = [0, 0, 0, 0], hit = {}, held = {}, told = false, rep = 0, runs = 0, buzz = 0, shook = 0;
function choose() {
  let L; try { L = [...(navigator.getGamepads?.() ?? [])].filter(p => p && p.connected !== false && p.buttons.length > 3); XB.blocked = !navigator.getGamepads; } catch { XB.blocked = true; return null; }
  const mine = L.find(p => p.index === XB.index), busy = p => p.buttons.some(b => b.pressed); return mine && (busy(mine) || !L.some(p => p !== mine && busy(p))) ? mine : L.find(busy) ?? mine ?? L[0] ?? null;
}
function read(p) {
  if (p.index !== XB.index) { XB.index = p.index; base = [...p.axes]; XB.name = p.id.replace(/\s*\(.*$/, '').trim(); was = null; }
  const B = p.buttons, val = i => B[i] ? B[i].value || (B[i].pressed ? 1 : 0) : 0, moved = i => Math.abs(p.axes[i] - base[i]) > .1 || p.axes[i] < -.5, odd = p.mapping !== 'standard' && p.axes.length >= 6; v = {};
  if (!odd) { NAMES.forEach((n, i) => { v[n] = val(i); }); ax = [0, 1, 2, 3].map(i => p.axes[i] ?? 0); }
  else { ['A', 'B', 'X', 'Y', 'LB', 'RB', 'view', 'menu', '', 'LS', 'RS'].forEach((n, i) => { if (n) v[n] = val(i); }); ax = [0, 1, 3, 4].map(i => p.axes[i]); v.LT = moved(2) ? (p.axes[2] + 1) / 2 : 0; v.RT = moved(5) ? (p.axes[5] + 1) / 2 : 0; const a = p.axes[6] ?? 0, b = p.axes[7] ?? 0; v.left = +(a < -.5); v.right = +(a > .5); v.up = +(b < -.5); v.down = +(b > .5); } // some browsers on Linux don't tidy the layout
  now = {}; hit = {}; for (const n of NAMES) { now[n] = (v[n] ?? 0) > (was?.[n] ? .3 : .45); hit[n] = !!was && now[n] && !was[n]; } // the press that wakes it up only wakes it up
}
export function off(e) { if (!XB.on) return; XB.on = false; if (e?.pointerType === 'touch') document.body.classList.add('touch'); XB.x = XB.y = 0; letAll(); mark(null); document.body.classList.remove('xbox'); }
function wake() { XB.on = true; document.body.classList.add('xbox'); document.body.classList.remove('touch'); if (!told && G.mode !== 'title') { told = true; G.say('Controller ready. Tap Y to ride, or hold it to choose a vehicle. The menu button opens your bag.'); } }
function letGoOf(n) { const k = held[n]; delete held[n]; if (n === 'Y') UI.holdEnd('pad'); UI.press(k, false); UI.live.find(b => b.k === k)?.el?.classList.remove('on'); }
const letAll = () => { for (const n in held) letGoOf(n); };
export function poll(dt) { // every frame, before the game moves on
  const p = choose(); if (!p) { if (XB.index >= 0) { XB.index = -1; XB.name = ''; if (XB.on) { off(); if (matchMedia('(pointer:coarse)').matches) document.body.classList.add('touch'); G.say('Controller disconnected.'); } } return; }
  read(p); const push = [0, 1, 2, 3].some(i => Math.abs(ax[i]) > .5 && (p.mapping === 'standard' || Math.abs(ax[i] - (base[i > 1 && p.axes.length >= 6 ? i + 1 : i] ?? 0)) > .4)); if (!XB.on && (push || NAMES.some(n => now[n] && !was?.[n]))) wake();
  for (const n in held) if (!now[n]) letGoOf(n); XB.x = XB.y = 0; was = now; if (!XB.on) return;
  if (wheel.open) onWheel(); else if (UI.isOpen() || G.mode === 'title') onMenu(dt); else { mark(null); name = sigOf = ''; onGame(dt); } feel(p);
}

/* ---------- playing ---------- */
function onGame(dt) {
  const m = G.mode, [lx, ly] = dead(ax[0], ax[1]), [rx, ry] = dead(ax[2], ax[3]), rt = v.RT > .06 ? v.RT : 0, lt = v.LT > .06 ? v.LT : 0, motor = m === 'drive' || m === 'boat' && G.veh.type === 'boat'; let y = -ly;
  if (motor) { y = (Math.abs(y) > .8 && Math.abs(lx) < .45 ? y : 0) + rt - lt; for (const [k, a] of [['gas', rt], ['brake', lt]]) UI.live.find(b => b.k === k)?.el?.classList.toggle('on', a > .1); } // steering hard mustn't touch the gas
  if (m === 'roll' && !roll.air && !roll.grind && !roll.bal) y += (footed() ? 0 : rt) - lt;
  XB.x = clamp(lx + (m === 'golf' || m === 'putt' ? (now.right - now.left) * .4 : 0), -1, 1); XB.y = clamp(y, -1, 1);
  if (rx || ry) { const s = (save.opt.look ?? 1) * dt; G.cam.yaw -= rx * (.5 + .5 * Math.abs(rx)) * 3 * s; G.cam.pitch = clamp(G.cam.pitch + ry * (.5 + .5 * Math.abs(ry)) * 2 * s * (save.opt.flip ? -1 : 1), -.35, 1.35); G.cam.free = 2.6; }
  if (hit.RS) { G.cam.yaw = G.veh ? G.veh.yaw : G.yaw; G.cam.pitch = .2; G.cam.free = 0; } if (now.up || now.down) G.cam.zoom = clamp(G.cam.zoom * Math.exp((now.down - now.up) * 1.3 * dt), .5, 2.4);
  if (hit.menu) return UI.pauseMenu(); if (hit.view) return UI.mapPanel();
  for (const n of ['A', 'B', 'X', 'Y', 'LB', 'RB', 'LT', 'RT', 'LS']) if (hit[n]) { const b = find(n); if (!b || b.k === 'gas' || b.k === 'brake' || UI.isOpen()) continue; held[n] = b.k; b.el?.classList.add('on'); UI.press(b.k, true, 'pad'); }
}
function onWheel() {
  wheel.pad = true; const [x, y] = Math.hypot(ax[0], ax[1]) > Math.hypot(ax[2], ax[3]) ? [ax[0], ax[1]] : [ax[2], ax[3]]; if (Math.hypot(x, y) > .55) { const n = wheel.items.length, a = Math.atan2(x, -y); pickAt(Math.round((a < 0 ? a + Math.PI * 2 : a) / (Math.PI * 2 / n)) % n); }
  if (hit.right || hit.down) stepWheel(1); if (hit.left || hit.up) stepWheel(-1); if (hit.B) shutWheel(false); else if (hit.A || hit.Y) shutWheel(wheel.sel >= 0);
}

/* ---------- menus ---------- */
let cur = null, sigOf = '', name = '', at = 0;
const list = c => [...c.querySelectorAll('button:not(:disabled),input:not(:disabled)')].filter(e => !e.matches('.x') && e.getClientRects().length), sign = e => (e.id || Object.entries(e.dataset).join()) + '|' + (e.getAttribute('aria-label') ?? e.textContent);
const rect = e => { const r = e.getBoundingClientRect(), a = view.at({ clientX: r.left, clientY: r.top }), b = view.at({ clientX: r.right, clientY: r.bottom }); return { x0: Math.min(a.x, b.x), x1: Math.max(a.x, b.x), y0: Math.min(a.y, b.y), y1: Math.max(a.y, b.y) }; }, mid = r => [(r.x0 + r.x1) / 2, (r.y0 + r.y1) / 2]; // a checkbox or slider counts as its whole row
const area = e => rect(e.closest('.chk,.sl') ?? e);
function mark(e) { if (e === cur && (!e || e.classList.contains('pf'))) return; cur?.classList.remove('pf'); cur = e; if (!e) return; e.classList.add('pf'); e.focus({ preventScroll: true }); sigOf = sign(e); }
function show(e) { // bring it into view without the browser's own scrolling, which gets lost when the frame is turned
  const c = $('#panel>div'); if (!c.contains(e)) return; const row = e.closest('.skills'), r = rect(e), b = rect(c); if (row) { const w = rect(row); if (r.x0 < w.x0 + 8) row.scrollLeft -= w.x0 + 60 - r.x0; if (r.x1 > w.x1 - 8) row.scrollLeft += r.x1 - w.x1 + 60; }
  if (e.closest('header,.pick')) return; const top = b.y0 + (c.querySelector('header')?.offsetHeight ?? 0) + 12, low = b.y1 - (c.querySelector('.pick')?.offsetHeight ?? 0) - 14; if (r.y0 < top) c.scrollTop -= top - r.y0; else if (r.y1 > low) c.scrollTop += r.y1 - low;
}
function adopt(c) { // keep hold of the same thing when a menu redraws itself, or find somewhere sensible to start
  const L = list(c), title = c.getAttribute('aria-label') ?? '', a = document.activeElement; if (a !== cur && L.includes(a)) { mark(a); show(a); } if (!L.includes(cur)) {
    const same = title === name && L.find(e => sign(e) === sigOf), me = c.querySelector('.me'), near = () => { const [x, y] = mid(rect(me)); return L.slice().sort((p, q) => { const [a, b] = mid(rect(p)), [d, e] = mid(rect(q)); return Math.hypot(a - x, b - y) - Math.hypot(d - x, e - y); })[0]; };
    const e = same || (title === name && /Shop/.test(title) ? L[Math.min(at, L.length - 1)] : null) || c.querySelector('.sel') || (me && near()) || L[0] || null; mark(e); if (e && (same || e.matches('.sel'))) show(e);
  } name = title; at = L.indexOf(cur); return L;
}
export function move(c, dx, dy) {
  const L = adopt(c); if (!cur) { $('#panel>div').scrollTop += dy * 90; return; } if (cur.type === 'range' && dx) { const s = +cur.step || 1, f = runs > 7 ? 2 : 1; cur.value = +cur.value + dx * s * f; cur.dispatchEvent(new Event('input', { bubbles: true })); return; }
  const r = area(cur), [cx, cy] = mid(r); let best = null, bs = 1e9; for (const e of L) { if (e === cur) continue; const q = area(e), [x, y] = mid(q), go = (x - cx) * dx + (y - cy) * dy, half = dx ? (r.x1 - r.x0) / 2 : (r.y1 - r.y0) / 2; if (go < Math.min(6, half)) continue; const gap = dx ? (dx > 0 ? q.x0 - r.x1 : r.x0 - q.x1) : dy > 0 ? q.y0 - r.y1 : r.y0 - q.y1, side = dx ? Math.max(0, q.y0 - r.y1, r.y0 - q.y1) : Math.max(0, q.x0 - r.x1, r.x0 - q.x1), off = dx ? Math.abs(y - cy) : Math.abs(x - cx); if (gap < -half) continue; if (dx && side > 30) continue; const s = Math.max(0, gap) + side * 2.5 + off * .3; if (s < bs) { bs = s; best = e; } }
  if (best) { mark(best); show(best); G.sfx('tick'); } else if (dy) $('#panel>div').scrollTop += dy * 90;
}
function onMenu(dt) {
  const title = G.mode === 'title' && !UI.isOpen(), c = title ? $('#post') : $('#panel>div'); if (!c) return; adopt(c); const [rx, ry] = dead(ax[2], ax[3]); if (ry) c.scrollTop += ry * 800 * dt; const row = c.querySelector('.skills'); if (rx && row) row.scrollLeft += rx * 800 * dt;
  let dx = now.right - now.left, dy = now.down - now.up; if (!dx && !dy && Math.hypot(ax[0], ax[1]) > .55) Math.abs(ax[0]) > Math.abs(ax[1]) ? dx = Math.sign(ax[0]) : dy = Math.sign(ax[1]); if (dx) dy = 0;
  if (!dx && !dy) { rep = 0; runs = 0; } else if ((rep -= dt) <= 0) { rep = runs++ ? .11 : .36; move(c, dx, dy); } else if (!runs) runs = 1;
  if (hit.A) { UI.unmute(); const learn = c.querySelector('[data-learn]'); if (!cur) { if (!title) UI.back(); } else if (cur.dataset.n && cur.classList.contains('sel') && learn) learn.click(); else if (cur.type !== 'range') cur.click(); return; }
  if (title) return; if (hit.X) c.querySelector('[data-learn]')?.click(); if (hit.B || hit.menu || hit.view) return UI.back();
  if (hit.LB || hit.RB) { const i = UI.menus.findIndex(m => m[0].test(name)); if (i >= 0) UI.menus[(i + (hit.RB ? 1 : -1) + UI.menus.length) % UI.menus.length][1](); }
  if (hit.LT || hit.RT) { const L = [...c.querySelectorAll('.skills button,.purse .chips button')], i = L.findIndex(e => e.classList.contains('on')); if (L.length) { L[(i + (hit.RT ? 1 : -1) + L.length) % L.length].click(); mark(null); } }
}

/* ---------- rumble ---------- */
const FEEL = { crash: [1, .8, 380], bump: [.7, .4, 150], land: [.35, .2, 90], splash: [.3, .4, 140], bite: [.5, 1, 280], snap: [.9, .5, 260], dunk: [.8, .5, 220], bat: [.7, .3, 90], loose: [.45, .3, 80], thunk: [.3, .2, 70], clicker: [0, .35, 40], kick: [.35, .2, 60], tackle: [.7, .4, 150], chime: [.1, .5, 180], win: [.2, .6, 320], bad: [.4, 0, 140] }; let next = null;
export function sound(n) { if (XB.on && FEEL[n] && (!next || FEEL[n][0] + FEEL[n][1] > next[0] + next[1])) next = FEEL[n]; }
function feel(p) { // the bigger the knock, the stronger the buzz
  const s = G.shake ?? 0, t = performance.now(); if (s > shook + .04) { const k = clamp(s * 1.6, .15, 1); if (!next || next[0] < k) next = [k, k * .7, 90 + k * 300]; } shook = s; if (!next) return; const [a, b, ms] = next; next = null; if (save.opt.rumble === false || t < buzz && a < .6) return; buzz = t + ms * .7;
  try { p.vibrationActuator?.playEffect?.('dual-rumble', { startDelay: 0, duration: ms, strongMagnitude: a, weakMagnitude: b })?.catch?.(() => { }); } catch { }
}
