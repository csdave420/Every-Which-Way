// The train: driving it, stopping at stations, and the crossing gates. From the web game's play.js.
import { THREE, Builder, PAL, clamp, sstep, damp, wrap } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { has, k as K, gain } from './skills.js';
import { G, scene, rider, fig, spots, MODES, save, train, wear, teleport } from './play.js';
const { BASE } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp;

const flats = [[0, 0, 330], [235, 90, 110], [W.LAKE.x, W.LAKE.z, 200], [W.FIELD.x, W.FIELD.z, 110], [0, 235, 170], [800, 120, 100], [500, -470, 110], [-650, -80, 110], [0, 1010, 60], [200, 1010, 60], [-200, 1010, 60], [380, 1000, 40], [-300, 1000, 40], [W.MT.x, W.MT.z, 80]];
const flatD = (x, z) => { let d = Math.hypot(Math.max(Math.abs(x + 900) - 130, 0), Math.max(Math.abs(z) - 380, 0)); for (const f of flats) d = Math.min(d, Math.max(0, Math.hypot(x - f[0], z - f[1]) - f[2])); return d; };
const roadE = (x, z) => BASE + 3 * (sin(x / 300 + 1) + cos(z / 260) + 1.2) * sstep(0, 260, flatD(x, z));
export const rail = new W.Path('rail', [[-160, 235], [0, 235], [160, 235], [420, 260], [650, 330], [770, 330], [800, 230], [800, 120], [800, 0], [800, -160], [775, -330], [690, -440], [600, -470], [500, -470], [380, -470], [150, -445], [-100, -440], [-350, -470], [-540, -440], [-640, -330], [-650, -190], [-650, -80], [-650, 30], [-640, 170], [-560, 260], [-400, 245]], { closed: true, w: 5, step: 3, fine: 1500, elev: roadE });

