// Golf: nine holes, a driving range, hitting balls anywhere on the island, and a nine-lane mini putt.
import { THREE, Builder, PAL, mat, matS, cover, sign, clamp, lerp, sstep, damp, wrap } from './core.js';
import * as W from './world.js';
import { gain, has, k as K, mode as level } from './skills.js';
import { windAt } from './wind.js';
import './water.js'; // its teleport and gear hooks go on first
import { BAG, stow, strand, extra } from './sky.js';
import { G, scene, rider, fig, wear, puff, spots, MODES, LIGHT, save } from './play.js';
const { heightAt, groundAt, kindAt, collide, addBox, holes, pondAt, SEA, MINI, CLUB, RANGE } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp, w = {};
const put = (o, x = 0, y = 0, z = 0, yaw = 0) => { o.position.set(x, y, z); o.rotation.y = yaw; o.updateMatrixWorld(); o.matrixAutoUpdate = false; scene.add(o); return o; };

/* ---------- clubs and lies ---------- */
export const CLUBS = [['Driver', 175, 20], ['3 wood', 152, 24], ['5 iron', 128, 30], ['7 iron', 108, 37], ['9 iron', 86, 44], ['Wedge', 60, 52], ['Sand wedge', 34, 57], ['Putter', 24, 0], ['Putter', 8, 0]].map(([name, d, a]) => ({ name, d, a: a / 57.3 }));
//           friction, bounce, speed kept in a bounce, distance you get from it
const LIE = { tee: ['Tee', 3.2, .34, .62, 1], green: ['Green', .72, .3, .6, 1], fairway: ['Fairway', 3.2, .34, .62, 1], fringe: ['Fringe', 1.5, .3, .62, 1], rough: ['Rough', 5.5, .2, .5, .8], bunker: ['Bunker', 13, 0, .1, .62], road: ['Road', 1.1, .6, .85, .95], ice: ['Ice', .3, .42, .92, 1], snow: ['Snow', 9, .04, .12, .75], water: ['Water', 9, 0, 0, 0] };
const segD = (x, z, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], t = clamp(((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz)); return Math.hypot(x - a[0] - dx * t, z - a[1] - dz * t); };
const ell = (x, z, [cx, cz, rx, rz, a]) => { const dx = x - cx, dz = z - cz, u = dx * cos(a) + dz * sin(a), v = -dx * sin(a) + dz * cos(a); return Math.hypot(u / rx, v / rz); };
for (const h of holes) { const q = h.pts[1] ?? h.g, p = h.pts[0], L = Math.hypot(q[0] - p[0], q[1] - p[1]), k = Math.min(.45, 42 / L); h.way = [[lerp(p[0], q[0], k), lerp(p[1], q[1], k)], ...h.pts.slice(1), [h.g[0], h.g[1]]]; h.path = [...h.pts, [h.g[0], h.g[1]]]; h.len = h.path.reduce((s, p, i, A) => i ? s + Math.hypot(p[0] - A[i - 1][0], p[1] - A[i - 1][1]) : 0, 0); h.cup = { x: h.g[0] + h.g[2] * .22, z: h.g[1] - h.g[2] * .18 }; h.cup.y = heightAt(h.cup.x, h.cup.z); }
export function lieAt(x, z, y = 1e9) {
  const o = groundAt(x, z, y), h0 = heightAt(x, z); if (o > h0 + .3 && o > SEA) return 'road'; if (h0 < SEA - .1 || pondAt(x, z)) return 'water';
  if (x > W.COURSE.x0 && x < W.COURSE.x1 && z > W.COURSE.z0 && z < W.COURSE.z1) for (const h of holes) {
    const g = ell(x, z, [h.g[0], h.g[1], h.g[2], h.g[2] * .92, .4]); if (g < 1) return 'green'; for (const s of h.sand) if (ell(x, z, s) < 1) return 'bunker'; if (g < 1.2) return 'fringe';
    if (Math.hypot(x - h.pts[0][0], z - h.pts[0][1]) < 6) return 'tee'; for (let i = 0; i < h.way.length - 1; i++) if (segD(x, z, h.way[i], h.way[i + 1]) < h.w / 2) return 'fairway';
  } const k = W.surf.k; return k === 1 || k === 2 || k === 6 ? 'road' : k === 3 ? 'ice' : k === 4 || k === 7 ? 'bunker' : k === 5 ? 'snow' : 'rough';
}

/* ---------- the ball in flight, bouncing and rolling ---------- */
const nrm = new V3(), vel = new V3();
function flight(b, dt, wind = 1) { // b: {x y z vx vy vz roll curve soft t}; returns the lie it's on while rolling
  b.t += dt;
  if (!b.roll) {
    windAt(b.x, b.y, b.z, w); const hv = Math.hypot(b.vx, b.vz) || 1, c = b.curve; b.vx += (w.x * .2 * wind - b.vx * .03 + b.vz / hv * c) * dt; b.vz += (w.z * .2 * wind - b.vz * .03 - b.vx / hv * c) * dt; b.vy -= 9.8 * dt;
    b.x += b.vx * dt; b.y += b.vy * dt; b.z += b.vz * dt; wall(b); const g = groundAt(b.x, b.z, b.y + .4), pond = pondAt(b.x, b.z); if (pond && b.y < pond.y || b.y < SEA && heightAt(b.x, b.z) < SEA) { b.wet = true; b.y = pond ? pond.y : SEA; return 'water'; }
    if (b.y <= g) { const e = .35, L = LIE[lieAt(b.x, b.z, b.y + .4)] ?? LIE.rough; nrm.set(heightAt(b.x - e, b.z) - heightAt(b.x + e, b.z), 2 * e, heightAt(b.x, b.z - e) - heightAt(b.x, b.z + e)).normalize(); vel.set(b.vx, b.vy, b.vz); const n = vel.dot(nrm); b.y = g; b.hits = (b.hits ?? 0) + 1; b.land ??= { x: b.x, z: b.z }; if (n < 0) { vel.addScaledVector(nrm, -n); const keep = L[3] * (b.hits === 1 ? 1 - b.soft : 1); vel.multiplyScalar(keep); if (-n * L[2] > .9) vel.addScaledVector(nrm, -n * L[2]); else b.roll = true; b.vx = vel.x; b.vy = b.roll ? 0 : vel.y; b.vz = vel.z; b.curve *= .2; b.bump = -n; } }
    return null;
  }
  const lie = lieAt(b.x, b.z, b.y + .4), L = LIE[lie], e = .3, gx = (groundAt(b.x + e, b.z, b.y + .4) - groundAt(b.x - e, b.z, b.y + .4)) / (2 * e), gz = (groundAt(b.x, b.z + e, b.y + .4) - groundAt(b.x, b.z - e, b.y + .4)) / (2 * e), v = Math.hypot(b.vx, b.vz); if (lie === 'water') { b.wet = true; return lie; }
  const steep = Math.hypot(gx, gz); if (steep < 2.5) { b.vx -= gx * 7 * dt; b.vz -= gz * 7 * dt; } const f = L[1] * dt, v2 = Math.hypot(b.vx, b.vz); if (v2 <= f || (v2 < .06 && steep * 7 < L[1])) { b.vx = b.vz = 0; b.still = true; } else { b.vx -= b.vx / v2 * f; b.vz -= b.vz / v2 * f; }
  b.x += b.vx * dt; b.z += b.vz * dt; wall(b); const g = groundAt(b.x, b.z, b.y + .4); if (g < b.y - .5) { b.roll = false; b.vy = 0; } else b.y = g; return lie;
}
const hp = { x: 0, z: 0 };
function wall(b) { hp.x = b.x; hp.z = b.z; const h = collide(hp, .06, b.y - .6, .7); if (h && h.o.t !== 2 && h.o.y1 > b.y + .05) { b.x = hp.x; b.z = hp.z; const n = b.vx * h.x + b.vz * h.z; if (n < 0) { b.vx -= 1.45 * n * h.x; b.vz -= 1.45 * n * h.z; b.vx *= .7; b.vz *= .7; b.knock = -n; } } }
const speed = {}; // how hard each club has to hit to carry its distance on the flat
for (const c of CLUBS) if (c.a) { let lo = 5, hi = 90; for (let i = 0; i < 22; i++) { const v = (lo + hi) / 2; let x = 0, y = 0, vx = v * cos(c.a), vy = v * sin(c.a); while (y >= 0) { vx -= vx * .03 / 120; vy -= 9.8 / 120; x += vx / 120; y += vy / 120; } x > c.d ? hi = v : lo = v; } speed[c.name] = lo; }
const reach = c => c.a ? c.d * K('golf', 'power1', 1.08) * K('golf', 'power2', 1.08) : c.d;
const fromLie = (c, lie) => { let k = LIE[lie][4]; if (lie === 'bunker' && c.name === 'Sand wedge') k = .95; if (c.name === 'Driver' && lie !== 'tee') k *= lie === 'fairway' ? .92 : .7; return has('golf', 'rough') ? 1 - (1 - k) * .5 : k; };
function launch(b, c, pow, aim, acc, shape = 0, lie) { // turn a swing into a moving ball
  const e = Object.assign(b, { t: 0, hits: 0, land: undefined, sunk: 0, lip: 0, knock: 0, roll: false, still: false, wet: false, curve: 0, soft: 0, bump: 0 }); if (!c.a) { const v = Math.sqrt(2 * LIE.green[1] * c.d * pow); e.roll = true; e.vx = sin(aim) * v; e.vz = cos(aim) * v; e.vy = 0; return e; }
  const v = speed[c.name] * Math.sqrt(pow * fromLie(c, lie) * reach(c) / c.d) * (1 - Math.min(Math.abs(acc), 1.4) * .07), a = aim - acc * (hard() ? .13 : .1) + shape * .055; e.vx = sin(a) * cos(c.a) * v; e.vz = cos(a) * cos(c.a) * v; e.vy = sin(c.a) * v; e.curve = -acc * 2.2 * (v / 40) + -shape * 2.6 * (v / 45); e.soft = clamp((c.a - .5) * .75 * K('golf', 'soft', 1.45), 0, .85); return e;
}

