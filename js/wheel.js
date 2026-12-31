// The ride wheel: hold F (or the Ride button) to choose, let go to take it.
import { view, clamp } from './core.js';
const $ = q => document.querySelector(q), box = $('#wheel'), svg = box.querySelector('svg'), tray = box.querySelector('.tray'), mid = box.querySelector('.mid'), R0 = 66, R1 = 168, NS = 'http://www.w3.org/2000/svg';
export const wheel = { open: false, sel: -1, items: [], held: null, onPick: null, onShut: null, x: 0, y: 0 };
const pt = (r, a) => `${(Math.sin(a) * r).toFixed(1)} ${(-Math.cos(a) * r).toFixed(1)}`;
export function openWheel(items, cur, held, at) { // held: 'key', a pointer id, or null when it was opened to stay
  Object.assign(wheel, { open: true, items, sel: -1, cur, held, x: at?.x ?? 0, y: at?.y ?? 0 }); svg.textContent = tray.textContent = ''; const n = items.length, s = Math.PI * 2 / n;
  items.forEach((it, i) => { const a0 = (i - .5) * s + .014, a1 = (i + .5) * s - .014, p = document.createElementNS(NS, 'path'); p.setAttribute('d', `M${pt(R0, a0)}L${pt(R1, a0)}A${R1} ${R1} 0 ${s > Math.PI ? 1 : 0} 1 ${pt(R1, a1)}L${pt(R0, a1)}A${R0} ${R0} 0 ${s > Math.PI ? 1 : 0} 0 ${pt(R0, a0)}Z`); p.classList.toggle('cur', it.id === cur); svg.append(p); const e = document.createElement('div'), r = (R0 + R1) / 2 + 6; e.innerHTML = it.icon; e.style.left = 50 + Math.sin(i * s) * r / 3.6 + '%'; e.style.top = 50 - Math.cos(i * s) * r / 3.6 + '%'; tray.append(e); });
  box.hidden = false; show();
}
function show() { [...svg.children].forEach((p, i) => p.classList.toggle('on', i === wheel.sel)); [...tray.children].forEach((e, i) => e.classList.toggle('on', i === wheel.sel)); const it = wheel.items[wheel.sel]; mid.firstElementChild.textContent = it ? it.name : 'Choose a ride'; mid.lastElementChild.textContent = it ? it.id === wheel.cur ? 'Put away' : it.sub : wheel.held === null ? wheel.pad ? 'Point, then press A' : 'Tap one' : wheel.held === 'key' || wheel.held === 'pad' ? 'Point, then let go' : 'Slide, then let go'; }
export const pickAt = i => { if (i === wheel.sel) return; wheel.sel = i; show(); };
const angle = (dx, dy) => { const n = wheel.items.length, a = Math.atan2(dx, -dy); return Math.round((a < 0 ? a + Math.PI * 2 : a) / (Math.PI * 2 / n)) % n; };
export function shut(take) { if (!wheel.open) return; const it = take ? wheel.items[wheel.sel] : null; wheel.open = false; wheel.held = null; box.hidden = true; wheel.onShut?.(); if (it) wheel.onPick?.(it.id); }
export function letGo() { if (wheel.sel >= 0) shut(true); else { wheel.held = null; show(); } } // nothing chosen yet: stay open so you can tap one
export function step(d) { pickAt((wheel.sel < 0 ? (d > 0 ? 0 : wheel.items.length - 1) : wheel.sel + d + wheel.items.length) % wheel.items.length); }
const middle = () => ({ x: view.w / 2, y: view.h / 2, k: Math.min(view.h * .94, view.w * .94, 400) / 360 });
function hover(e) { const p = view.at(e), c = middle(), dx = p.x - c.x, dy = p.y - c.y, r = Math.hypot(dx, dy) / c.k; return r < R0 * .72 ? -1 : r > R1 * 1.22 && e.pointerType !== 'mouse' ? -2 : angle(dx, dy); }
addEventListener('pointermove', e => { if (!wheel.open) return; if (e.pointerId === wheel.held) { const p = view.at(e), dx = p.x - wheel.x, dy = p.y - wheel.y; pickAt(Math.hypot(dx, dy) < 24 ? -1 : angle(dx, dy)); } else if (e.pointerType === 'mouse' || wheel.held === null) pickAt(Math.max(-1, hover(e))); }, true);
box.addEventListener('pointerdown', e => { e.preventDefault(); if (typeof wheel.held === 'number') return; pickAt(Math.max(-1, hover(e))); box.dataset.p = e.pointerId; });
box.addEventListener('pointerup', e => { if (box.dataset.p !== String(e.pointerId)) return; delete box.dataset.p; if (wheel.open && wheel.held !== e.pointerId) shut(wheel.sel >= 0); });
addEventListener('wheel', e => { if (wheel.open) step(Math.sign(e.deltaY) || 1); }, { passive: true }); void clamp;