const SP = 16.6, L = rail.len;
Object.assign(train, { type: 'train', cars: MD.makeTrain(), s: 0, v: 0, notch: 0, doors: 0, open: false, wait: 0, next: 1, on: 0, spec: { name: 'Train' }, x: 0, y: 0, z: 0, yaw: 0, held: 0, dist: 0, hint: 0, served: 0 });
export { train };
train.cars.forEach(c => { c.rotation.order = 'YXZ'; scene.add(c); });
export const stopS = st => st.s + 38;
const ahead = s => ((s - train.s) % L + L) % L;
const limits = (() => { // curve radius decides the speed limit
  const Q = rail.P, n = Q.length, raw = Q.map((_, i) => { const a = Q[(i - 9 + n) % n], b = Q[(i + 9) % n], t = Math.abs(wrap(Math.atan2(b.tx, b.tz) - Math.atan2(a.tx, a.tz))), R = 18 * rail.step / Math.max(t, 1e-4); return R < 85 ? 40 : R < 170 ? 60 : R < 330 ? 80 : 100; });
  let o = raw.map((_, i) => { let m = 100; for (let k = -8; k <= 8; k++) m = Math.min(m, raw[(i + k + n) % n]); return m; });
  for (let r = 0; r < 3; r++) for (let i = 0; i < n; i++) if (o[i] > o[(i - 1 + n) % n]) { let k = 0; while (k < 45 && o[(i + k) % n] >= o[i]) k++; if (k < 45) for (let j = 0; j < k; j++) o[(i + j) % n] = o[(i - 1 + n) % n]; }
  return o;
})();
export const limitAt = s => limits[Math.floor(((s % L) + L) % L / rail.step) % limits.length];
export function nextLimit() { const now = limitAt(train.s); for (let d = 6; d < 420; d += 6) { const l = limitAt(train.s + d); if (l !== now) return { l, d }; } return null; }
export function putTrain(st) { train.s = stopS(W.stations[st]); train.v = 0; train.notch = 0; train.next = (st + 1) % 4; train.open = false; train.served = st; place(train, train.s); follow(); }
function place(T, s) {
  const a = {}, b = {}; T.cars.forEach((c, i) => { const m = s - 8.1 - i * SP; rail.at(m + 5, a); rail.at(m - 5, b); c.position.set((a.x + b.x) / 2, (a.y + b.y) / 2 + .17, (a.z + b.z) / 2); c.rotation.set(-Math.atan2(a.y - b.y, 10), Math.atan2(a.x - b.x, a.z - b.z), 0); if (c.doors) c.doors.forEach(d => { d.position.z = d.z0 + (d.z0 < 0 ? 1 : -1) * (T.doors ?? 0) * 1.05; d.position.x = -1.45 - Math.min((T.doors ?? 0) * 4, 1) * .07; }); });
}
const board = { x: 0, y: BASE + 1, z: 0, r: 7.5, moves: true, label: () => G.locked('train') ? G.tag('train') : save.lic.train ? 'Drive the train' : 'Train: licence test', on: () => train.v < .3 && G.mode === 'foot', go: () => { if (G.locked('train')) return G.onNeed('train'); if (!save.lic.train) return G.askLicence('train'); take(); } };
function follow() { const c = train.cars[0]; train.x = c.position.x; train.y = c.position.y; train.z = c.position.z; train.yaw = c.rotation.y; const d = train.cars[1]; board.x = d.position.x; board.z = d.position.z; board.y = d.position.y + 1; }
export function take(st) { // into the cab
  if (st !== undefined) putTrain(st); G.veh = train; G.mode = 'train'; rider.visible = false; G.cam.yaw = train.yaw; G.cam.free = 0; G.cam.pitch = .2; G.sfx('door'); G.say(`Next stop: ${W.stations[train.next].name}. Watch the speed limit.`);
}
spots.push(board);
MODES.train = dt => {
  const T = train; if (I.hit.use) { if (T.v > .5) { G.say('Stop the train first.'); return; } T.notch = 0; rider.visible = true; G.veh = null; const c = T.cars[0], st = W.stations.find(q => Math.abs(wrap((stopS(q) - T.s) / L * 2 * Math.PI)) * L / (2 * Math.PI) < 40), s = 3.6, x = c.position.x - cos(T.yaw) * s, z = c.position.z + sin(T.yaw) * s; wear(null); teleport(x, z, T.yaw, st ? BASE + 1 : undefined); G.sfx('door'); return; }
  if (I.hit.power || I.hit.up) T.notch = Math.min(4, T.notch + 1); if (I.hit.brakeN || I.hit.down) T.notch = Math.max(-4, T.notch - 1); if (I.hit.horn) G.sfx('horn');
  const st = W.stations[T.next]; let d = stopS(st) - T.s; d = wrap(d / L * 2 * Math.PI) / (2 * Math.PI) * L; T.dist = d; if (d < -K('train', 'marker', 22, 14)) { G.say(`Missed ${st.name}. On to the next one.`); G.onHit(3, 'missed'); T.next = (T.next + 1) % 4; }
  T.ready = T.v < .05 && Math.abs(d) < K('train', 'marker', 20, 12) && !T.open; { const need = T.v * T.v / (2 * 1.55 * K('train', 'brakes', 1.35)); T.hint = has('train', 'guide') && d > 1 && d < 500 && T.v > 1 ? need > d - 3 ? 2 : need > d * .72 ? 1 : 0 : 0; }
  if (I.hit.doors) { if (T.ready) { T.open = true; T.wait = K('train', 'doors', 2.1, 4.2); T.notch = 0; T.served = T.next; const off = Math.abs(d), n = Math.round((5 + Math.floor(Math.random() * 9)) * K('train', 'crowd', 1.5)); gain('train', (off < 2 ? 32 : off < 5 ? 16 : 5) * K('train', 'bonus', 2)); save.stat.riders = (save.stat.riders ?? 0) + n; G.dirty = true; G.big(off < 2 ? 'Perfect stop' : off < 5 ? 'Good stop' : 'Stopped', `${off.toFixed(1)} m from the marker. ${n} people got on.`); G.sfx(off < 5 ? 'win' : 'chime'); T.next = (T.next + 1) % 4; G.onDo('station'); } else if (T.open) { T.wait = .01; } else G.say(T.v > .05 ? 'Stop first.' : 'Line up with the red diamond at the end of the platform.'); }
  if (I.hit.power || I.hit.brakeN) { if (T.notch > 0 && T.open) { T.notch = 0; G.say('Close the doors first.'); } G.sfx('tick'); } if (T.held && !T.warned) { T.warned = 1; G.say('Too fast for this bend. Automatic brakes on.'); G.onHit(4, 'overspeed'); } if (!T.held) T.warned = 0; P.set(T.x, T.y, T.z); G.yaw = T.yaw; G.ground = false; rider.position.copy(P); rider.rotation.set(0, T.yaw, 0); fig.pose('sit', dt);
};
/* crossing gates, which come down as the train gets near */
const gates = W.crossings.map((q, i) => { const ax = i < 2 ? 'x' : 'z', t = [q.x, q.z], along = ax === 'x' ? [0, 1] : [1, 0], arms = []; for (const s of [-1, 1]) { const arm = new Builder(); for (let k = 0; k < 6; k++) arm.box(k % 2 ? PAL.white : PAL.red, k + .5, 0, 0, 1, .22, .16); const a = arm.mesh(), g = new THREE.Group(), dir = [-s * along[0], -s * along[1]], r = [-dir[1], dir[0]]; a.position.y = 1.2; g.add(a); g.position.set(t[0] + along[0] * s * 6 + r[0] * 5.8, roadE(...t), t[1] + along[1] * s * 6 + r[1] * 5.8); g.rotation.y = Math.atan2(-dir[0], -dir[1]) + Math.PI; scene.add(g); arms.push(a); } return { x: q.x, z: q.z, s: rail.nearest(q.x, q.z).s, arms, k: 0 }; });
export function trainTick(dt) {
  const T = train, driving = G.mode === 'train'; let a = T.notch > 0 ? T.notch * .34 * K('train', 'pull', 1.3) * (1 - T.v / 40) : T.notch * .42 * K('train', 'brakes', 1.35); if (T.open) a = -2; if (!driving && T.v > 0) a = -1.2;
  const lim = limitAt(T.s) / 3.6; if (T.v > lim + K('train', 'limit', 11, 6.5)) { T.held = 1; } if (T.held) { a = -2.2; if (T.v < lim) T.held = 0; }
  T.a = damp(T.a ?? 0, T.v > 0 || a > 0 ? a : 0, 4, dt); T.v = Math.max(0, T.v + (a - (T.v > 0 && !(T.notch === 0 && !T.held && has('train', 'cruise')) ? .012 * T.v : 0)) * dt); if (driving) gain('train', T.v * .015 * dt); if (T.v < .06 && T.notch <= 0) T.v = 0; T.s = (T.s + T.v * dt) % L;
  T.doors = damp(T.doors, T.open ? 1 : 0, 4, dt); if (T.wait > 0) { T.wait -= dt; if (T.wait <= 0) { T.open = false; if (driving) { G.say(`Doors closed. Next stop: ${W.stations[T.next].name}`); G.sfx('chime'); } } }
  if (T.v > 0 || T.doors > .001 || !T.set) { T.set = true; place(T, T.s); follow(); }
  for (const c of gates) { const d = ahead(c.s), low = (d < 230 && T.v > .5) || L - d < 72; c.k = damp(c.k, low ? 1 : 0, 2.2, dt); c.arms.forEach(m => { m.rotation.z = (1 - c.k) * 1.35; }); }
}
/* trains other players are driving */
export const others = [];
export function ghosts(list) { // where each of the other drivers is
  list.forEach((p, i) => { others[i] ??= { cars: MD.makeTrain(), on: false }; const T = others[i]; if (!T.on) { T.on = true; T.cars.forEach(c => { c.rotation.order = 'YXZ'; scene.add(c); }); } T.cars.forEach(c => { c.visible = true; }); const s = rail.nearest(p.x, p.z).s + 8.1; T.s = T.s === undefined || Math.abs(wrap((s - T.s) / L * 6.2832)) * L / 6.2832 > 12 ? s : T.s + wrap((s - T.s) / L * 6.2832) * L / 6.2832 * .12; place(T, T.s); });
  for (let i = list.length; i < others.length; i++) if (others[i].on) others[i].cars.forEach(c => { c.visible = false; });
}
putTrain(0); void [V3, clamp];