/* ---------- a round ---------- */
export const GF = { on: false, kind: '', st: 'aim', i: 0, list: [], shots: 0, card: [], b: { x: 0, y: 0, z: 0 }, aim: 0, club: 0, m: 0, dir: 1, pow: 0, lie: 'tee', t: 0, view: null, pin: null, msg: '', best: 0, again: 0 };
export const LANES = []; // mini putt, filled in below
const pin = () => GF.pin, dist = (a, b) => Math.hypot(a.x - b.x, a.z - b.z), easy = () => level() === 'Easy', hard = () => level() === 'Hard';
export const hole = () => GF.kind === 'round' ? holes[GF.list[GF.i]] : null, putting = () => GF.kind === 'mini' || !CLUBS[GF.club].a, club = () => CLUBS[GF.club];
const RUN = [14, 12, 9, 6, 4, 2, 1];
export function pinMark() { // how full the meter should be to reach the pin on a calm day; nothing on Hard
  if (!GF.pin || hard()) return null; const c = club(); ballAt(bp); const d = dist(bp, GF.pin); if (GF.kind === 'mini') return clamp((d + .5) / 20, 0, 1); if (!c.a) return clamp((d + .4 + (GF.pin.y - GF.b.y) * 9.7) / c.d, .02, 1); return clamp((d - RUN[GF.club] + (GF.pin.y - GF.b.y) * .7) / (reach(c) * fromLie(c, GF.lie)), .02, 1);
}
export const clubReach = () => Math.round(reach(club()) * (club().a ? fromLie(club(), GF.lie) : 1)), toPin = () => { if (!GF.pin) return null; ballAt(bp); return dist(bp, GF.pin); };
export const lieName = () => LIE[GF.lie]?.[0] ?? '';
const NAMES = { '-4': 'Condor', '-3': 'Albatross', '-2': 'Eagle', '-1': 'Birdie', 0: 'Par', 1: 'Bogey', 2: 'Double bogey', 3: 'Triple bogey' };
export const parOf = i => GF.kind === 'mini' ? LANES[i].par : holes[i].par, toPar = () => GF.card.reduce((s, n, i) => s + n - parOf(GF.list[i]), 0), parText = n => n === 0 ? 'level par' : n > 0 ? `${n} over par` : `${-n} under par`;
function begin(kind, list) { wear(null); fig.pack.visible = false; Object.assign(GF, { on: true, kind, list, i: 0, card: [], best: 0, st: 'aim', view: null }); G.mode = kind === 'mini' ? 'putt' : 'golf'; G.cam.free = 0; G.cam.pitch = .2; }
export function playRound(list) { begin('round', list); teeUp(); }
export function playRange() { begin('range', [0]); GF.pin = null; Object.assign(GF.b, { x: RANGE.x, z: RANGE.z, y: heightAt(RANGE.x, RANGE.z) }); GF.aim = Math.PI / 2; GF.club = 0; GF.shots = 0; GF.balls = 0; ready(); G.say('Practise as long as you like. Rings are at 50, 100, 150 and 200 m.'); }
export function playMini(from = 0) { begin('mini', Array.from({ length: 9 - from }, (_, i) => i + from)); teeUp(); }
export function quitGolf() { GF.on = false; GF.view = null; G.target = null; hide(); stow(); fig.pack.visible = true; }
BAG.golf = { name: 'Golf clubs', verb: 'Swing', tip: 'Hit a ball from anywhere. The course is on the map if you want to keep score.', start() { begin('free', [0]); GF.pin = null; const f = G.yaw; Object.assign(GF.b, { x: P.x + sin(f) * 1, z: P.z + cos(f) * 1 }); GF.b.y = groundAt(GF.b.x, GF.b.z, P.y + .5); GF.aim = f; GF.club = 3; GF.shots = 0; ready(); } };
for (const m of ['golf', 'putt']) LIGHT.add(m);
function teeUp() {
  const n = GF.list[GF.i]; GF.shots = 0; GF.again = has(GF.kind === 'mini' ? 'putt' : 'golf', 'again') ? 1 : 0;
  if (GF.kind === 'mini') { const L = LANES[n]; GF.lane = L; GF.b = { x: L.tee[0], z: L.tee[1], vx: 0, vz: 0, y: 0 }; GF.aim = 0; GF.pin = { x: L.o[0] + L.cup[0], z: L.o[1] + L.cup[1], y: MINI.y }; P.set(L.o[0], MINI.y, L.o[1]); ready(); return G.say(`${L.name}, par ${L.par}. ${L.hint}`); }
  const h = holes[n], [x, z] = h.pts[0]; GF.pin = h.cup; Object.assign(GF.b, { x, z, y: heightAt(x, z) }); ready(true); G.say(`Hole ${n + 1}: par ${h.par}, ${Math.round(h.len)} m.${n || GF.card.length ? '' : ' Turn with the stick, then tap Swing.'}`);
}
function ready(tee) { // walk up to the ball, pick a club and a line
  const b = GF.b; GF.st = 'aim'; GF.m = 0; GF.pow = 0; GF.sim = ''; GF.view = null; if (GF.kind === 'mini') { stand(); return; }
  GF.lie = lieAt(b.x, b.z, b.y + .4); GF.from = { x: b.x, y: b.y, z: b.z };
  if (GF.pin) { const d = dist(b, GF.pin), h = hole(); let tx = GF.pin.x, tz = GF.pin.z; const top = reach(CLUBS[0]) * fromLie(CLUBS[0], GF.lie); GF.aim = Math.atan2(tx - b.x, tz - b.z); GF.club = GF.lie === 'green' || (GF.lie === 'fringe' && d < 16) ? d > 7 ? 7 : 8 : pick(d, GF.lie);
    if (d > top * 1.04 && h.path.length > 2) { let best = null; for (let i = 0; i < h.path.length - 1; i++) for (let u = 0; u <= 1; u += .05) { const x = lerp(h.path[i][0], h.path[i + 1][0], u), z = lerp(h.path[i][1], h.path[i + 1][1], u), r = Math.hypot(x - b.x, z - b.z); if (r > 40 && r < top * .98 && !pondAt(x, z)) best = [x, z, r]; } if (best) { GF.aim = Math.atan2(best[0] - b.x, best[1] - b.z); GF.club = pick(best[2], GF.lie); } } } else if (GF.kind === 'free') GF.club = GF.lie === 'green' ? 7 : Math.min(GF.club, 6);
  if (GF.kind === 'range') GF.lie = 'tee'; stand();
}
const pick = (d, lie) => { for (let i = 6; i >= 0; i--) if (reach(CLUBS[i]) * fromLie(CLUBS[i], lie) * 1.03 + (i < 3 ? 6 : 0) >= d && !(i === 0 && lie !== 'tee')) return i; return lie === 'tee' ? 0 : lie === 'bunker' ? 4 : lie === 'rough' ? 2 : 1; };
const ballAt = o => { const b = GF.b; if (GF.kind === 'mini') { const L = GF.lane; o.set(L.o[0] + b.x, MINI.y + .1 + L.h(b.x, b.z), L.o[1] + b.z); } else o.set(b.x, b.y, b.z); return o; }, bp = new V3();
function stand() { ballAt(bp); const a = GF.aim, r = GF.kind === 'mini' || putting() ? .62 : .84; P.set(bp.x + cos(a) * r, 0, bp.z - sin(a) * r); P.y = GF.kind === 'mini' ? MINI.y + (GF.lane.h(bp.x + cos(a) * r - GF.lane.o[0], bp.z - sin(a) * r - GF.lane.o[1]) || 0) + .02 : groundAt(P.x, P.z, bp.y + 1); G.yaw = a - Math.PI / 2; }

