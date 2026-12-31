// Races: four courses, on your own against the clock or against friends who are online.
import * as W from './world.js';
import { save, gain } from './skills.js';
import { G, wear, teleport, first, put, board, roll } from './play.js';
import { markSteps, T } from './tests.js';
import { NET, online } from './net.js';
import { J, myCar } from './jobs.js';
import { SP } from './sport.js';
const { runs, ring, groundAt } = W, gates = (L, r, loop) => L.map(([x, z], i) => { const a = L[i - 1] ?? (loop ? L.at(-1) : [x, z]), b = L[i + 1] ?? (loop ? L[0] : [x, z]); return { t: 'gate', x, z, r, yaw: Math.atan2(b[0] - a[0], b[1] - a[1]) }; }), arc = (P, a, b, step) => { const o = []; for (let s = a; s <= b; s += step) { const p = P.at(s); o.push([p.x, p.z]); } return o; };
const S0 = ring.nearest(1035, 0).s, back = s => { const p = ring.at(s); return [p.x - p.tz * 2.6, p.z + p.tx * 2.6]; }, blue = runs.find(r => r.name === 'blue');
export const COURSES = {
  dash: { name: 'Park dash', how: 'foot', icon: 'climb', text: 'On foot, once round Comet Park.', L: gates([[850, 113], [870, 113], [888, 102], [889, 122], [880, 138], [900, 146], [922, 147], [945, 146], [958, 128], [944, 112], [925, 113], [897, 127], [872, 116], [850, 113]], 3.4), start: [842, 113, Math.PI / 2] },
  town: { name: 'Town loop', how: 'bike', icon: 'bike', text: 'By bicycle, through the streets.', L: gates([[0, 40], [0, 4], [40, 0], [80, -4], [80, -40], [76, -80], [40, -80], [0, -84], [0, -120], [-4, -160], [-40, -160], [-80, -156], [-80, -120], [-80, -80], [-80, -40], [-80, 0], [-80, 40], [-76, 80], [-40, 80], [0, 78]], 5), start: [0, 72, Math.PI] },
  ring: { name: 'Ring road', how: 'car', icon: 'car', need: 'car', text: 'Two kilometres of open road, by car.', L: gates(arc(ring, S0 + 150, S0 + 2100, 195), 7), start: (() => { const p = ring.at(S0), [x, z] = back(S0); return [x, z, Math.atan2(p.tx, p.tz)]; })() },
  ski: { name: 'Blue Line', how: 'ski', icon: 'ski', text: 'Top to bottom on skis. Any line you like between the gates.', L: gates(arc(blue, 45, blue.len - 14, 52), 11), start: (() => { const p = blue.at(6); return [p.x, p.z, Math.atan2(p.tx, p.tz)]; })() }
};
export const RX = { on: null, st: '', t: 0, i: 0, n: 0, host: '', id: 0, solo: true, done: null, slot: 0 }; let busy = false; const id = k => 'race_' + k;
const field = () => [...NET.friends.values()].filter(f => f.r && f.r.id === RX.id && f.r.k === RX.k);
const tell = () => { NET.race = RX.on && !RX.solo ? { k: RX.on, s: RX.st, n: Math.round(RX.n * 10) / 10, h: RX.host, p: RX.i + RX.frac, t: RX.done ?? 0, id: RX.id } : null; }; // everyone sees this
export function begin(k, { solo = true, join = null } = {}) {
  const C = COURSES[k]; if (C.how !== 'foot' && G.locked?.(C.how)) return G.onNeed(C.how); if (C.need && !save.lic[C.need]) { G.askLicence?.(C.need); return; } busy = true; if (G.veh) { G.veh.v = 0; G.veh = null; } wear(null); const slot = join ? 1 + field0(join.id).length : 0, [x, z, yaw] = C.start, side = (slot % 2 ? -1 : 1) * Math.ceil(slot / 2) * (C.how === 'car' ? 3.4 : 1.7), X = x + Math.cos(yaw) * side, Z = z - Math.sin(yaw) * side;
  Object.assign(RX, { on: k, k, C, st: 'grid', t: 0, i: 0, frac: 0, n: solo ? 4 : join ? join.n : 12, host: join ? join.peer : NET.me, id: join ? join.id : Math.floor(Math.random() * 1e9), solo, done: null, beep: 99, at: [X, Z, yaw], late: 0, place: 1, hv: null, tick: performance.now(), of: 1 });
  if (C.how === 'car') { const v = myCar() ?? first('car'); v.lostT = 0; put(v, X, Z, yaw); G.p.set(X, v.y, Z); board(v); RX.hv = v; } else { teleport(X, Z, yaw); if (C.how !== 'foot') wear(C.how); } busy = false; hold(); tell(); G.say(solo ? `${C.name}. Through every gate, as fast as you can.` : join ? `You’re in. ${C.name} starts soon.` : `Waiting for friends to join. ${C.name} starts in 12 seconds.`);
}
const field0 = i => [...NET.friends.values()].filter(f => f.r?.id === i && f.r.s !== 'lobby');
function hold() { const [x, z, yaw] = RX.at, v = RX.hv; G.vel.set(0, 0, 0); roll.v = 0; if (v) { v.x = x; v.z = z; v.yaw = yaw; v.v = 0; v.mv = yaw; } else { G.p.x = x; G.p.z = z; G.p.y = groundAt(x, z, G.p.y + 1); G.yaw = yaw; } }
export function stop(why) { if (!RX.on) return; RX.on = null; markSteps(null); G.target = null; tell(); if (why) G.say(why); }
export const invite = () => { if (!online() || RX.on || T.on || J.on || SP.on) return null; for (const f of NET.friends.values()) if (f.r && f.r.s === 'grid' && f.r.h === f.peer && f.r.n > 1.2 && Object.hasOwn(COURSES, f.r.k)) return { peer: f.peer, n: f.r.n, id: f.r.id, k: f.r.k, who: f.n }; return null; };
G.onJoin = () => { const v = invite(); if (v) begin(v.k, { solo: false, join: v }); };
let asked = 0; export function raceTick(dt) {
  const v = invite(); if (v && v.id !== asked) { asked = v.id; G.say(`${v.who} is starting a race: ${COURSES[v.k].name}. Tap Join race.`); G.sfx('whistle'); }
  if (!RX.on) return; const C = RX.C; if (RX.st === 'grid') { hold(); if (!RX.solo && RX.host !== NET.me) { const h = NET.friends.get(RX.host); if (h?.r?.id === RX.id && h.r.s === 'grid') { if (Math.abs(h.r.n - RX.n) > .35) RX.n = h.r.n; } else if (h?.r?.id === RX.id && h.r.s === 'go') RX.n = Math.min(RX.n, 0); } const now = performance.now(); RX.n -= RX.solo ? dt : Math.min(2, (now - (RX.tick ?? now)) / 1000); RX.tick = now; const c = Math.ceil(RX.n); if (c < RX.beep) { RX.beep = c; if (c <= 3 && c > 0) G.sfx('tick2'); } if (RX.n <= 0) { RX.st = 'go'; RX.t0 = performance.now(); G.sfx('whistle'); G.big('Go!', C.name); } tell(); markSteps(C.L[0], C.L[1]); return; }
  if (RX.st === 'go') { RX.t = RX.solo ? RX.t + dt : (performance.now() - RX.t0) / 1000; if (RX.hv && G.veh !== RX.hv || C.how !== 'car' && G.veh) return stop('You left the race.'); const g = C.L[RX.i], prev = C.L[RX.i - 1] ?? { x: RX.at[0], z: RX.at[1] }, d = Math.hypot(G.p.x - g.x, G.p.z - g.z), L = Math.hypot(g.x - prev.x, g.z - prev.z) || 1; RX.frac = Math.max(0, Math.min(.99, 1 - d / L)); if (d < g.r) { RX.i++; RX.frac = 0; G.sfx('tick2'); if (RX.i >= C.L.length) return finish(); } markSteps(C.L[RX.i], C.L[RX.i + 1]); RX.place = 1 + field().filter(f => f.r.t > 0 || f.r.p > RX.i + RX.frac).length; RX.of = 1 + field().length; tell(); return; }
  if (RX.st === 'done') { RX.late = (performance.now() - RX.tDone) / 1000; tell(); if (RX.solo || RX.late > 45 || field().every(f => f.r.t > 0) && RX.late > 6) { if (RX.late > 1.5) stop(); } }
}
export const standings = () => [...field().map(f => ({ n: f.n, t: f.r.t, p: f.r.p })), { n: 'You', t: RX.done ?? 0, p: RX.i, me: true }].sort((a, b) => (a.t || 1e9) - (b.t || 1e9) || b.p - a.p);
function finish() {
  const k = RX.on, t = Math.round(RX.t * 10) / 10, b = id(k), was = save.best[b], best = !was || t < was; if (best) save.best[b] = t; G.dirty = true; RX.done = t; RX.st = 'done'; RX.tDone = performance.now(); markSteps(null); G.target = null; tell(); const place = RX.solo ? 0 : 1 + field().filter(f => f.r.t > 0 && f.r.t < t).length, sk = { foot: 'climb', bike: 'bike', car: 'car', ski: 'ski' }[RX.C.how]; if (sk !== 'climb') gain(sk, 12 + (best ? 6 : 0) + (place === 1 ? 8 : 0)); if (!RX.solo) { save.stat.races = (save.stat.races ?? 0) + 1; if (place === 1) save.stat.raceWins = (save.stat.raceWins ?? 0) + 1; G.pay([30, 18, 10][place - 1] ?? 5); } else if (best) G.pay(8); G.sfx('win'); G.scored?.(b, t); G.onRaced?.({ k, t, best, was, place });
}
G.onTeleport = (was => () => { was(); if (RX.on && !busy) stop('Race over.'); })(G.onTeleport);