/* ---------- swinging: tap to start, tap for power, tap again as it comes back ---------- */
function swing(dt) {
  const mini = GF.kind === 'mini', p = putting(), t = mini ? K('putt', 'steady', .7) : p ? .8 : 1;
  if (GF.st === 'aim') {
    const s = I.x * Math.abs(I.x) * (p ? .55 : .95) + I.x * .12; if (I.x) { GF.aim -= s * dt; GF.sim = ''; } if (!mini) { const max = GF.lie === 'green' || GF.kind === 'free' || GF.lie === 'fringe' ? 8 : 6; if (I.hit.clubUp && GF.club > 0) { GF.club--; GF.sim = ''; G.sfx('tick'); } if (I.hit.clubDn && GF.club < max) { GF.club++; GF.sim = ''; G.sfx('tick'); } }
    if (I.hit.swing) { GF.st = 'up'; GF.m = 0; GF.dir = 1; } if (I.hit.again && GF.again && GF.undo) { GF.again = 0; Object.assign(GF.b, GF.undo.b, { vx: 0, vz: 0 }); GF.shots = GF.undo.shots; GF.undo = null; ready(); G.say('Take that one again.'); G.sfx('chime'); } stand(); return;
  }
  if (GF.st === 'up') { GF.m += GF.dir * dt / 1.2 * t; if (GF.m >= 1) { GF.m = 1; GF.dir = -1; } if (GF.m <= 0 && GF.dir < 0) { GF.st = 'aim'; GF.m = 0; return; } if (I.hit.swing) { GF.pow = Math.max(GF.m, .02); if (p || easy()) { GF.acc = 0; hit(); } else { GF.st = 'down'; } } }
  else if (GF.st === 'down') { GF.m -= dt / .95; if (I.hit.swing || GF.m < -.158) { const z = zone(), e = GF.m; GF.acc = I.hit.swing ? Math.abs(e) < z ? 0 : clamp((Math.abs(e) - z) / .14, 0, 1.3) * Math.sign(e) : -1.3; hit(); } }
}
export const zone = () => (hard() ? .022 : .04) * K('golf', 'smooth', 1.5);
function hit() {
  const mini = GF.kind === 'mini'; GF.undo = { b: { x: GF.b.x, y: GF.b.y, z: GF.b.z }, shots: GF.shots }; GF.shots++; GF.st = 'strike'; GF.t = 0; GF.shape = !mini && !putting() && has('golf', 'shape') && Math.abs(I.x) > .4 ? Math.sign(I.x) : 0;
}
function strike() {
  const b = GF.b, c = club(); GF.st = 'fly'; GF.t = 0; GF.trail = []; GF.fast = 1; if (GF.kind === 'mini') { const v = Math.sqrt(2 * FELT * 20 * GF.pow); Object.assign(b, { vx: sin(GF.aim) * v, vz: cos(GF.aim) * v, still: false, wet: false, sunk: 0, tun: null, t: 0 }); G.sfx('putt'); return; }
  launch(b, c, GF.pow, GF.aim, GF.acc, GF.shape, GF.lie); G.sfx(c.a ? 'drive' : 'putt'); if (c.a) { const col = { bunker: 0xf3dda3, rough: 0x9ccb52, fairway: 0x9ccb52, snow: 0xffffff }[GF.lie]; if (col) puff(b.x, b.y, b.z, GF.lie === 'bunker' ? 12 : 5, 2.4, .12, col); if (!easy() && Math.abs(GF.acc) < .01) { G.say('Perfect strike.'); gain('golf', 1); } else if (Math.abs(GF.acc) > .55) G.say(GF.acc > 0 ? 'Pulled it left.' : 'Pushed it right.'); }
}
let fast = 0;
function flying(dt) {
  const b = GF.b, mini = GF.kind === 'mini'; if (I.hit.swing) GF.fast = 4; const n = 4 * GF.fast; GF.t += dt;
  for (let i = 0; i < n && !b.still && !b.wet && !b.sunk; i++) {
    if (mini) { lane(b, dt / 4); if ((b.t = (b.t ?? 0) + dt / 4) > 25) b.still = true; } else { const lie = flight(b, dt / 4); if (b.bump) { const v = b.bump; b.bump = 0; if (v > 1.5) { G.sfx('bounce'); const L = lieAt(b.x, b.z, b.y + .4); if (L === 'bunker') puff(b.x, b.y, b.z, 9, 2, .14, 0xf3dda3); if (L === 'snow') puff(b.x, b.y, b.z, 7, 1.6, .12, 0xffffff); } } if (b.knock > 1.5) { G.sfx('knock'); b.knock = 0; }
      const c = GF.pin; if (c && b.y < c.y + .25) { const d = dist(b, c), v = Math.hypot(b.vx, b.vz); if (d < .2 && v < (b.roll ? easy() ? 2.7 : hard() ? 1.6 : 2.1 : 1.6)) b.sunk = 1; else if (d < .2 && b.roll) { b.vx *= .82; b.vz *= .82; if (!b.lip) { b.lip = 1; G.sfx('knock'); } } } if (b.t > 26) b.still = true; }
  }
  ballAt(bp); const tr = GF.trail; if (!mini && !b.roll && (!tr.length || Math.hypot(bp.x - tr.at(-1)[0], bp.y - tr.at(-1)[1], bp.z - tr.at(-1)[2]) > 1.2)) tr.push([bp.x, bp.y, bp.z]);
  if (b.sunk) { GF.st = 'done'; GF.t = 0; G.sfx('cup'); } else if (b.wet) { puff(bp.x, bp.y, bp.z, 14, 3, .3, 0xd8f4f5); G.sfx('splash'); GF.st = 'wet'; GF.t = 0; } else if (b.still) { GF.st = 'rest'; GF.t = 0; b.lip = 0; }
}
function after(dt) { // the ball has stopped: penalties, scores, then the next shot
  const b = GF.b, mini = GF.kind === 'mini', skill = mini ? 'putt' : 'golf'; GF.t += dt; if (GF.t < (GF.st === 'done' ? 1.1 : .75)) return;
  if (GF.st === 'wet') {
    if (mini) { const free = has('putt', 'lucky') && !GF.lucky; if (free) GF.lucky = 1; else GF.shots++; Object.assign(b, GF.undo.b, { vx: 0, vz: 0, wet: false }); G.say(free ? 'Lucky ball: that one came back free.' : 'In the water. One stroke added.'); }
    else if (GF.kind === 'free') { Object.assign(b, GF.from, { wet: false }); G.say('Splash. Here’s another ball.'); }
    else { let x = b.x, z = b.z; const f = GF.from, d = Math.hypot(f.x - x, f.z - z) || 1; for (let i = 0; i < 400 && (pondAt(x, z) || heightAt(x, z) < SEA + .4); i++) { x += (f.x - x) / d * .8; z += (f.z - z) / d * .8; } x += (f.x - x) / d * 2; z += (f.z - z) / d * 2; Object.assign(b, { x, z, y: heightAt(x, z), wet: false }); if (GF.kind === 'round') GF.shots++; G.say('In the water. One penalty stroke, and you drop a ball beside it.'); }
    return over() || ready();
  }
  if (GF.st === 'done') return holed();
  if (GF.kind === 'range') { const d = Math.round(Math.hypot(b.x - RANGE.x, b.z - RANGE.z)); GF.balls++; if (d > GF.best) GF.best = d; const ring = [50, 100, 150, 200].find(q => Math.hypot(b.x - RANGE.x - q, b.z - RANGE.z) < 9); record(d); G.big(`${d} m`, ring ? `Inside the ${ring} m ring` : `Longest today: ${GF.best} m`); gain('golf', ring ? 4 : 1.2); Object.assign(b, { x: RANGE.x, z: RANGE.z, y: heightAt(RANGE.x, RANGE.z) }); const keep = GF.club, a = GF.aim; ready(); GF.club = keep; GF.aim = a; stand(); return; }
  if (!mini) { const d = Math.round(Math.hypot(b.x - GF.from.x, b.z - GF.from.z)); if (club().a) { record(d); gain('golf', GF.kind === 'round' ? 1.4 : .8); } if (GF.kind === 'free') G.say(`${d} m`); else { const h = hole(); let off = 1e9; for (let i = 0; i < h.path.length - 1; i++) off = Math.min(off, segD(b.x, b.z, h.path[i], h.path[i + 1])); if (off > 95) { GF.shots++; Object.assign(b, GF.from); G.say('Out of bounds. One penalty stroke, and play it again.'); } else if (GF.pin && club().a) G.say(`${LIE[lieAt(b.x, b.z, b.y + .4)][0]}, ${Math.round(dist(b, GF.pin))} m to the pin.`); } }
  over() || ready();
}
const record = d => { if (d > (save.best.drive ?? 0) && d > 120) { save.best.drive = d; G.dirty = true; } };
function over() { const par = GF.kind === 'round' ? hole().par : GF.kind === 'mini' ? GF.lane.par : 0; if (!par || GF.shots < par + (GF.kind === 'mini' ? 4 : 6)) return false; GF.shots = par + (GF.kind === 'mini' ? 4 : 6); G.big('Picked up', `That’s the limit for this ${GF.kind === 'mini' ? 'lane' : 'hole'}. On to the next one.`); score(); return true; }
function holed() {
  const mini = GF.kind === 'mini', n = GF.list[GF.i], par = parOf(n), d = GF.shots - par, ace = GF.shots === 1, skill = mini ? 'putt' : 'golf'; if (GF.kind === 'free') return ready();
  gain(skill, Math.max(mini ? 4 : 8, mini ? 9 - d * 5 : 26 - d * 14) + (ace ? mini ? 9 : 90 : 0)); if (ace) { save.stat.aces = (save.stat.aces ?? 0) + 1; G.dirty = true; }
  let prize = ace ? mini ? 10 : 200 : !mini && d < 0 ? 15 * -d : 0; if (prize) G.pay(prize); GF.card.push(GF.shots); const t = toPar(); GF.card.pop();
  G.big(ace ? 'Hole in one!' : NAMES[d] ?? `${GF.shots} strokes`, `${GF.shots} ${GF.shots === 1 ? 'stroke' : 'strokes'} on a par ${par}. You’re ${parText(t)}.${prize ? ` You win $${prize}.` : ''}`); G.sfx(d <= 0 ? 'win' : 'chime'); score();
}
function score() {
  GF.card.push(GF.shots); GF.lucky = 0; GF.undo = null; GF.st = 'next'; GF.t = 0;
}
function next(dt) {
  GF.t += dt; if (GF.t < 2.4 && !I.hit.swing) return; if (++GF.i < GF.list.length) return teeUp();
  const mini = GF.kind === 'mini', full = GF.list.length === 9, tot = GF.card.reduce((a, b) => a + b, 0), d = toPar(), key = mini ? 'putt9' : 'golf9', was = save.best[key]; G.scored?.(full ? key : mini ? 'putt' : 'golf3', tot); let prize = 0, best = false; if (full) { prize = d <= 0 ? mini ? 25 : 80 : d <= (mini ? 4 : 9) ? mini ? 10 : 30 : 0; if (prize) G.pay(prize); if (!was || tot < was) { save.best[key] = tot; best = true; } gain(mini ? 'putt' : 'golf', mini ? 15 : 40); G.dirty = true; }
  const r = { mini, list: GF.list.slice(), card: GF.card.slice(), pars: GF.list.map(parOf), tot, d, prize, best: best && !!was, first: best && !was }; quitGolf(); const q = mini ? [MINI.x, MINI.z + MINI.hz + 5, Math.PI] : [CLUB.x + 12, CLUB.z, -Math.PI / 2]; G.jump?.(...q); G.onCard?.(r);
}
function tick(dt) {
  if (I.hit.use) { const was = GF.kind; quitGolf(); return G.say(was === 'free' ? 'Clubs back in the bag.' : was === 'range' ? 'Good practice.' : 'Round stopped.'); }
  if (GF.st === 'aim' || GF.st === 'up' || GF.st === 'down') swing(dt); else if (GF.st === 'strike') { GF.t += dt; if (GF.t > .16) strike(); } else if (GF.st === 'fly') flying(dt); else if (GF.st === 'next') next(dt); else after(dt); if (!GF.on) return;
  // the golfer
  const s = GF.st, pt = putting(), a = s === 'up' || s === 'down' ? -(s === 'up' ? GF.m : Math.max(GF.m, 0)) : s === 'strike' ? lerp(-GF.pow, .3, clamp(GF.t / .16)) : s === 'fly' && GF.t < 1.6 ? 1 : 0; fig.pose('golf', dt, { s: pt ? a * .3 : a, putt: pt, k: s === 'strike' ? 40 : s === 'fly' ? 13 : 16 }); clubs.wood.visible = !pt && GF.club < 2; clubs.iron.visible = !pt && GF.club >= 2; clubs.putter.visible = pt; rider.position.copy(P); rider.rotation.set(0, G.yaw, 0); fig.helmet.visible = false;
  ballAt(bp); const fly = s === 'fly' || s === 'rest' || s === 'wet' || s === 'done' || s === 'next', v = GF.view ??= { x: bp.x, y: bp.y, z: bp.z, yaw: GF.aim }; const b = GF.b, mv = Math.hypot(b.vx ?? 0, b.vz ?? 0);
  if (fly && !pt) { if (mv > 1.5) v.yaw = Math.atan2(b.vx, b.vz); v.d = 8.5; v.h = 1.1; v.pit = .06; v.k = 1.6; } else { v.yaw = GF.aim; v.d = pt ? GF.kind === 'mini' ? 3.5 : 4.3 : 5.6; v.h = pt ? GF.kind === 'mini' ? .9 : .75 : 1.9; v.pit = pt ? GF.kind === 'mini' ? .32 : .16 : .03; v.k = fly ? .4 : 9; }
  const q = fly && GF.fast < 2 ? 9 : 14; v.x = damp(v.x, bp.x, q, dt); v.y = damp(v.y, bp.y, q, dt); v.z = damp(v.z, bp.z, q, dt); if (Math.hypot(v.x - bp.x, v.z - bp.z) > 40) { v.x = bp.x; v.y = bp.y; v.z = bp.z; } G.target = GF.pin && GF.kind === 'round' && dist(bp, GF.pin) > 25 ? { x: GF.pin.x, z: GF.pin.z, y: GF.pin.y } : null;
}
MODES.golf = MODES.putt = tick;

/* ---------- what you see: ball, club, trail, aiming marks ---------- */
const ball = new Builder().ball(0xffffff, 0, 0, 0, 1, 1, 1, 2).mesh(); ball.visible = false; scene.add(ball); const orange = new Builder().ball(0xff8a2a, 0, 0, 0, 1, 1, 1, 2).mesh(); orange.visible = false; scene.add(orange);
const clubs = { wood: new Builder().rod(PAL.steel, 0, -.24, 0, 0, -1.14, .1, .013).cyl(PAL.ink, 0, -.3, .005, .02, .2, 0, 0, 0, 6).ball(PAL.coral, .05, -1.17, .12, .08, .045, .06).mesh(), iron: new Builder().rod(PAL.steel, 0, -.24, 0, 0, -1.14, .1, .012).cyl(PAL.ink, 0, -.3, .005, .02, .2, 0, 0, 0, 6).box(PAL.steel, .05, -1.16, .11, .12, .07, .03, .3, 0, 0).mesh(), putter: new Builder().rod(PAL.steel, 0, -.24, 0, 0, -1.02, .1, .012).cyl(PAL.ink, 0, -.3, .005, .02, .2, 0, 0, 0, 6).box(PAL.mustard, .02, -1.04, .11, .16, .035, .05).mesh() };
for (const c of Object.values(clubs)) { c.visible = false; fig.arm[1].e.add(c); }
const hide = () => { pinPost.visible = landPost.visible = false; for (const c of Object.values(clubs)) c.visible = false; ball.visible = orange.visible = ring.visible = dots.visible = false; };
const ring = new THREE.Mesh(new THREE.RingGeometry(.86, 1, 40).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0xfffaf0, transparent: true, opacity: .9, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -60 })); ring.visible = false; scene.add(ring);
// markers you can see from far away: where the pin is, and where the shot would land
const post = (c, flag) => { const b = new Builder().rod(c, 0, 0, 0, 0, 1, 0, .02).ball(c, 0, 1.06, 0, .08); if (flag) b.cone(c, 0, .93, 0, .078, .2, 8, Math.PI); return b.mesh(); }; const pinPost = post(PAL.coral, true), landPost = post(PAL.white); for (const m of [pinPost, landPost]) { m.visible = m.castShadow = false; m.frustumCulled = false; scene.add(m); }
const ND = 46, dots = new THREE.InstancedMesh(new THREE.CircleGeometry(1, 12).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0xfffaf0, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -60 }), ND); dots.visible = false; dots.frustumCulled = false; scene.add(dots); const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _p = new V3(), _s = new V3();
const dot = (i, x, y, z, r) => dots.setMatrixAt(i, _m.compose(_p.set(x, y, z), _q.identity(), _s.set(r, 1, r)));
function preview() { // where this club would land, or the line of the putt
  const key = [GF.aim.toFixed(3), GF.club, GF.b.x.toFixed(2), GF.b.z.toFixed(2), GF.kind].join(); if (key === GF.sim) return; GF.sim = key; const mini = GF.kind === 'mini'; let n = 0;
  if (mini) { const L = GF.lane, b = { x: GF.b.x, z: GF.b.z, vx: sin(GF.aim) * 3.4, vz: cos(GF.aim) * 3.4 }, max = K('putt', 'look', 4.4, 2), bank = has('putt', 'bank'); let go = 0, last = 0; for (let i = 0; i < 900 && go < max; i++) { const x = b.x, z = b.z, hits = L.bounce(b, 1 / 240, true); b.x += b.vx / 240; b.z += b.vz / 240; const s = Math.hypot(b.x - x, b.z - z); go += s; last += s; if (hits && !bank) break; if (last > .16 && n < ND) { last = 0; dot(n++, L.o[0] + b.x, MINI.y + .115 + L.h(b.x, b.z), L.o[1] + b.z, .024); } } ring.visible = false; }
  else if (!club().a) { const d = GF.pin ? dist(GF.b, GF.pin) : club().d * .5, read = has('golf', 'reader'); if (read && GF.pin) { const c = CLUBS[7], b = { ...GF.b }; launch(b, c, Math.min(1, (d + .4) / c.d), GF.aim, 0, 0, 'green'); let go = 0; while (!b.still && go < d + 1 && b.t < 14 && n < ND) { const x = b.x, z = b.z; for (let i = 0; i < 4; i++) flight(b, 1 / 60, 0); go += Math.hypot(b.x - x, b.z - z); dot(n++, b.x, b.y + .02, b.z, .035); } } else for (let s = .35; s < Math.min(3.2, d) && n < ND; s += .35) { const x = GF.b.x + sin(GF.aim) * s, z = GF.b.z + cos(GF.aim) * s; dot(n++, x, heightAt(x, z) + .02, z, .035); } ring.visible = false; }
  else { const b = { ...GF.b }; launch(b, club(), 1, GF.aim, 0, 0, GF.lie); while (!b.land && b.t < 12 && !b.wet) flight(b, 1 / 45, has('golf', 'wind') ? 1 : 0); const q = b.land ?? b; ring.position.set(q.x, groundAt(q.x, q.z, 1e9) + .1, q.z); GF.mark = q; ring.visible = !hard(); }
  for (let i = n; i < ND; i++) dot(i, 0, -90, 0, .001); dots.instanceMatrix.needsUpdate = true; dots.visible = n > 0;
}
extra.push((dt, eye) => {
  if (!GF.on) return; ballAt(bp); const d = eye.distanceTo(bp), b = cover.value > .45 ? orange : ball, o = b === ball ? orange : ball, mini = GF.kind === 'mini', r = Math.max(mini ? .058 : .05, d * (!mini && GF.st === 'fly' ? .0105 : .0062)); o.visible = false; b.visible = GF.st !== 'next' && !(GF.st === 'done' && GF.t > .35) && !GF.b.tun; b.position.set(bp.x, bp.y + r * (mini ? .8 : .9) - (GF.st === 'done' ? GF.t * .5 : 0), bp.z); b.scale.setScalar(r);
  const pd = GF.pin && !mini ? eye.distanceTo(_p.set(GF.pin.x, GF.pin.y, GF.pin.z)) : 0; pinPost.visible = pd > 22 && GF.st !== 'next'; if (pinPost.visible) { pinPost.position.set(GF.pin.x, GF.pin.y, GF.pin.z); pinPost.scale.setScalar(Math.max(4, pd * .085)); }
  if (GF.st === 'aim' || GF.st === 'up' || GF.st === 'down') { preview(); landPost.visible = ring.visible; if (ring.visible) { landPost.position.copy(ring.position); landPost.scale.setScalar(Math.max(2, eye.distanceTo(ring.position) * .045)); } if (ring.visible) { const s = Math.max(2.4, eye.distanceTo(ring.position) * .022); ring.scale.set(s, 1, s); } } else ring.visible = dots.visible = landPost.visible = false;
  const T = GF.trail; if (GF.st === 'fly' && T?.length > 2 && !mini) { let i0 = 0; for (let i = T.length - 1; i > 0; i--) if (Math.hypot(T[i][0] - eye.x, T[i][1] - eye.y, T[i][2] - eye.z) < 6.8) { i0 = i + 1; break; } const n = T.length - 1 - i0, parts = n < 1 ? 0 : Math.min(5, Math.ceil(n / 12)); for (let k = 0; k < parts; k++) strand((u, v) => { const f = i0 + (k + u) / parts * n, i = Math.min(i0 + n - 1, Math.floor(f)), t = f - i; v.set(lerp(T[i][0], T[i + 1][0], t), lerp(T[i][1], T[i + 1][1], t), lerp(T[i][2], T[i + 1][2], t)); }, 0xffffff, 4.5, eye); }
});

/* ---------- flags, signs, clubhouse, range ---------- */
{
  const B = new Builder(); holes.forEach((h, i) => {
    const { x, y, z } = h.cup, [tx, tz] = h.pts[0], q = h.path[1], a = Math.atan2(q[0] - tx, q[1] - tz), ty = heightAt(tx, tz), sx = tx + cos(a) * 6.5 - sin(a) * 2, sz = tz - sin(a) * 6.5 - cos(a) * 2; B.cyl(PAL.white, x, y + .012, z, .215, .02, 0, 0, 0, 18).cyl(PAL.ink, x, y + .02, z, .175, .02, 0, 0, 0, 18).rod(PAL.white, x, y, z, x, y + 3.1, z, .045).tri([x, y + 3.1, z], [x, y + 2.3, z], [x + 1.1, y + 2.7, z], [PAL.coral, PAL.mustard, PAL.blue][i % 3]).tri([x, y + 3.1, z], [x + 1.1, y + 2.7, z], [x, y + 2.3, z], [PAL.coral, PAL.mustard, PAL.blue][i % 3]);
    for (const s of [-1, 1]) B.ball(PAL.coral, tx + cos(a) * 2.6 * s, ty + .1, tz - sin(a) * 2.6 * s, .13); const y0 = heightAt(sx, sz), s = sign(`HOLE ${i + 1}`, 2.5, 1.25, '#1f4fa3', '#fff', `Par ${h.par}, ${Math.round(h.len)} m`); put(s, sx, y0 + 1.5, sz, a + Math.PI); const bk = new Builder().box(PAL.wood, 0, 1.5, .05, 2.6, 1.35, .06).rod(PAL.wood, -1, 0, .08, -1, 1.1, .08, .06).rod(PAL.wood, 1, 0, .08, 1, 1.1, .08, .06).mesh(); put(bk, sx, y0, sz, a + Math.PI + Math.PI); bk.visible = true;
    spots.push({ x: tx, z: tz, y: ty, r: 6, label: `Play from hole ${i + 1}`, go: () => playRound([...holes.keys()].slice(i)) });
  });
  const { x, z, y } = CLUB; B.box(PAL.white, x, y + 2.2, z, 11, 5.4, 19).box(PAL.dark, x, y + .3, z, 11.4, 1.6, 19.4).box(PAL.wood, x + 8, y + .1, z, 5.4, .3, 17); for (const o of [-7, -2.4, 2.4, 7]) B.box(o > -3 && o < 0 ? PAL.dark : 0xffdf9a, x + 5.56, y + (o > -3 && o < 0 ? 1.4 : 2.3), z + o, .12, o > -3 && o < 0 ? 2.8 : 1.9, 2.2).rod(PAL.white, x + 10.4, y, z + o, x + 10.4, y + 3.4, z + o, .09); B.box(PAL.coral, x + 8, y + 3.5, z, 5.8, .22, 18);
  put(new Builder().prism(PAL.coral, [[-7, 0], [0, 4.2], [7, 0]], 21).mesh(matS), x, y + 4.8, z, Math.PI / 2); addBox(x, z, 5.7, 9.7, y - 2, y + 8); put(sign('GOLF CLUB', 7.5, 1.5, '#1f4fa3'), x + 10.95, y + 4.5, z, Math.PI / 2); spots.push({ x: x + 12, z, y, r: 5, label: 'Golf club', go: () => G.onClub?.() });
  for (let i = 0; i < 3; i++) { const cx = x + 13, cz = z - 14 - i * 3.4, cy = heightAt(cx, cz), c = [PAL.coral, PAL.teal, PAL.mustard][i]; B.box(PAL.white, cx, cy + .55, cz, 2.3, .4, 1.2).box(c, cx + .9, cy + .85, cz, .6, .6, 1.2).box(PAL.dark, cx - .15, cy + .95, cz, .6, .2, 1.1).box(PAL.white, cx - .1, cy + 1.95, cz, 1.7, .08, 1.3); for (const [a, b] of [[.7, .55], [.7, -.55], [-.85, .55], [-.85, -.55]]) B.rod(PAL.dark, cx + a, cy + .8, cz + b, cx + a * .95, cy + 1.95, cz + b, .025); for (const [a, b] of [[.75, .6], [.75, -.6], [-.75, .6], [-.75, -.6]]) B.cyl(PAL.ink, cx + a, cy + .25, cz + b, .25, .16, Math.PI / 2, 0, 0, 10); addBox(cx, cz, 1.2, .7, cy - 1, cy + 2); }
  for (const d of [50, 100, 150, 200]) { const X = RANGE.x + d, Z = RANGE.z - 13, Y = heightAt(X, Z); put(sign(String(d), 2.6, 1.6, ['#f2745a', '#b8791a', '#36a398', '#3f7fd0'][d / 50 - 1]), X, Y + 2.1, Z, -Math.PI / 2); B.rod(PAL.wood, X + .06, Y, Z - .9, X + .06, Y + 1.4, Z - .9, .06).rod(PAL.wood, X + .06, Y, Z + .9, X + .06, Y + 1.4, Z + .9, .06).box(PAL.wood, X + .07, Y + 2.1, Z, .06, 1.7, 2.7); }
  spots.push({ x: RANGE.x, z: RANGE.z, get y() { return heightAt(RANGE.x, RANGE.z); }, r: 7, label: 'Driving range', go: playRange }); put(B.mesh(matS));
}

/* ---------- mini putt ---------- */
const FELT = .9, R0 = .075, box = (x0, z0, x1, z1) => [[x0, z0], [x1, z0], [x1, z1], [x0, z1]], flat = () => 0, bell = (v, c, s) => Math.exp(-(((v - c) / s) ** 2));
const defs = [
  { name: 'Straight and true', par: 2, hint: 'Nothing in the way. Just get the speed right.', polys: [box(-1, 0, 1, 10)], cup: [0, 8.7] },
  { name: 'The corner', par: 2, hint: 'Bounce it off the angled board.', polys: [[[-1, 0], [1, 0], [1, 6.8], [5.2, 6.8], [5.2, 8.8], [1, 8.8], [-1, 6.8]]], cup: [4.3, 7.8] },
  { name: 'The windmill', par: 3, hint: 'Wait for a gap between the sails.', polys: [box(-1.2, 0, 1.2, 11.2)], cup: [0, 10], segs: [[-1.2, 5.6, -.3, 5.6], [.3, 5.6, 1.2, 5.6], [-.3, 5.6, -.3, 6.8], [.3, 5.6, .3, 6.8], [-1.2, 6.8, -.3, 6.8], [.3, 6.8, 1.2, 6.8]], move: (t, o) => { const a = (t * .95) % (Math.PI / 2); if (a < .3 || a > Math.PI / 2 - .3) o.segs.push([-.32, 5.45, .32, 5.45, 0, 0]); } },
  { name: 'Camel hump', par: 2, hint: 'Hit it hard enough to get over, but no harder.', polys: [box(-1.1, 0, 1.1, 11)], cup: [0, 9.4], h: (x, z) => .34 * bell(z, 5, .95) },
  { name: 'Pinball', par: 3, hint: 'The posts are springy.', polys: [box(-1.9, 0, 1.9, 10.4)], cup: [0, 9.3], posts: [[0, 4, .3], [-1, 5.3, .28], [1, 5.3, .28], [0, 6.6, .3], [-1.05, 7.9, .24], [1.05, 7.9, .24]] },
  { name: 'The bridge', par: 3, hint: 'Stay on the planks. Water costs a stroke.', polys: [box(-1.7, 0, 1.7, 11)], cup: [.5, 9.8], h: (x, z) => .24 * sstep(3, 4, z) * (1 - sstep(7, 8, z)) - (z > 4 && z < 7 && Math.abs(x) > .46 ? .5 : 0), wet: (x, z) => z > 4 && z < 7 && Math.abs(x) > .46 },
  { name: 'The volcano', par: 3, hint: 'The cup is in the crater.', polys: [box(-1.9, 0, 1.9, 9.8)], cup: [0, 7.4], h: (x, z) => { const d = Math.hypot(x, z - 7.4); return .4 * clamp((1.75 - d) / 1.4) - .05 * (1 - sstep(.26, .36, d)); } },
  { name: 'The lighthouse', par: 3, hint: 'Roll it in the door. The faster it goes in, the faster it comes out.', polys: [box(-1.2, 0, 1.2, 6.6), box(2, 3.4, 4.4, 11)], cup: [3.2, 9.5], tunnel: { x: 0, z: 6.35, r: .34, to: [3.2, 3.8] } },
  { name: 'The level crossing', par: 3, hint: 'Two little trains. Don’t get hit.', polys: [box(-1.4, 0, 1.4, 12)], cup: [0, 10.8], move: (t, o) => { for (const [z, v, ph] of [[4.3, 1.15, 0], [7.4, -1.35, 2]]) { const s = 5.4, x = ((t * v + ph) % s + s) % s - s / 2, L = .75; o.segs.push([x - L, z - .17, x + L, z - .17, v, 0], [x - L, z + .17, x + L, z + .17, v, 0], [x - L, z - .17, x - L, z + .17, v, 0], [x + L, z - .17, x + L, z + .17, v, 0]); o.trains.push([x, z, v]); } } }
];
const COLUMN = [-17.5, 0, 16], ROW = [-21.4, -6.3, 9.3];
defs.forEach((d, i) => {
  const r = Math.floor(i / 3), c = r % 2 ? 2 - i % 3 : i % 3, L = { h: flat, segs: [], posts: [], ...d, o: [MINI.x + COLUMN[c] - (d.polys.length > 1 ? 1.6 : d.cup[0] > 3 ? 2 : 0), MINI.z + ROW[r]], tee: [0, .9], mv: { segs: [], trains: [] } }; L.walls = [...L.polys.flatMap(p => p.map((a, k) => [...a, ...p[(k + 1) % p.length]])), ...L.segs];
  // push the ball off walls, posts and anything moving; returns how many things it touched
  L.bounce = (b, dt, still) => { let n = 0; const e = .74 * K('putt', 'lively', 1.18), seg = (s, vx = 0) => { const dx = s[2] - s[0], dz = s[3] - s[1], t = clamp(((b.x - s[0]) * dx + (b.z - s[1]) * dz) / (dx * dx + dz * dz)), nx = b.x - s[0] - dx * t, nz = b.z - s[1] - dz * t, d = Math.hypot(nx, nz); if (d > R0 || d < 1e-6) return; const ux = nx / d, uz = nz / d, v = (b.vx - vx) * ux + b.vz * uz; b.x += ux * (R0 - d); b.z += uz * (R0 - d); if (v < 0) { b.vx -= (1 + e) * v * ux; b.vz -= (1 + e) * v * uz; n++; b.tap = -v; } }; for (const s of L.walls) seg(s); if (!still) for (const s of L.mv.segs) seg(s, s[4]); for (const [x, z, q] of L.posts) { const nx = b.x - x, nz = b.z - z, d = Math.hypot(nx, nz); if (d < q + R0) { const ux = nx / d, uz = nz / d, v = b.vx * ux + b.vz * uz; b.x = x + ux * (q + R0); b.z = z + uz * (q + R0); if (v < 0) { b.vx -= 1.98 * v * ux; b.vz -= 1.98 * v * uz; n++; b.tap = -v; } } } return n; };
  LANES.push(L);
});
export const laneStep = (b, dt) => lane(b, dt);
function lane(b, dt) { // one small step of a mini putt ball
  const L = GF.lane; if (b.tun) { b.tun -= dt; if (b.tun <= 0) { b.tun = null; b.x = L.tunnel.to[0]; b.z = L.tunnel.to[1]; b.vx = 0; b.vz = 1.2 + b.tv * .6; G.sfx('pop'); } return; }
  const e = .03, gx = (L.h(b.x + e, b.z) - L.h(b.x - e, b.z)) / (2 * e), gz = (L.h(b.x, b.z + e) - L.h(b.x, b.z - e)) / (2 * e); if (L.wet?.(b.x, b.z)) { b.wet = true; return; } b.vx -= clamp(gx, -2, 2) * 7 * dt; b.vz -= clamp(gz, -2, 2) * 7 * dt; const v = Math.hypot(b.vx, b.vz), f = FELT * dt; if (v <= f && Math.hypot(gx, gz) * 7 < FELT) { b.vx = b.vz = 0; b.still = true; } else if (v > 0) { b.vx -= b.vx / v * f; b.vz -= b.vz / v * f; }
  const n = Math.ceil(v * dt / .04) || 1; for (let i = 0; i < n; i++) { b.x += b.vx * dt / n; b.z += b.vz * dt / n; L.bounce(b, dt); } for (const [tx, tz, v] of L.mv.trains) if (Math.abs(b.x - tx) < .8 + R0 && Math.abs(b.z - tz) < .19 + R0 && Math.abs(b.x) > 1.1) { const s = b.z < tz ? -1 : 1; b.x = clamp(b.x, -1.3, 1.3); b.z = tz + s * (.18 + R0); b.vx = -Math.sign(b.x) * .9; b.vz = s * 1.1; b.tap = 1; } // shoved against the wall: it pops off the rails
  if (b.tap > .5) { G.sfx('knock'); } b.tap = 0; if (b.still) for (const t of L.mv.trains) if (Math.abs(b.z - t[1]) < .17 + R0) b.still = false; // lying on the rails: the next train will move it
  const T = L.tunnel; if (T && Math.hypot(b.x - T.x, b.z - T.z) < T.r) { b.tun = .8; b.tv = Math.hypot(b.vx, b.vz); b.still = false; G.sfx('whoosh'); return; } const d = Math.hypot(b.x - L.cup[0], b.z - L.cup[1]); if (d < .17) { if (v < K('putt', 'sticky', 4.1, 2.9)) b.sunk = 1; else { b.vx *= .985; b.vz *= .985; } }
}
const mills = [], toys = [];
{ // build it: a paved garden with nine felt lanes
  const B = new Builder(), y = MINI.y, { x: X, z: Z, hx, hz } = MINI; B.box(PAL.pave, X, y - .4, Z, hx * 2, .85, hz * 2); addBox(X, Z, hx, hz, y - 2, y + .02); const TR = [PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum];
  LANES.forEach((L, i) => {
    const [ox, oz] = L.o, felt = i % 2 ? 0x46b277 : 0x3fa66a, trim = TR[i % 5]; for (const p of L.polys) { let a = 1e9, b = 1e9, c = -1e9, d = -1e9; for (const [x, z] of p) { a = Math.min(a, x); b = Math.min(b, z); c = Math.max(c, x); d = Math.max(d, z); } const S = .2, inside = (x, z) => { let k = false; for (let m = 0, n = p.length - 1; m < p.length; n = m++) if (p[m][1] > z !== p[n][1] > z && x < (p[n][0] - p[m][0]) * (z - p[m][1]) / (p[n][1] - p[m][1]) + p[m][0]) k = !k; return k; };
      if (L.h === flat) { const g = new THREE.ShapeGeometry(new THREE.Shape(p.map(q => new THREE.Vector2(q[0], -q[1])))).rotateX(-Math.PI / 2); B.geo(g, felt, ox, y + .1, oz); } else for (let x = a; x < c - 1e-6; x += S) for (let z = b; z < d - 1e-6; z += S) { const x1 = Math.min(x + S, c), z1 = Math.min(z + S, d), H = (u, v) => [ox + u, y + .1 + L.h(u, v), oz + v], sunk = L.wet?.((x + x1) / 2, (z + z1) / 2); if (!sunk) B.quad(H(x, z), H(x, z1), H(x1, z1), H(x1, z), L.name === 'The volcano' && Math.hypot((x + x1) / 2, (z + z1) / 2 - 7.4) < 1.5 ? Math.hypot((x + x1) / 2, (z + z1) / 2 - 7.4) < .5 ? 0xe2683d : 0x9a7466 : L.wet && z > 3 && z < 8 && Math.abs((x + x1) / 2) < .47 ? PAL.wood : felt); } }
    for (const [x0, z0, x1, z1] of L.walls) { const l = Math.hypot(x1 - x0, z1 - z0), a = Math.atan2(x1 - x0, z1 - z0); B.box(trim, ox + (x0 + x1) / 2, y + .14, oz + (z0 + z1) / 2, .13, .3, l + .13, 0, a, 0); }
    for (const [x, z, r] of L.posts) B.cyl(PAL.white, ox + x, y + .3, oz + z, r, .42, 0, 0, 0, 16).cyl(PAL.coral, ox + x, y + .42, oz + z, r + .02, .1, 0, 0, 0, 16).ball(PAL.mustard, ox + x, y + .55, oz + z, r * .6, r * .35, r * .6);
    { const [cx, cz] = L.cup, h = y + .1 + L.h(cx, cz); B.cyl(PAL.ink, ox + cx, h + .006, oz + cz, .15, .012, 0, 0, 0, 16).rod(PAL.white, ox + cx, h, oz + cz, ox + cx, h + 1.35, oz + cz, .017); for (const f of [[0, 1, 2], [0, 2, 1]]) { const T = [[ox + cx, h + 1.35, oz + cz], [ox + cx, h + 1, oz + cz], [ox + cx + .5, h + 1.17, oz + cz]]; B.tri(T[f[0]], T[f[1]], T[f[2]], trim); } }
    B.box(PAL.ink, ox, y + .108, oz + .9, .7, .012, .34); const s = sign(String(i + 1), .8, .8, '#1f4fa3'); put(s, ox - (L.polys[0][1][0] + .7), y + .95, oz + .1, Math.PI); B.rod(PAL.wood, ox - (L.polys[0][1][0] + .7), y, oz + .17, ox - (L.polys[0][1][0] + .7), y + 1.35, oz + .17, .035);
    if (L.name === 'The windmill') { B.box(PAL.cream, ox - .72, y + .75, oz + 6.2, .84, 1.5, 1.2).box(PAL.cream, ox + .72, y + .75, oz + 6.2, .84, 1.5, 1.2).box(PAL.cream, ox, y + 1.05, oz + 6.2, .7, .9, 1.2).cyl(PAL.cream, ox, y + 2.1, oz + 6.2, .95, 1.4, 0, 0, 0, 8, .7).cone(PAL.coral, ox, y + 3.2, oz + 6.2, .85, .9, 8); const m = new Builder(); for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2; m.rod(PAL.wood, 0, 0, 0, sin(a) * 1.95, cos(a) * 1.95, 0, .035).box(PAL.white, sin(a) * 1.2 + cos(a) * .14, cos(a) * 1.2 - sin(a) * .14, .01, .3, 1.35, .03, 0, 0, -a); } m.ball(PAL.coral, 0, 0, -.03, .12); const o = m.mesh(); o.position.set(ox, y + 2.1, oz + 5.36); scene.add(o); mills.push({ o, v: .95 }); }
    if (L.wet) { for (const s of [-1, 1]) B.box(0x3fb0c4, ox + s * 1.08, y + .03, oz + 5.5, 1.2, .06, 2.95).box(0x9ae0e6, ox + s * 1.1, y + .07, oz + 5, .5, .01, .05).box(0x9ae0e6, ox + s * .9, y + .07, oz + 6.2, .4, .01, .05); for (const s of [-1, 1]) for (const z of [4.1, 5.5, 6.9]) B.box(PAL.wood, ox + s * .43, y + .22, oz + z, .06, .3, .06); }
    if (L.tunnel) { B.cyl(PAL.white, ox, y + 1.1, oz + 7.3, .85, 2.2, 0, 0, 0, 14, .8).cyl(PAL.red, ox, y + 2.5, oz + 7.3, .68, .7, 0, 0, 0, 14, .92).cyl(PAL.white, ox, y + 3.1, oz + 7.3, .62, .6, 0, 0, 0, 14, .92).cyl(PAL.dark, ox, y + 3.48, oz + 7.3, .8, .12, 0, 0, 0, 14).cyl(PAL.mustard, ox, y + 3.8, oz + 7.3, .4, .55, 0, 0, 0, 12).cone(PAL.red, ox, y + 4.3, oz + 7.3, .6, .5, 12).cyl(PAL.ink, ox, y + .22, oz + 6.5, .33, .12, Math.PI / 2, 0, 0, 14).rod(PAL.dark, ox + .5, y + .3, oz + 7.3, ox + 3.2, y + .3, oz + 3.3, .17).cyl(PAL.ink, ox + 3.2, y + .26, oz + 3.5, .26, .1, Math.PI / 2, 0, 0, 14); }
    if (L.name === 'The level crossing') { for (const z of [4.3, 7.4]) { for (const d of [-.1, .1]) B.box(PAL.steel, ox, y + .115, oz + z + d, 5.6, .02, .03); for (let k = -9; k <= 9; k++) B.box(PAL.wood, ox + k * .3, y + .106, oz + z, .07, .012, .34); for (const s of [-1, 1]) B.box(PAL.brick, ox + s * 2.4, y + .4, oz + z, .9, .8, .8).box(PAL.ink, ox + s * 1.94, y + .32, oz + z, .04, .5, .42).box(PAL.white, ox + s * 2.4, y + .84, oz + z, 1, .1, .9); } for (let k = 0; k < 2; k++) { const f = k ? -1 : 1, t = new Builder().box(k ? PAL.teal : PAL.coral, f * .42, .2, 0, .55, .22, .24).box(PAL.dark, f * .28, .36, 0, .2, .14, .22).cyl(PAL.ink, f * .56, .37, 0, .045, .14).box(PAL.mustard, f * -.12, .18, 0, .42, .18, .22).box(PAL.cream, f * -.55, .18, 0, .38, .18, .22); for (const q of [-.6, -.4, -.2, 0, .25, .45, .62]) for (const s of [-1, 1]) t.cyl(PAL.ink, f * q, .08, s * .12, .055, .03, Math.PI / 2, 0, 0, 8); const o = t.mesh(); scene.add(o); toys.push({ o, L, k }); } }
  });
  // hedges, planters, a hut and an arch to walk in under
  for (const [a, b, c, d] of [[X, Z - hz - .7, hx * 2 + 1.4, .8], [X - hx + .4, Z, .8, hz * 2], [X + hx - .4, Z, .8, hz * 2]]) B.box(PAL.leaf, a, y + .55, b, c, 1.1, d); for (const s of [-1, 1]) B.box(PAL.leaf, X + s * (hx / 2 + 1.6), y + .55, Z + hz - .4, hx - 3.2, 1.1, .8).cyl(PAL.white, X + s * 2.7, y + 1.7, Z + hz - .3, .2, 3.4); B.box(PAL.coral, X, y + 3.6, Z + hz - .3, 6.6, 1.3, .3); put(sign('MINI PUTT', 6, 1.1, '#d95f45'), X, y + 3.6, Z + hz - .12);
  for (let i = 0; i < 12; i++) { const a = MINI.x + [-25, -9.2, 8.2, 24.6][i % 4], b = MINI.z + [-14, 2, 18][Math.floor(i / 4)]; B.box(PAL.wood, a, y + .22, b, 1.1, .5, 1.1).ball([PAL.leaf2, PAL.leaf][i % 2], a, y + .75, b, .62, .5, .62).ball([PAL.coral, PAL.mustard, PAL.plum][i % 3], a + .3, y + 1.05, b + .2, .13).ball(PAL.white, a - .25, y + 1.05, b - .15, .12); }
  put(B.mesh(matS)); spots.push({ x: X, z: Z + hz + 2.5, y, r: 5, label: 'Play mini putt', go: () => playMini() });
}
let clock = 0;
export function golfTick(dt) { if (GF.on && G.mode !== 'golf' && G.mode !== 'putt') { GF.on = false; GF.view = null; if (GF.kind === 'round') G.target = null; hide(); fig.pack.visible = true; } // started something else from a menu
  if (Math.hypot(P.x - MINI.x, P.z - MINI.z) > 200) return; clock += dt * K('putt', 'slow', .7); for (const L of LANES) if (L.move) { L.mv.segs.length = L.mv.trains.length = 0; L.move(clock, L.mv); } for (const m of mills) m.o.rotation.z = -clock * m.v; for (const t of toys) { const q = t.L.mv.trains[t.k]; if (q) { t.o.position.set(t.L.o[0] + q[0], MINI.y + .1, t.L.o[1] + q[1]); t.o.visible = Math.abs(q[0]) < 2.3; } } }
G.onTeleport = (was => () => { was(); if (GF.on) { GF.on = false; GF.view = null; G.target = null; hide(); wear(null); fig.pack.visible = true; } })(G.onTeleport);
