// How everything moves: one mode at a time, each with its own update.
import { THREE, Builder, PAL, mat, matDS, cover, clamp, lerp, sstep, damp, dampAngle, wrap, rng } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import * as S from './skills.js';
import { windAt, thermalAt, lean, weather } from './wind.js';
const { save, has, k: K, gain } = S;
const { groundAt, heightAt, surf, collide, inside, SEA, BASE } = W;
const sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3;

export const G = { t: 0, mode: 'foot', p: new V3(-40, BASE, 69), vel: new V3(), yaw: Math.PI, gear: null, veh: null, near: null, target: null, shake: 0, train: null, cam: { yaw: Math.PI, pitch: .22, zoom: 1, free: 0 }, inp: { x: 0, y: 0, b: {}, hit: {} }, say() { }, big() { }, sfx() { }, onHit() { }, onLocked() { return false; }, onRestart() { }, onTeleport() { }, onCatch() { }, under: false, askLicence() { }, dirty: false };
export { save };

/* ---------- riding skill ---------- */
export const GEAR = {
  bike: { name: 'Bicycle', back: 'back wheel', front: 'front wheel', max: 17, acc: 5.8, turn: 2.1, brake: 9, roll: .25, jump: 5, wb: .52, surf: [.6, 1, 1, .45, .35, .4, .45, .75], tilt: .72 },
  quad: { name: 'Roller skates', back: 'heels', front: 'toes', max: 14.2, acc: 5, turn: 2.8, brake: 6, roll: .3, jump: 4.6, wb: .14, surf: [.2, 1, 1, .4, .14, .12, .16, .22], tilt: .26 },
  inline: { name: 'Inline skates', back: 'heel wheels', front: 'toe wheels', max: 15.8, acc: 5.2, turn: 2.5, brake: 6, roll: .16, jump: 5, wb: .16, surf: [.17, 1, 1, .5, .12, .12, .14, .2], tilt: .26 },
  ice: { name: 'Ice skates', back: 'heels', front: 'toe picks', max: 16, acc: 5.4, turn: 2.6, brake: 7, roll: .07, jump: 5.2, wb: .17, surf: [.13, .13, .13, 1, .12, .2, .12, .12], tilt: .24 },
  bmx: { name: 'BMX', max: 15.6, acc: 6.4, turn: 2.7, brake: 9, roll: .25, jump: 5.6, wb: .45, surf: [.65, 1, 1, .45, .45, .45, .5, 1], tilt: .8 },
  skate: { name: 'Skateboard', max: 14.6, acc: 5.2, turn: 2.5, brake: 6, roll: .18, jump: 5.3, wb: .22, surf: [.16, 1, 1, .4, .12, .12, .14, .22], tilt: .42 },
  // these slide: gravity pulls them, and `push` is as fast as you can go on the flat
  ski: { name: 'Skis', slide: true, max: 29, push: 10.2, acc: 5.8, turn: 2.2, brake: 8, roll: .22, jump: 5.4, wb: .55, surf: [.1, .08, .08, .7, .08, 1, .06, .08], tilt: .3 },
  board: { name: 'Snowboard', slide: true, max: 27, push: 10, acc: 5.6, turn: 2.5, brake: 8, roll: .25, jump: 5.7, wb: .5, surf: [.1, .08, .08, .7, .08, 1, .06, .08], tilt: .34 },
  sled: { name: 'Sled', slide: true, max: 26, push: 10, acc: 5.6, turn: 1.7, brake: 5, roll: .16, jump: 4.4, wb: .4, surf: [.2, .1, .1, .9, .1, 1, .06, .12], tilt: .12 }
};
S.hook.dirty = () => { G.dirty = true; };
S.hook.point = id => { const n = S.points(id); if (n < 1) return; G.big(`${S.TREES[id].name}: skill point`, n > 1 ? `You have ${n} to spend in the skill tree.` : 'Spend it in the skill tree.'); G.sfx('win'); };

/* ---------- actors ---------- */
export const scene = new THREE.Scene();
export const fig = MD.makeFigure(), bike = MD.makeBike(), bmx = MD.makeBMX(), chute = MD.makeChute();
export const RIDE = { bike: bike.g, bmx: bmx.g, skate: MD.makeSkate(), board: MD.makeSnowboard(), sled: MD.makeSled() }; // what's under your feet, by gear
const showRide = g => { for (const k in RIDE) RIDE[k].visible = k === g; };
export const rider = new THREE.Group(), pivot = new THREE.Group(), inner = new THREE.Group();
rider.rotation.order = 'YXZ'; rider.add(pivot); pivot.add(inner); inner.add(fig.g, ...Object.values(RIDE)); rider.add(chute); chute.visible = false; showRide(null); scene.add(rider);

export const SPEC = {
  car: { name: 'Car', max: 44, rev: 9, acc: 8.5, brk: 16, wb: 2.6, st: .6, lat: 11, circ: [-1.25, 1.25], r: 1.02, off: .5, cam: [7.5, 2.7], reach: 3.4, side: 1.9 },
  moto: { name: 'Motorcycle', max: 52, rev: 2, acc: 11, brk: 15, wb: 1.5, st: .55, lat: 12, circ: [-.5, .6], r: .5, off: .55, cam: [5.4, 2.3], reach: 2.6, side: 1.1 },
  truck: { name: 'Truck', max: 27, rev: 4, acc: 3.1, brk: 8.5, wb: 3.9, st: .6, lat: 6, circ: [-1.6, 1.9], r: 1.25, off: .45, cam: [22, 8.5], reach: 4.4, side: 2.3 }
};
export const FLY = {
  plane: { name: 'Plane', T: 8.6, D: .0021, Vs: 23, rot: 27, bank: 1.05, cam: [14, 4.2], reach: 6.5, trim: 0 },
  glider: { name: 'Glider', T: 0, D: .00066, Vs: 15, rot: 17, bank: .95, cam: [13, 3.6], reach: 6.5, trim: 25 }
};
export const NEED = { car: 'car', moto: 'moto', truck: 'truck', train: 'train', plane: 'plane', boat: 'boat', sail: 'boat', sub: 'sub' };
export const vehicles = [];
export const WATER = {}; // boats and submarines register here
export function addV(type, obj, x, z, yaw, y) { const v = { type, obj, home: { x, z, yaw, y }, spec: SPEC[type] ?? FLY[type] ?? WATER[type] ?? { reach: 3.6, name: 'Hot air balloon', cam: [22, 5] } }; vehicles.push(v); scene.add(obj.g); if (obj.trailer) scene.add(obj.trailer); obj.g.rotation.order = 'YXZ'; reset(v); return v; }
export function put(v, x, z, yaw, y) { Object.assign(v, { x, z, yaw, y: y ?? groundAt(x, z), v: 0, mv: yaw, steer: 0, pitch: 0, roll: 0, vy: 0, air: false, ty: yaw, thr: 0, bank: 0, lean: 0, heat: 0, vx: 0, vz: 0, lostT: 0, spinW: 0, spoil: false, towed: 0 }); v.lastY = v.y; sync(v, 0); }
export function reset(v) { put(v, v.home.x, v.home.z, v.home.yaw, v.home.y); }
addV('car', MD.makeCar(PAL.coral), -18, 58, 0); addV('moto', MD.makeMoto(), -27, 58, 0); addV('truck', MD.makeTruck(), 262, 52, -Math.PI / 2);
addV('car', MD.makeCar(PAL.teal), -818, 60, 0); addV('car', MD.makeCar(PAL.mustard), 775, -618, 0); addV('moto', MD.makeMoto(PAL.coral), 984, 322, Math.PI / 2); addV('car', MD.makeCar(PAL.pale), 135, 1000, Math.PI);
addV('plane', MD.makePlane(), -900, 285, Math.PI); addV('plane', MD.makePlane(PAL.teal), -906, 330, Math.PI);
addV('glider', MD.makeGlider(), W.MT.x - 4.5, W.MT.z + 34, 0, W.SUMMIT + .4); addV('glider', MD.makeGlider(PAL.coral), -900, -290, 0);
addV('balloon', MD.makeBalloon(), 905, 318, 0); addV('balloon', MD.makeBalloon(PAL.teal, PAL.cream, PAL.coral), 948, 362, 0); addV('balloon', MD.makeBalloon(PAL.plum, PAL.mustard, PAL.cream), 872, 372, 0);
export const first = t => vehicles.find(v => v.type === t);

function barrel(v) { return v.trick > 0 ? v.side * sstep(0, 1, 1 - v.trick / 1.15) * Math.PI * 2 : 0; }
function sync(v, dt) {
  const o = v.obj, g = o.g; g.position.set(v.x, v.y, v.z);
  if (v.type === 'car' || v.type === 'truck') {
    g.rotation.set(-v.pitch, v.yaw, v.roll); v.spinW += (v.v * dt) / o.r; o.W.forEach(w => { w.m.rotation.x = v.spinW; if (w.front) w.rotation.y = -v.steer; });
    if (o.trailer) { const hx = v.x - sin(v.yaw) * 1.3, hz = v.z - cos(v.yaw) * 1.3, bx = hx - sin(v.ty) * 8, bz = hz - cos(v.ty) * 8, hb = groundAt(bx, bz, v.y + 1); o.trailer.position.set(hx, v.y, hz); o.trailer.rotation.order = 'YXZ'; o.trailer.rotation.set(-Math.atan2(v.y - hb, 8), v.ty, 0); o.trailer.W.forEach(w => { w.rotation.x = v.spinW; }); }
  } else if (v.type === 'moto') { g.rotation.set(-v.pitch, v.yaw, v.lean + (G.veh === v ? 0 : .16)); v.spinW += v.v * dt / o.r; o.wheels.forEach(w => { w.rotation.x = v.spinW; }); o.fork.rotation.y = -v.steer; }
  else if (v.type === 'plane') { g.rotation.set(-v.pitch, v.yaw, v.bank + barrel(v)); o.prop.rotation.z += dt * (v.thr > .02 || v.v > 12 ? 26 + v.thr * 20 : 0); o.disc.visible = v.thr > .1; o.prop.visible = v.thr <= .5; }
  else if (v.type === 'glider') g.rotation.set(-v.pitch, v.yaw, v.bank + barrel(v));
  else if (v.type === 'balloon') { g.rotation.set(0, v.yaw, 0); o.env.rotation.z = -(v.vx ?? 0) * .004; }
  else v.spec.sync?.(v, dt);
}

/* ---------- train ---------- */
const SP = 16.6;
export const train = G.train = { type: 'train', cars: MD.makeTrain(), s: 0, v: 0, notch: 0, doors: 0, open: false, wait: 0, next: 1, on: 0, spec: { name: 'Train', cam: [27, 7] }, riders: 0, x: 0, y: 0, z: 0, yaw: 0, held: 0 };
train.cars.forEach(c => { c.rotation.order = 'YXZ'; scene.add(c); });
export const stopS = st => st.s + 38;
const L = W.rail.len, ahead = s => ((s - train.s) % L + L) % L;
const limits = (() => { // curve radius decides the speed limit
  const P = W.rail.P, n = P.length, raw = P.map((_, i) => { const a = P[(i - 9 + n) % n], b = P[(i + 9) % n], t = Math.abs(wrap(Math.atan2(b.tx, b.tz) - Math.atan2(a.tx, a.tz))), R = 18 * W.rail.step / Math.max(t, 1e-4); return R < 85 ? 40 : R < 170 ? 60 : R < 330 ? 80 : 100; });
  let o = raw.map((_, i) => { let m = 100; for (let k = -8; k <= 8; k++) m = Math.min(m, raw[(i + k + n) % n]); return m; });
  for (let r = 0; r < 3; r++) for (let i = 0; i < n; i++) if (o[i] > o[(i - 1 + n) % n]) { let k = 0; while (k < 45 && o[(i + k) % n] >= o[i]) k++; if (k < 45) for (let j = 0; j < k; j++) o[(i + j) % n] = o[(i - 1 + n) % n]; }
  return o;
})();
export const limitAt = s => limits[Math.floor(((s % L) + L) % L / W.rail.step) % limits.length];
export function nextLimit() { const now = limitAt(train.s); for (let d = 6; d < 420; d += 6) { const l = limitAt(train.s + d); if (l !== now) return { l, d }; } return null; }
export function putTrain(st) { train.s = stopS(W.stations[st]); train.v = 0; train.notch = 0; train.next = (st + 1) % 4; train.open = false; train.served = st; syncTrain(); }
function syncTrain() {
  const a = {}, b = {}; train.cars.forEach((c, i) => { const m = train.s - 8.1 - i * SP; W.rail.at(m + 5, a); W.rail.at(m - 5, b); c.position.set((a.x + b.x) / 2, (a.y + b.y) / 2 + .17, (a.z + b.z) / 2); c.rotation.set(-Math.atan2(a.y - b.y, 10), Math.atan2(a.x - b.x, a.z - b.z), 0); if (c.doors) c.doors.forEach(d => { d.position.z = d.z0 + (d.z0 < 0 ? 1 : -1) * train.doors * 1.05; d.position.x = -1.45 - Math.min(train.doors * 4, 1) * .07; }); });
  const c = train.cars[0]; train.x = c.position.x; train.y = c.position.y; train.z = c.position.z; train.yaw = c.rotation.y;
}
function trainUpdate(dt) {
  const T = train, driving = G.mode === 'train';
  let a = T.notch > 0 ? T.notch * .34 * K('train', 'pull', 1.3) * (1 - T.v / 40) : T.notch * .42 * K('train', 'brakes', 1.35); if (T.open) a = -2; if (!driving && T.v > 0) a = -1.2;
  const lim = limitAt(T.s) / 3.6; if (T.v > lim + K('train', 'limit', 11, 6.5)) { T.held = 1; } if (T.held) { a = -2.2; if (T.v < lim) T.held = 0; }
  T.a = damp(T.a ?? 0, T.v > 0 || a > 0 ? a : 0, 4, dt); T.v = Math.max(0, T.v + (a - (T.v > 0 && !(T.notch === 0 && !T.held && has('train', 'cruise')) ? .012 * T.v : 0)) * dt); if (driving) gain('train', T.v * .015 * dt); if (T.v < .06 && T.notch <= 0) T.v = 0; T.s = (T.s + T.v * dt) % L;
  T.doors = damp(T.doors, T.open ? 1 : 0, 4, dt); if (T.wait > 0) { T.wait -= dt; if (T.wait <= 0) { T.open = false; G.say(`Doors closed. Next stop: ${W.stations[T.next].name}`); G.sfx('chime'); } }
  syncTrain();
  for (const c of W.crossings) { const d = ahead(c.s), low = (d < 230 && T.v > .5) || L - d < 72; c.k = damp(c.k, low ? 1 : 0, 2.2, dt); c.low = low; c.arms.forEach(m => { m.rotation.z = (1 - c.k) * 1.35; }); }
}
putTrain(0);

/* ---------- traffic and townspeople ---------- */
const R = rng(5), blockLoop = (cx, cz, h, rad) => { const P = [], c = [[h, -h, -1], [h, h, 0], [-h, h, 1], [-h, -h, 2]]; for (const [x, z, q] of c) for (let i = 0; i <= 3; i++) { const a = (q + i / 3) * Math.PI / 2; P.push([cx + x - Math.sign(x) * rad + cos(a) * rad, cz + z - Math.sign(z) * rad + sin(a) * rad]); } return new W.ring.constructor('loop', P, { closed: true, step: 3 }); };
export const traffic = [], racers = []; // racers: rivals in cars and on motorcycles, from street.js
for (let i = 0; i < 12; i++) traffic.push({ path: W.ring, dir: i % 2 ? 1 : -1, s: i * W.ring.len / 12, off: 2.8, top: 11 + R() * 4 });
for (const [i, j] of [[0, 0], [1, 0], [2, 1], [3, 0], [0, 2], [1, 2], [3, 3], [2, 3], [0, 3], [1, 1]]) traffic.push({ path: blockLoop(-120 + i * 80, -120 + j * 80, 37.5, 7), dir: 1, s: R() * 200, off: 0, top: 6.5 + R() * 2 });
traffic.forEach(c => { c.v = c.top; c.stop = 0; c.x = c.z = c.y = c.yaw = 0; });
const carI = new THREE.InstancedMesh(MD.carGeo(), mat, traffic.length); carI.castShadow = true; carI.frustumCulled = false; scene.add(carI);
export const peds = []; for (let i = 0; i < 26; i++) { const b = [[1, 2], [1, 1], [2, 2], [2, 1], [0, 2], [3, 1], [1, 3], [2, 0]][i % 8]; peds.push({ path: blockLoop(-120 + b[0] * 80, -120 + b[1] * 80, 34.2, 3), dir: R() > .5 ? 1 : -1, s: R() * 260, v: 1 + R() * .7, dodge: 0, cx: -120 + b[0] * 80, cz: -120 + b[1] * 80 }); }
export const waiting = W.stations.flatMap((st, i) => Array.from({ length: 7 }, (_, k) => { const q = st.at(-22 + k * 7 + R() * 3, 6 + R() * 1.4); return { st: i, x: q[0], z: q[1], y: BASE + 1, yaw: st.yaw + Math.PI / 2 + (R() - .5), show: 1 }; }));
const pedI = new THREE.InstancedMesh(MD.pedGeo(), mat, peds.length + waiting.length + 90); pedI.castShadow = true; pedI.frustumCulled = false; scene.add(pedI);
{ const c = new THREE.Color(), T = [PAL.white, PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.cream, PAL.plum]; traffic.forEach((_, i) => carI.setColorAt(i, c.set(T[i % 7]))); for (let i = 0; i < pedI.count; i++) pedI.setColorAt(i, c.set(T[(i * 3 + 1) % 7])); }
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(0, 0, 0, 'YXZ'), _p = new V3(), _s = new V3(1, 1, 1), _o = {};
function trafficUpdate(dt) {
  const ground = 'foot roll drive tumble climb kite'.includes(G.mode);
  traffic.forEach((c, i) => {
    c.path.at(c.s, _o); const tx = _o.tx * c.dir, tz = _o.tz * c.dir; c.x = _o.x - tz * c.off; c.z = _o.z + tx * c.off; c.yaw = Math.atan2(tx, tz);
    let want = c.top; const see = (x, z, w = 1.9) => { const dx = x - c.x, dz = z - c.z, f = dx * tx + dz * tz, l = Math.abs(dx * tz - dz * tx); if (f > 0 && f < 5 + c.v * 1.3 && l < w) want = f < 6.5 ? 0 : Math.min(want, (f - 5.5) * .9); };
    if (ground && Math.abs(G.p.y - BASE) < 12) see(G.p.x, G.p.z); for (const v of vehicles) if (v.spec.circ && Math.abs(v.x - c.x) < 40) see(v.x, v.z);
    for (const d of traffic) if (d !== c && d.path === c.path && d.dir === c.dir) see(d.x, d.z);
    if (c.stop > 0) { c.stop -= dt; want = 0; } c.v = c.v < want ? Math.min(want, c.v + 3 * dt) : Math.max(want, c.v - 9 * dt); c.s += c.v * dt * c.dir;
    c.y = _o.br ? _o.y : groundAt(c.x, c.z, 60) + .05; _m.compose(_p.set(c.x, c.y, c.z), _q.setFromEuler(_e.set(0, c.yaw, 0)), _s); carI.setMatrixAt(i, _m);
  }); carI.instanceMatrix.needsUpdate = true;
  const sp = G.veh ? Math.abs(G.veh.v ?? 0) : G.gear ? Math.abs(roll.v) : 0;
  peds.forEach((c, i) => {
    c.s += c.v * c.dir * dt; c.path.at(c.s, _o); const near = ground && sp > 2.5 && Math.hypot(G.p.x - _o.x, G.p.z - _o.z) < 4 + sp * .5; c.dodge = damp(c.dodge, near ? 1 : 0, near ? 6 : 1, dt); const k = c.dodge * .09, x = c.x = lerp(_o.x, c.cx, k), z = c.z = lerp(_o.z, c.cz, k);
    _m.compose(_p.set(x, BASE + .06 + Math.abs(sin(c.s * 3.2)) * .06 + c.dodge * .12, z), _q.setFromEuler(_e.set(0, Math.atan2(_o.tx * c.dir, _o.tz * c.dir), sin(c.s * 3.2) * .06)), _s); pedI.setMatrixAt(i, _m);
  });
  waiting.forEach((w, i) => { const gone = train.served === w.st && train.open; w.show = damp(w.show, gone ? 0 : 1, gone ? 1.6 : .06, dt); const k = Math.max(w.show, .001); _m.compose(_p.set(w.x, w.y, w.z), _q.setFromEuler(_e.set(0, w.yaw, 0)), new V3(k, k, k)); pedI.setMatrixAt(peds.length + i, _m); });
  for (let i = 0; i < 90; i++) { const w = people[i], k = w && !w.hide ? 1 : 0; pedI.setMatrixAt(peds.length + waiting.length + i, _m.compose(_p.set(w?.x ?? 0, w?.y ?? -50, w?.z ?? 0), _q.setFromEuler(_e.set(0, w?.yaw ?? 0, 0)), new V3(k, k, k))); }
  pedI.instanceMatrix.needsUpdate = true;
}
// cars are solid: push p clear of them and report the closing direction
const bump = { on: false, x: 0, z: 0, car: null };
export function hitCars(p, r, self) {
  bump.on = false; const test = (c, off, cr) => { const dx = p.x - c.x - sin(c.yaw) * off, dz = p.z - c.z - cos(c.yaw) * off, d = Math.hypot(dx, dz), m = r + cr; if (d < m && d > 1e-3) { p.x += dx / d * (m - d); p.z += dz / d * (m - d); bump.on = true; bump.x = dx / d; bump.z = dz / d; bump.car = c; } };
  for (const c of traffic) if (Math.abs(c.x - p.x) < 6 && Math.abs(c.z - p.z) < 6 && Math.abs(c.y - p.y) < 2) { test(c, 1.1, 1); test(c, -1.1, 1); }
  for (const c of racers) if (!c.hide && Math.abs(c.x - p.x) < 6 && Math.abs(c.z - p.z) < 6 && Math.abs(c.y - p.y) < 2) { if (c.moto) test(c, 0, .75); else { test(c, 1.1, 1); test(c, -1.1, 1); } }
  for (const v of vehicles) { if (v === self || Math.abs(v.x - p.x) > 16 || Math.abs(v.z - p.z) > 16 || Math.abs(v.y - p.y) > 2) continue; if (v.spec.circ) v.spec.circ.forEach(o => test(v, o, v.spec.r * .95)); if (v.type === 'truck') for (const o of [-3, -5, -7, -9]) test({ x: v.x, z: v.z, yaw: v.ty }, o - 1.3, 1.2); if (v.type === 'plane' || v.type === 'glider') { test(v, 0, .8); test(v, 2, .6); } if (v.type === 'balloon') test(v, 0, 1.15); }
  if (Math.abs(p.y - train.y) < 3 && Math.hypot(p.x - train.x, p.z - train.z) < 80) for (const c of train.cars) { const y = c.rotation.y, dx = p.x - c.position.x, dz = p.z - c.position.z, f = dx * sin(y) + dz * cos(y), l = dx * cos(y) - dz * sin(y), m = 1.5 + r; if (Math.abs(f) < 8.2 && Math.abs(l) < m) { const s = Math.sign(l) || 1, k = m - Math.abs(l); p.x += cos(y) * s * k; p.z -= sin(y) * s * k; bump.on = true; bump.x = cos(y) * s; bump.z = -sin(y) * s; bump.car = train; } }
  return bump.on ? bump : null;
}

/* ---------- dust and splashes ---------- */
const puffs = [], PN = 90, puffI = new THREE.InstancedMesh(new THREE.IcosahedronGeometry(1, 1), new THREE.MeshToonMaterial({ gradientMap: mat.gradientMap }), PN); puffI.frustumCulled = false; scene.add(puffI);
for (let i = 0; i < PN; i++) { puffs.push({ l: 0 }); puffI.setColorAt(i, new THREE.Color(1, 1, 1)); }
let pi = 0; const pc = new THREE.Color();
export function puff(x, y, z, n = 6, sp = 2, size = .4, col = 0xfff6e6) { for (let i = 0; i < n; i++) { const k = pi++ % PN, a = Math.random() * 6.28, q = puffs[k]; Object.assign(q, { x, y, z, vx: cos(a) * sp * Math.random(), vy: sp * (.3 + Math.random() * .8), vz: sin(a) * sp * Math.random(), l: 1, s: size * (.5 + Math.random()) }); puffI.setColorAt(k, pc.set(col)); } puffI.instanceColor.needsUpdate = true; }
function puffUpdate(dt) { puffs.forEach((q, i) => { if (q.l > 0) { q.l -= dt * 1.5; q.x += q.vx * dt; q.y += q.vy * dt; q.z += q.vz * dt; q.vy -= 3 * dt; } const s = q.l > 0 ? q.s * sin(Math.min(1, q.l) * Math.PI * .5 + (q.l > .8 ? .4 : 0)) : 0; _m.compose(_p.set(q.x ?? 0, q.y ?? -50, q.z ?? 0), _q.identity(), new V3(s, s, s)); puffI.setMatrixAt(i, _m); }); puffI.instanceMatrix.needsUpdate = true; }

/* ---------- modes ---------- */
export const roll = { v: 0, vy: 0, vg: 0, air: false, spin: 0, sv: 0, bal: 0, lift: 0, a: 0, av: 0, balT: 0, lean: 0, pitch: 0, lastY: 0, airT: 0, hint: 0, tk: null, grab: null, grind: null, vert: 0, prone: false, carve: false };
const face = (y = G.yaw) => [sin(y), cos(y)], P = G.p, I = G.inp;
const showRider = v => { rider.visible = v; };
const upright = () => { pivot.rotation.set(0, 0, 0); pivot.position.set(0, 0, 0); inner.position.set(0, 0, 0); fig.g.rotation.y = 0; fig.g.position.set(0, 0, 0); };
export function wear(g) { // null = walk
  if (g && G.locked?.(g)) return G.onNeed?.(g);
  if (g && save.opt.ride !== g) { save.opt.ride = g; G.dirty = true; } // what F gets back out
  G.gear = g; fig.gear(g ?? ''); showRide(g); fig.helmet.visible = !!g; upright(); CB.list = []; CB.pts = 0; Object.assign(roll, { v: 0, vy: 0, vg: 0, air: false, spin: 0, sv: 0, bal: 0, lift: 0, balT: 0, tk: null, grab: null, grind: null, vert: 0, prone: false, carve: false, side: 1, table: 0 }); G.mode = g ? 'roll' : 'foot'; G.veh = null; G.vel.set(0, 0, 0); showRider(true); chute.visible = false; rider.rotation.set(0, G.yaw, 0); if (g) { G.sfx('pop'); G.cam.free = 0; }
}
export function teleport(x, z, yaw = G.yaw, y) { if (G.veh) leave(); if (G.mode !== 'roll' && !LIGHT.has(G.mode)) wear(null); G.onTeleport(); G.ground = true; P.set(x, y ?? groundAt(x, z), z); G.yaw = yaw; G.cam.yaw = yaw; G.vel.set(0, 0, 0); roll.v = 0; roll.air = false; G.jumpTop = 0; G.under = false; }
export function leave() { const v = G.veh; if (v?.type === 'train') train.notch = Math.min(train.notch, 0); G.veh = null; fig.helmet.visible = false; }

export const LIGHT = new Set(), people = []; // modes from sky.js that share walking, and extra townspeople
export function foot(dt, o = null) { // o: carrying something that changes how you walk {v speed, j jump, g gravity, light}
  const [fx, fz] = face(G.cam.yaw), m0 = Math.hypot(I.x, I.y), m = Math.min(1, m0), wq = 1 / Math.max(1, m0), wx = (fx * I.y - fz * I.x) * wq, wz = (fz * I.y + fx * I.x) * wq;
  const g = groundAt(P.x, P.z, P.y), lvl = G.waterAt?.(P.x, P.z) ?? SEA, wade = P.y < lvl ? clamp((lvl - g) / 1.2) : 0, swim = lvl - g > 1.2 && P.y < lvl - .6 && G.mode !== 'dive', dash = !o && !swim && I.b.sprint && m > .4 && !C.out && C.sta > 0 && wade < .5, sp = (swim ? 3 : o ? m > .85 ? o.light ? 6.2 : 5 : m * 4 : dash ? 6.4 : m * 3.6) * (o?.v ?? 1) * (G.legs ?? 1) * (1 - wade * .55), k = G.ground ? 12 : 3; if (swim && !o && G.toSwim) return G.toSwim(lvl);
  if (!swim && G.locked?.('swim') && m > .05 && G.ground && G.mode !== 'dive' && !o?.light) { const ax = P.x + wx / m * .9, az = P.z + wz / m * .9; if ((G.waterAt?.(ax, az) ?? SEA) - groundAt(ax, az, P.y) > 1.05 && P.y < lvl + .3) { G.vel.x = G.vel.z = 0; if (G.t - (G.wet ?? -99) > 20) { G.wet = G.t; G.say('That’s too deep. You can’t swim yet, but lessons are cheap in the shop.'); } return void (fig.pose('walk', dt, { amp: .05, rate: 3 }), rider.position.copy(P), rider.rotation.set(0, G.yaw = dampAngle(G.yaw, Math.atan2(wx, wz), 11, dt), 0)); } }
  G.dash = dash && G.ground && Math.hypot(G.vel.x, G.vel.z) > 3; if (G.dash) { C.rest = 0; C.sta -= 5 * dt; if (C.sta <= 0) { C.sta = 0; C.out = true; G.say(G.puffs ? 'Out of breath.' : 'Out of breath. Walk for a moment to get it back.'); G.puffs = 1; G.sfx('bad'); } }
  if (wade > .1 && G.ground && Math.random() < dt * 5 * Math.hypot(G.vel.x, G.vel.z)) puff(P.x, lvl, P.z, 1, 1.1 + wade, .1, 0xd8f4f5);
  G.vel.x = damp(G.vel.x, m > .05 ? wx / m * sp : 0, k, dt); G.vel.z = damp(G.vel.z, m > .05 ? wz / m * sp : 0, k, dt); if (m > .05) G.yaw = dampAngle(G.yaw, Math.atan2(wx, wz), 11, dt);
  if (G.ground && !swim) { const h2 = groundAt(P.x + G.vel.x * .12, P.z + G.vel.z * .12, P.y), v = Math.hypot(G.vel.x, G.vel.z); if (v > .5 && (h2 - g) / (v * .12) > 1.05) { G.vel.x *= .2; G.vel.z *= .2; C.steep = true; if (!o && canGrip() && (C.press += dt) > .1) return grab(null); } }
  P.x += G.vel.x * dt; P.z += G.vel.z * dt; const w = collide(P, .36, P.y);
  if (w && m > .3 && !swim && w.o.t !== 2 && w.o.y1 > P.y + .85 && -(w.x * wx + w.z * wz) / m > .6 && !o && canGrip()) { C.press += dt; if (C.press > (G.ground ? .16 : .02)) return grab(w.o, w.x, w.z); }
  else if (!w && !C.steep) C.press = 0; C.steep = false;
  const c = hitCars(P, .36); if (c && ((c.car === train ? train.v : c.car.v ?? 0) > 3)) { if (c.car.stop !== undefined) c.car.stop = 2.5; return tumble(c.x * 5, 3, c.z * 5, 'Mind the traffic.', 10 + Math.abs(c.car === train ? train.v : c.car.v ?? 0) * 1.4); }
  if (swim && o) { wear(null); fig.pack.visible = true; G.say('That doesn’t swim. It’s back in your bag.'); return; }
  if (swim) { P.y = damp(P.y, SEA - 1.15 + sin(G.t * 2) * .05, 6, dt); G.vel.y = 0; G.ground = false; }
  else {
    if (G.ground && I.hit.jump) { G.vel.y = 7.4 * (o?.j ?? 1); G.ground = false; G.sfx('hop'); }
    const h = groundAt(P.x, P.z, P.y); G.vel.y -= 21 * (G.vel.y < 0 || !o ? o?.g ?? 1 : 1) * dt; P.y += G.vel.y * dt;
    if (P.y <= h || (G.ground && P.y - h < .55 && G.vel.y <= 0)) { const vy = G.vel.y; P.y = h; if (!G.ground && vy < -5) { puff(P.x, h, P.z, 5, 1.4, .22); G.sfx('land'); } G.ground = true; G.vel.y = 0; if (vy < -17) return tumble(G.vel.x, 2, G.vel.z, 'That was a long way down.', 16 + (-17 - vy) * 4); if (vy < -13.5) G.onHurt?.((-13.5 - vy) * 3); }
    else G.ground = false;
    if (!o?.light && !G.ground && G.vel.y < -8 && P.y - Math.max(h, SEA) > 13) { fig.pack.visible = true; return startFall(); }
  }
  const v = Math.hypot(G.vel.x, G.vel.z); fig.pose(G.ground || swim ? 'walk' : 'jump', dt, { amp: Math.min(v / 7, 1) * .95 + (swim ? .3 : 0), rate: 4 + v * 1.35 }); rider.position.copy(P); rider.rotation.set(0, G.yaw, 0);
}

/* ---------- climbing: any wall, tree or steep ground, for as long as your stamina lasts ---------- */
export const staMax = () => Math.round([30, 60, 110, 190][has('climb', 'sta1') + has('climb', 'sta2') + has('climb', 'sta3')] * (G.lungs ?? 1)) + (G.pep > 0 ? 15 : 0); // a beginner gets about 13 m up: trees and low roofs, but not the tower's first ledge
export const C = G.climb = { o: null, nx: 0, nz: 0, sta: 30, out: false, press: 0, leap: 0, rest: 0, r: .4 };
C.sta = staMax();
const canGrip = () => !C.out && C.sta > 5 && !cantClimb(); let asked = -99, times = 0;
function cantClimb() { if (!G.locked?.('climb')) return false; if (G.t - asked > 30 && times < 4) { asked = G.t; times++; G.say('You can’t climb yet. Lessons are in the shop: tap Work, then Shop.'); } return true; }
function grab(o, nx, nz) { C.o = o; C.press = C.leap = 0; C.gasp = has('climb', 'gasp'); C.low = G.ground; G.mode = 'climb'; G.vel.set(0, 0, 0); G.ground = false; if (o) { C.nx = nx; C.nz = nz; C.r = o.t === 1 ? Math.hypot(P.x - o.x, P.z - o.z) : 0; } if (!C.told) { C.told = 1; G.say('Climbing. Watch your stamina: rest on a ledge before it runs out.'); } }
function letGo(push, vy = 0) { const [fx, fz] = face(); G.mode = 'foot'; G.vel.set(-fx * push, vy, -fz * push); G.ground = false; C.press = -.45; pivot.rotation.set(0, 0, 0); }
// how wide a tree is at a given height, so you climb around the leaves instead of through them
function girth(o, y) { if (o.tree === undefined) return o.r; const f = (y + .9 - o.base) / o.s; return Math.max(o.r, o.s * (o.tree ? (f > 1.4 ? (7.75 - f) * .27 : 0) : Math.abs(f - 4.3) < 2 ? Math.sqrt(4.2 - (f - 4.3) ** 2) * .92 : 0)); }
function climbing(dt) {
  const mv = Math.min(1, Math.hypot(I.x, I.y)), y0 = P.y; C.sta -= dt * (mv > .1 ? 4.3 * K('climb', 'light', .75) : K('climb', 'hold', 0, 1.8));
  if (I.hit.jump) { if (I.y < -.3) { G.sfx('hop'); return letGo(5, 4.5); } if (C.leap <= 0 && C.sta > 10) { C.sta -= 9; C.leap = K('climb', 'leap', .51, .34); G.sfx('hop'); } }
  if (I.hit.use) return letGo(1.6); if (C.sta <= 0 && C.gasp) { C.gasp = false; C.sta = 15; G.say('Last gasp. Get to a ledge.'); G.sfx('hop'); } if (C.sta <= 0) { C.sta = 0; C.out = true; G.say('Out of stamina.'); G.sfx('bad'); return letGo(1.6); }
  const v = I.y * 1.9 * (G.arms ?? 1) * K('climb', 'fast', 1.3) + (C.leap > 0 ? 5.4 : 0); C.leap -= dt; let tilt = 0;
  if (!C.o) { // steep ground
    const e = 1.2, gx = (heightAt(P.x + e, P.z) - heightAt(P.x - e, P.z)) / (2 * e), gz = (heightAt(P.x, P.z + e) - heightAt(P.x, P.z - e)) / (2 * e), k = Math.hypot(gx, gz);
    if (k < .82) { G.mode = 'foot'; G.ground = true; P.y = groundAt(P.x, P.z, P.y + .5); return; } const ux = gx / k, uz = gz / k, flat = 1 / Math.hypot(1, k); G.yaw = dampAngle(G.yaw, Math.atan2(ux, uz), 9, dt);
    P.x += (ux * v * flat - uz * I.x * 1.5) * dt; P.z += (uz * v * flat + ux * I.x * 1.5) * dt; collide(P, .36, P.y); P.y = heightAt(P.x, P.z); tilt = (Math.PI / 2 - Math.atan(k)) * .85; if (P.y < SEA - .9) { G.mode = 'foot'; return; }
  } else {
    const o = C.o; G.yaw = dampAngle(G.yaw, Math.atan2(-C.nx, -C.nz), 14, dt); const rx = C.nz, rz = -C.nx; P.x += rx * I.x * 1.6 * dt; P.z += rz * I.x * 1.6 * dt; P.y += v * dt; // right-hand side while facing the wall
    if (o.t === 1) { const dx = P.x - o.x, dz = P.z - o.z, d = Math.hypot(dx, dz) || 1; C.nx = dx / d; C.nz = dz / d; C.r = damp(C.r, girth(o, P.y) + .34, 9, dt); P.x = o.x + C.nx * C.r; P.z = o.z + C.nz * C.r; }
    else {
      const dx = P.x - o.x, dz = P.z - o.z; let lx = dx * o.c - dz * o.s, lz = dx * o.s + dz * o.c, nx = C.nx * o.c - C.nz * o.s, nz = C.nx * o.s + C.nz * o.c; const g = .36;
      if (Math.abs(nx) > Math.abs(nz)) { const s = Math.sign(nx); nx = s; nz = 0; lx = damp(lx, s * (o.hx + g), 16, dt); if (Math.abs(lz) > o.hz + .05) { nz = Math.sign(lz); nx = 0; lz = nz * (o.hz + g); lx = s * (o.hx - .02); } } else { const s = Math.sign(nz); nz = s; nx = 0; lz = damp(lz, s * (o.hz + g), 16, dt); if (Math.abs(lx) > o.hx + .05) { nx = Math.sign(lx); nz = 0; lx = nx * (o.hx + g); lz = s * (o.hz - .02); } }
      P.x = o.x + lx * o.c + lz * o.s; P.z = o.z - lx * o.s + lz * o.c; C.nx = nx * o.c + nz * o.s; C.nz = -nx * o.s + nz * o.c;
      const q = v > 0 && W.wallAt(P.x, P.z, P.y + 1.5, o); if (q && q.y1 > P.y + 1.5) C.o = q; // a ledge or a wider wall above: carry on up that one
    }
    if (P.y >= C.o.y1 - .25) { const t = C.o, k = t.t === 1 ? C.r : .8; P.x -= C.nx * k; P.z -= C.nz * k; P.y = t.y1; G.mode = 'foot'; G.ground = true; G.vel.set(-C.nx * 1.5, 0, -C.nz * 1.5); G.sfx('land'); C.o = null; climbed(P.y - y0); return; }
    const h = groundAt(P.x, P.z, P.y); if (P.y <= h) { P.y = h; if (I.y < -.1) { G.mode = 'foot'; G.ground = true; return; } }
  }
  climbed(P.y - y0); fig.pose('climb', dt, { amp: clamp(mv + (C.leap > 0 ? 1 : 0)), rate: C.leap > 0 ? 16 : 7 }); rider.position.copy(P); if (!C.o) { rider.position.y += .32; rider.position.x -= sin(G.yaw) * .38; rider.position.z -= cos(G.yaw) * .38; } rider.rotation.set(damp(rider.rotation.x, tilt, 9, dt), G.yaw, 0);
}
function climbed(d) { if (d <= 0) return; save.stat.climb += d; gain('climb', d); }
function recover(dt) { if (G.mode === 'climb') { C.rest = 0; return; } if (G.mode === 'foot' && !G.ground) return; C.rest += dt; if (C.rest > .35) C.sta = Math.min(staMax(), C.sta + staMax() / 5 * K('climb', 'wind', 2) * dt); if (C.out && C.sta > staMax() * .35) C.out = false; }

/* ---------- trick mode: grabs, flips, spins and grinds, chained into combos ---------- */
const BOARDGRABS = { '': ['Indy', { hand: 1, x: -.75, z: -.1 }], up: ['Nose grab', { hand: 0, x: -.35, z: .85 }], down: ['Tail grab', { hand: 1, x: -.35, z: -.85 }], left: ['Method', { hand: 0, x: .35, z: .3 }], right: ['Mute', { hand: 0, x: -.8, z: .1 }] };
export const TRICKS = { // a: held in the air, b and c: tapped, each with a version for every way you push the stick [name, moves, seconds, points]; s: with a full rush meter
  bmx: { a: ['No hands', { '': ['No-hander', 'nohand'], up: ['Superman', 'superman'], down: ['No-footer', 'nofoot'], left: ['Tabletop', 'table'], right: ['X-up', 'xup'] }],
    b: ['Tailwhip', { '': ['Tailwhip', { whip: 1 }, .58, 280], up: ['Barspin', { bar: 1 }, .42, 220], down: ['Bar twister', { bar: 2 }, .66, 380], left: ['Double whip', { whip: 2 }, .92, 620], right: ['Whip to bars', { whip: 1, bar: 1 }, .74, 460] }], c: ['Backflip', { '': ['Backflip', { over: -1 }, .9, 420], up: ['Front flip', { over: 1 }, .92, 480], down: ['Backflip whip', { over: -1, whip: 1 }, 1, 760], left: ['Flair', { over: -1, turn: .5 }, .95, 640], right: ['Flip barspin', { over: -1, bar: 1 }, .95, 700] }],
    s: { '': ['Cyclone', { over: -1, whip: 3 }, 1.25, 4200], up: ['Rocket rider', { over: 1, pose: 'superman' }, 1.3, 4600], down: ['Double back bonanza', { over: -2 }, 1.35, 5200], left: ['Helicopter', { whip: 2, turn: 1 }, 1.2, 4000], right: ['Nothing at all', { pose: 'nohand', over: -1, bar: 2 }, 1.3, 4800] }, g: 'Fireworks grind' },
  skate: { a: ['Grab', BOARDGRABS],
    b: ['Kickflip', { '': ['Kickflip', { z: 1 }, .42, 200], left: ['Kickflip', { z: 1 }, .42, 200], right: ['Heelflip', { z: -1 }, .42, 210], up: ['Impossible', { x: 1 }, .52, 320], down: ['Double kickflip', { z: 2 }, .68, 480] }], c: ['Shove-it', { '': ['Pop shove-it', { y: .5 }, .36, 160], left: ['360 flip', { z: 1, y: 1 }, .58, 520], right: ['Varial heelflip', { z: -1, y: -.5 }, .5, 340], up: ['Hardflip', { z: 1, x: .5 }, .54, 440], down: ['360 shove-it', { y: 1 }, .52, 360] }],
    s: { '': ['Whirlwind', { z: 3, y: 2 }, 1.15, 4000], up: ['Sky walker', { z: 2, body: 1, lift: 1 }, 1.2, 4600], down: ['Paper plane', { x: 2, y: 1 }, 1.15, 4200], left: ['Clockwork', { y: 3, body: -1 }, 1.2, 4400], right: ['Magic carpet', { z: -2, y: 1, lift: 1.4 }, 1.2, 5000] }, g: 'Lightning slide' },
  ski: { a: ['Grab', { '': ['Safety', { hand: 1, x: -.7, z: -.2, cross: 0 }], up: ['Japan', { hand: 0, x: -.5, z: -.3, cross: .3 }], down: ['Tail grab', { hand: 1, x: .3, z: -.3, cross: -.2 }], left: ['Mute', { hand: 0, x: -.95, z: -.35, cross: .4 }], right: ['Iron cross', { hand: 1, x: -.95, z: .35, cross: .55 }] }],
    b: ['Backflip', { '': ['Backflip', { over: -1 }, .9, 420], left: ['Corkscrew', { over: -1, turn: 1 }, 1.05, 760], right: ['Corkscrew', { over: -1, turn: -1 }, 1.05, 760], down: ['Double back', { over: -2 }, 1.5, 1200] }], c: ['Front flip', { '': ['Front flip', { over: 1 }, .9, 440], left: ['Misty', { over: 1, turn: .5 }, 1, 700], right: ['Misty', { over: 1, turn: -.5 }, 1, 700], up: ['Double front', { over: 2 }, 1.5, 1250] }],
    s: { '': ['Windmill', { over: -1, turn: 2, off: 1 }, 1.6, 6000], up: ['Sky diver', { over: 1, off: 1, pose: 'superman' }, 1.6, 6500], down: ['Rag doll', { over: -2, off: 1 }, 1.7, 7000], left: ['Propeller', { turn: 3, off: 1 }, 1.6, 6200], right: ['Ta-da', { over: -1, turn: 1, off: 1, pose: 'nohand' }, 1.6, 6400] }, g: 'Blizzard slide' },
  board: { a: ['Grab', BOARDGRABS],
    b: ['Backflip', { '': ['Backflip', { over: -1 }, .9, 420], left: ['Backside rodeo', { over: -1, turn: 1 }, 1.05, 760], right: ['Frontside rodeo', { over: -1, turn: -1 }, 1.05, 760], down: ['Double back', { over: -2 }, 1.5, 1200] }], c: ['Front flip', { '': ['Front flip', { over: 1 }, .9, 440], left: ['Tamedog twist', { over: 1, turn: .5 }, 1, 700], right: ['Tamedog twist', { over: 1, turn: -.5 }, 1, 700], up: ['Double front', { over: 2 }, 1.5, 1250] }],
    s: { '': ['Board juggler', { y: 3, off: 1, lift: 2 }, 1.6, 6000], up: ['Lasso', { y: 4, off: 1, lift: 4, over: 1 }, 1.7, 6800], down: ['Rag doll', { over: -2, off: 1, y: 2 }, 1.7, 7000], left: ['Carousel', { turn: 2, y: -2, off: 1 }, 1.6, 6200], right: ['Coffin nap', { over: -1, z: 2, off: 1, lift: 2 }, 1.6, 6400] }, g: 'Blizzard slide' }
};
const GRINDS = { skate: { '': '50-50', up: 'Nosegrind', down: '5-0', left: 'Boardslide', right: 'Lipslide' }, bmx: { '': 'Double peg', up: 'Toothpick', down: 'Icepick', left: 'Feeble', right: 'Smith' }, slide: { '': '50-50', up: 'Nose slide', down: 'Tail slide', left: 'Boardslide', right: 'Lipslide' } };
export const RUSH = { v: 0, full: 0 }; // fills as you land tricks; full, it lets you do the wild ones
const way = set => set[pressed()] ?? set[''], rush = n => { if (RUSH.full > 0) { RUSH.full = Math.min(24, RUSH.full + n * 6); return; } RUSH.v = Math.min(1, RUSH.v + n); if (RUSH.v >= 1) { RUSH.full = 20; G.big('Rush!', GEAR[G.gear]?.slide ? 'Free boost, and Special in the air.' : 'Tap Special in the air or on a rail.'); G.sfx('win'); } };
G.rushUp = n => { if (RUSH.full <= 0) RUSH.v = Math.min(.97, RUSH.v + n); else RUSH.full = Math.min(24, RUSH.full + n * 6); };
export const footed = () => tricking() ? '' : { skate: 'Kick', bike: 'Pedal', bmx: 'Pedal' }[G.gear] ?? ''; // in ride mode these move with a button, not the stick
export const tricking = () => !!TRICKS[G.gear] && !!save.opt.trick;
export const CB = { list: [], pts: 0, t: 0 }; // the combo so far, and how long until it's banked
const LINK = () => TRICKS[G.gear] && save.opt.trick ? .8 : 1.5, add = (name, pts) => { if (tricking()) pts *= [1, .8, .6, .4, .25][Math.min(4, CB.list.filter(n => n === name).length)]; CB.list.push(name); CB.pts += pts; CB.t = LINK(); G.onTrick?.(name, pts); };
G.addTrick = (name, pts) => add(name, pts);
export const multi = () => tricking() ? CB.list.length : new Set(CB.list).size;
function bank() {
  if (!CB.list.length) return; const n = multi(), total = Math.round(CB.pts * n / 10) * 10, q = G.gear, key = q + 'C', best = save.best[key] ?? 0, names = CB.list.length > 5 ? CB.list.slice(0, 5).join(' + ') + ` + ${CB.list.length - 5} more` : CB.list.join(' + ');
  CB.list = []; CB.pts = 0; if (tricking()) rush(total / (GEAR[q].slide ? 4500 : 7000)); gain(q, Math.min(total / 90, 45)); if (total > best) { save.best[key] = total; G.dirty = true; } const t = `${total.toLocaleString('en-CA')} points`; if (G.running) { /* the run shows its own score */ } else if (n > 2 || total > 1500) G.big(total > best && best ? `${t}, your best` : t, names); else G.say(`${names}: ${t}`); G.sfx('chime'); G.onCombo?.(total);
}
const pressed = () => Math.abs(I.y) > Math.abs(I.x) ? I.y > .4 ? 'up' : I.y < -.4 ? 'down' : '' : I.x > .4 ? 'right' : I.x < -.4 ? 'left' : '';

/* ---------- anything you ride, push or slide ---------- */
const slip = { y: 0 };
function rolling(dt) {
  const r = roll, g = G.tuned?.(G.gear) ?? GEAR[G.gear], q = G.gear, foot = footed(), kicks = foot === 'Kick', pedals = foot === 'Pedal', tr = tricking(), T = TRICKS[q], sl = !!g.slide, master = clamp((has(q, 'steady') ? .6 : 0) + save.xp[q] / 2600); let h = groundAt(P.x, P.z, P.y); const k = surf.k, ramp = surf.ramp ?? (r.air ? null : r.rp); r.rp = surf.ramp; // the ramp you're on, or were on a moment ago
  const mul = has(q, 'rough') && k !== 3 ? Math.max(g.surf[k], q === 'bike' ? .9 : .6) : g.surf[k], drop = () => { r.spine = false; r.bal = 0; r.air = false; r.spin = 0; r.tk = r.grab = r.grind = null; r.vert = 0; r.wall = null; r.mt = r.load = 0; CB.list = []; CB.pts = 0; }, fall = (x, y, z, why) => { if (tr) { RUSH.v = RUSH.full = 0; G.onBail?.(); } if (has(q, 'save') && G.t - (r.saved ?? -99) > 10) { r.saved = G.t; drop(); r.v *= .55; G.say('Saved it.'); G.sfx('land'); return; } drop(); tumble(x, y, z, why, tr ? 3 : 4 + Math.abs(r.v) * 1.1); if (tr) tum.t = .95; }; let [fx, fz] = face();
  if (h < SEA - .7 && P.y < SEA) { wear(null); G.say(sl ? 'That doesn’t float. It’s back in your bag.' : 'Skates and bikes don’t float. Yours is back in your bag.'); puff(P.x, SEA, P.z, 14, 4, .5, 0xd8f4f5); G.sfx('splash'); return; }
  if (CB.list.length && !r.air && !r.grind && !r.bal && (CB.t -= dt) <= 0) bank();
  if (r.grind) grinding(dt, r, q);
  else if (!r.air) {
    if (pedals) { if (I.hit.push) { r.ped = .4; I.hit.push = false; } r.ped = I.b.push ? Math.max(r.ped ?? 0, .1) : Math.max(0, (r.ped ?? 0) - dt); } else r.ped = 0;
    if (foot && I.y > .6 && Math.abs(r.v) < .3 && !I.b.push && (r.khint = (r.khint ?? 0) + dt) > .5) { r.khint = -30; G.say(kicks ? 'Tap Kick to push off. Hold it to keep pushing.' : 'Hold Pedal to ride. The stick steers, and pulling it back brakes.'); }
    if (kicks) { r.kick = Math.max(0, (r.kick ?? 0) - dt); if (I.hit.push) { r.kq = r.kick < .3; I.hit.push = false; } if ((r.kq || I.b.push) && r.kick <= 0 && !r.bal) { r.kick = .55; r.kq = false; G.sfx('kick'); } }
    const hf = groundAt(P.x + fx * .6, P.z + fz * .6, P.y + (sl ? .7 : .2)), hb = groundAt(P.x - fx * .6, P.z - fz * .6, P.y + .2), slope = clamp((hf - hb) / 1.2, -1.3, 1.3), max = Math.max(g.max * K(q, 'top', 1, .82) * mul, q === 'ice' && k !== 3 || sl ? 0 : 8.4); r.slope = slope; r.prone = false;
    const steer = I.x * (r.bal ? .55 : 1), rate = -steer * g.turn * K(q, 'turn', 1.35) * Math.min(1, Math.abs(r.v) / 2.2) / (1 + Math.abs(r.v) * (sl ? .042 : .055)) * Math.sign(r.v || 1);
    let a = 0, f = 0; const low = clamp((7.4 - r.v) / 1.2), hill = !surf.ramp && !r.bal && slope > 0 && slope < .6;
    if (sl) { // gravity does the work: point downhill for speed, turn across the slope or pull back to lose it
      r.prone = q === 'sled' && I.b.front && has(q, 'front') && !r.bal && r.v > 1; const top = g.max * K(q, 'top', 1, .82) * (r.prone ? 1.18 : 1), push = g.push * K(q, 'legs', 1.35), tuck = I.y > .3 && !r.bal, zip = tr && I.b.ts && !r.bal && (RUSH.full > 0 || RUSH.v > 0); r.zip = damp(r.zip ?? 0, zip ? 1 : 0, 6, dt); if (zip) { if (RUSH.full <= 0) RUSH.v = Math.max(0, RUSH.v - dt * .24); if (Math.random() < dt * 40) puff(P.x - fx * .5, P.y + .12, P.z - fz * .5, 1, .9, .085, 0xffd34d); }
      a = -9.8 * slope / Math.hypot(1, slope) * (hill && slope < .32 && I.y > .12 && mul > .5 ? 1 - low : 1); if (I.y > .12 && r.v < push) a += I.y * g.acc * K(q, 'legs', 1.35) * (1 - Math.max(0, r.v) / push) * (mul > .5 ? 1 : .5); if (I.y < -.2) a += r.v > .15 ? -g.brake * -I.y : r.v > -1.2 ? -2 : 0;
      { const T2 = top * (1 + .42 * r.zip); a += r.zip * 7.5 * Math.max(0, 1 - r.v / (T2 * 1.15)); a -= Math.sign(r.v) * r.v * r.v * 3.6 / (T2 * T2) * (tuck || r.prone || r.zip > .5 ? 1 : 1.75); } a -= Math.sign(r.v) * Math.abs(steer * r.v) * .075 * K(q, 'turn', .5); f = (g.roll + (1 - mul) * 7) * K(q, 'glide', .5);
      if (r.v < -2.2) a += (-2.2 - r.v) * 6;
    } else {
      if (r.bal) { a = r.v > 3 ? -r.v * .02 : .8; if (mul < .3) a = -4; }
      else if (kicks && (r.kick ?? 0) > 0) { if (r.kick > .19) a = 8.8 * K(q, 'legs', 1.35) * Math.max(0, 1 - Math.max(0, r.v) / max) * (mul < .3 ? .85 : 1); }
      else if (foot ? r.ped > 0 : I.y > .12) a = (foot ? 1 : I.y) * g.acc * K(q, 'legs', 1.35) * Math.max(0, 1 - Math.max(0, r.v) / max); else if (tr && mul > .5 && I.y > -.3 && G.t - (r.go ?? 0) > .4) a = g.acc * 1.1 * Math.max(0, 1 - Math.max(0, r.v) / (max * .74)) + (r.load ? 1.2 : 0); else if (I.y < -.2) a = r.v > .15 ? -g.brake * -I.y * (k === 3 && q !== 'ice' ? .3 : 1) : r.v > -1.2 ? -2 : 0;
      if (r.v > max) a -= (r.v - max) * 1.6; const go = foot ? r.ped > 0 || r.kick > 0 || I.b.push : kicks ? r.kick > 0 || I.b.push : I.y > .12; if (go && !surf.ramp && !r.bal && r.v > -.5) a *= 1 + low * .9; a -= slope * 8.4 * (hill && go ? 1 - low : 1); f = (g.roll + Math.abs(r.v) * .035) * K(q, 'glide', .5);
    }
    if (Math.abs(r.v) > .5) { const w = windAt(P.x, P.y + 1, P.z, wv); a += (w.x * fx + w.z * fz) * (q === 'bike' || q === 'bmx' ? .085 : .06); } r.v += a * dt; if (Math.abs(r.v) > f * dt) r.v -= Math.sign(r.v) * f * dt; else if (foot ? !(r.ped > 0 || r.kick > .22) : I.y <= .12 && !(tr && !sl && I.y > -.3 && mul > .5)) r.v = 0;
    const novice = clamp(1 - save.xp[q] / 40); G.yaw += (rate + sin(G.t * 4.1) * .22 * novice * clamp(r.v / 4)) * dt; if (Math.abs(r.v) < .6) G.yaw -= I.x * 1.6 * dt; r.lean = damp(r.lean, clamp(-Math.atan(r.v * rate / 9.8), -.7, .7) + sin(G.t * 3.3) * .05 * novice, 9, dt);
    [fx, fz] = face(); const hv = r.v * cos(Math.atan(slope)); P.x += fx * hv * dt; P.z += fz * hv * dt;
    if (sl) { // lean with the hill, throw up snow in hard turns and stops
      const sd = (groundAt(P.x - fz * .5, P.z + fx * .5, P.y + .7) - groundAt(P.x + fz * .5, P.z - fx * .5, P.y + .7)); slip.y = damp(slip.y, -Math.atan(clamp(sd, -1, 1)), 10, dt); r.carve = mul > .5 && r.v > 5 && (Math.abs(I.x) > .55 || I.y < -.3); if (r.carve && Math.random() < dt * 34) puff(P.x + fz * Math.sign(I.x) * -.3, P.y + .05, P.z - fx * Math.sign(I.x) * -.3, 1, 1.3 + r.v * .06, .15, 0xffffff);
      if (mul < .4 && (I.y > .5 || Math.abs(r.v) > 1) && (r.hint -= dt) < 0) { r.hint = 25; G.say(save.opt.snow === 'Never' ? 'You need snow for this. Try the Ski Hill on the map.' : 'You need snow for this. Try the Ski Hill on the map, or wait for winter.'); }
    } else {
      slip.y = 0; if (q === 'ice' && mul < .3 && r.v > .5 && (r.hint -= dt) < 0) { r.hint = 25; G.say('Ice skates need ice. Try the Frozen Lake on the map.'); } else if (mul < .25 && q !== 'ice' && (I.y > .5 || r.kick > 0 || r.ped > 0) && (r.hint -= dt) < 0) { r.hint = 25; G.say(cover.value > .45 && k === 5 ? 'Snow slows small wheels down. Roads and pavement are quicker.' : 'Grass slows small wheels down. Roads and pavement are much quicker.'); }
    }
    // balancing on the back or the front
    if (tr) { if (I.hit.back && has(q, 'back')) r.mt = r.mt === 1 ? 0 : 1; if (I.hit.front && has(q, 'front')) r.mt = r.mt === -1 ? 0 : -1; } const ask = tr ? r.mt ?? 0 : I.b.back && has(q, 'back') ? 1 : I.b.front && has(q, 'front') && q !== 'sled' ? -1 : 0;
    for (const t of ['back', 'front', 'jump']) if (I.hit[t] && !has(q, t)) { I.hit[t] = false; if (G.onLocked(q)) return; }
    if (!r.bal && ask && r.lift < .15) { if (r.v > 2 && mul > .3) { if (!r.told) { r.told = 1; G.say('Keep the needle in the green. Stick forward leans you forward, stick back leans you back.'); } r.bal = ask; r.a = (Math.random() > .5 ? 1 : -1) * .12; r.av = 0; r.balT = 0; } else { r.mt = 0; if (I.hit.back || I.hit.front) G.say('Get some speed up first.'); } }
    if (r.bal) {
      r.balT += dt; const hard = lerp(3.4, 1.5, master) * (1 + Math.min(r.balT * .04, .5)) * (tr ? 1 + Math.min(1.6, CB.list.length * .07) : 1); r.av += (r.a * hard + (sin(G.t * 2.3) + sin(G.t * 3.7 + 1)) * lerp(.75, .3, master) - r.bal * I.y * 5.5) * dt; r.av *= Math.exp(-2.1 * dt); r.a += r.av * dt;
      if (r.balT > 1 && Math.abs(r.a) < .75) gain(q, dt * (Math.abs(r.a) < .35 ? 1.7 : 1) * Math.min(.4 + r.balT / 8, 2));
      const done = why => { r.mt = 0; const t = r.balT; if (tr && t > .35) add(S.nodes(q).find(n => n.id === (r.bal > 0 ? 'back' : 'front')).name, 40 + 60 * t); r.bal = 0; if (t > 2) { const key = q + 'B'; if (t > (save.best[key] ?? 0)) { save.best[key] = +t.toFixed(1); if (!tr) G.say(`Best balance: ${t.toFixed(1)} seconds`); } else if (why && !tr) G.say(why); } };
      if (r.a > 1) { const b = r.bal; done(); return fall(fx * r.v * .7, 3, fz * r.v * .7, b > 0 ? 'Leaned too far back.' : 'Tipped over the front.'); } if (r.a < -1) { done('Dropped back down.'); G.sfx('land'); } else if (!ask) done();
    }
    let pop = 1; if (tr) { if (I.hit.jump) { r.load = .01; I.hit.jump = false; } if (r.load) { r.load += dt; if (!I.b.jump) { pop = .86 + .5 * clamp(r.load / .42); r.load = 0; I.hit.jump = true; } } }
    if (I.hit.jump) { r.air = true; r.mt = 0; r.vy = pop * g.jump * K(q, 'high', 1.35) + (sl ? r.vg * (r.vg > 0 ? .7 : .95) : Math.max(0, r.vg) * .7); if (r.bal && tr && r.balT > .35) add(S.nodes(q).find(n => n.id === (r.bal > 0 ? 'back' : 'front')).name, 40 + 60 * r.balT); r.bal = 0; r.airT = 0; r.spin = 0; save.stat.jumps++; G.sfx('hop'); I.hit.jump = false; }
    h = groundAt(P.x, P.z, P.y); if (!r.air) {
      if (h < P.y - .22 - Math.abs(r.v) * dt * 1.2 || (ramp && r.vg > 1.8 && h - P.y < r.vg * dt * .35)) { // the ground fell away, or a ramp ended
        r.air = true; r.vy = clamp(r.vg, sl ? -18 : -2, sl ? 11 : 9) + (tr && r.load ? sl ? 3.4 : 2.2 : 0) + (tr && sl && r.vg > 1.5 ? 2 : 0); if (tr && (r.bal || r.mt) && r.balT > .35) add(S.nodes(q).find(n => n.id === (r.bal > 0 ? 'back' : 'front')).name, 40 + 60 * r.balT); r.airT = 0; r.bal = r.mt = 0; r.spin = 0; const hold = r.load; r.load = 0;
        if (tr && ramp && ramp.pow > 1.5 && r.vg > 1 && r.v > 2) { // off the lip of a quarter pipe: straight up, turn, and back down the same ramp
          const ry = Math.atan2(ramp.s, ramp.c), d = wrap(G.yaw - ry); if (Math.abs(d) < 1.1) { const lx = (P.x - ramp.x) * ramp.c - (P.z - ramp.z) * ramp.s, lz = ramp.hz - .12, cx = clamp(lx, -ramp.hx + .5, ramp.hx - .5); P.x = ramp.x + cx * ramp.c + lz * ramp.s; P.z = ramp.z - cx * ramp.s + lz * ramp.c; P.y = ramp.y1; r.vy = clamp(r.v * .8 + (hold ? 1.7 : 0), 3, 12); groundAt(ramp.x + cx * ramp.c + (ramp.hz + .9) * ramp.s, ramp.z - cx * ramp.s + (ramp.hz + .9) * ramp.c, ramp.y1 + .2); const over = surf.ramp && surf.ramp !== ramp && surf.ramp.pow > 1.5; if (over) { r.v = 2.9 * 11.5 / (2 * r.vy); r.spine = true; } else { r.vert = 2 * r.vy / 11.5; r.vyaw = wrap(ry + Math.PI - d - G.yaw); r.vx = -ramp.s * 1 / r.vert + ramp.c * sin(d) * r.v * .25; r.vz = -ramp.c * 1 / r.vert - ramp.s * sin(d) * r.v * .25; r.vt = 0; } }
        }
      } else { r.vg = damp(r.vg, clamp((h - r.lastY) / Math.max(dt, .004), sl ? -18 : -14, 14), 22, dt); P.y = h; }
    }
    if (Math.abs(r.v) > 1 && mul > .3 && !r.bal) gain(q, dt * Math.min(Math.abs(r.v), sl ? 22 : 10) * (sl ? .11 : .065) * (r.prone ? 1.6 : 1));
    r.pitch = damp(r.pitch, Math.atan(slope), 12, dt); r.spin = damp(r.spin, 0, 9, dt);
  } else {
    const spins = !T || tr; r.airT += dt; r.vy -= (tr ? sl ? 10.4 : 11.5 : 13) * dt * (r.wall ? 0 : 1); P.y += r.vy * dt; if (r.vert) { P.x += r.vx * dt; P.z += r.vz * dt; r.vt += dt; } else { P.x += fx * r.v * dt; P.z += fz * r.v * dt; }
    r.sv = damp(r.sv, spins && Math.abs(I.x) > .3 && !r.grab ? -I.x * (tr ? sl ? 8.4 : 7.8 : 6.2) : r.grab ? r.sv : 0, r.grab ? .5 : 6, dt); r.spin += r.sv * dt; if (!spins) G.yaw -= I.x * .5 * dt; r.pitch = damp(r.pitch, sl ? Math.atan(r.slope ?? 0) * .7 + clamp(r.vy * .02, -.2, .2) : clamp(r.vy * .05, -.5, .5), 4, dt); r.lean = damp(r.lean, 0, 4, dt); slip.y = damp(slip.y, 0, 3, dt);
    if (tr) {
      if (r.wall) walling(dt, r, q);
      const want = r.wall ? null : I.hit.ts && RUSH.full > 0 ? 's' : I.hit.tb ? 'b' : I.hit.tc ? 'c' : null; if (want && !r.tk) { if (want === 's' || has(q, want === 'b' ? 'flip' : 'loop')) { const [name, mv, sec, pts] = way(want === 's' ? T.s : T[want][1]); r.tk = { name, mv, sec, pts, t: 0, sp: want === 's' }; if (want === 's') { G.sfx('whoosh'); RUSH.full = Math.max(RUSH.full, 6); } else G.sfx('hop'); } else G.say(`${T[want][0]} isn’t learned yet. It’s in the skill tree.`); }
      if (r.tk && (r.tk.t += dt) >= r.tk.sec) { add(r.tk.name, r.tk.pts); if (r.tk.mv.turn) r.spin += r.tk.mv.turn * Math.PI * 2; if (r.tk.sp) { G.onSpecial?.(r.tk.name); save.stat.specials = (save.stat.specials ?? 0) + 1; G.sfx('chime'); } r.tk = null; G.sfx('tick2'); }
      if (I.b.ta && has(q, 'grab')) { if (!r.grab) { const [name, pose] = way(T.a[1]); r.grab = { name, pose, t: 0 }; } r.grab.t += dt; } else { if (I.hit.ta && !has(q, 'grab')) G.say(`${T.a[0]} isn’t learned yet. It’s in the skill tree.`); if (r.grab) { if (r.grab.t > .16) add(r.grab.name, 80 + 170 * r.grab.t); r.grab = null; } }
      if (r.vy < 1.5 && has(q, 'grind') && !r.vert && !r.tk && catchRail(r, fx, fz)) return pose(dt, r, g, q, sl, tr);
    }
    h = groundAt(P.x, P.z, P.y + .3);
    const gs = P.y > h + 2 ? 0 : clamp((groundAt(P.x + fx * .6, P.z + fz * .6, P.y + .7) - groundAt(P.x - fx * .6, P.z - fz * .6, P.y + .7)) / 1.2, -1.2, 1.2); // which way the ground slopes where you're coming down
    if (P.y <= h && r.vy < (r.vert ? 0 : gs * r.v) + 1) {
      const hit = (sl ? gs * r.v : 0) - r.vy, n = Math.round(Math.abs(r.spin) / Math.PI), turns = n * 180, err = Math.abs(wrap(r.spin * 2)) / 2; P.y = h; r.air = false; r.vg = sl ? gs * r.v : 0; r.rp = null; puff(P.x, h, P.z, sl ? 9 : 5, sl ? 2.2 : 1.3, sl ? .34 : .2, sl ? 0xffffff : undefined); G.sfx('land');
      if (r.spine) { r.spine = false; r.v = Math.max(4, -r.vy * .95); r.vg = -2; }
      if (r.vert) { r.reverted = G.t; G.yaw += r.vyaw; [fx, fz] = face(); r.v = Math.max(3, -r.vy * .95); r.vert = 0; r.vg = -2; }
      if (r.tk && r.tk.t < r.tk.sec * .84) return fall(fx * r.v * .6, 3, fz * r.v * .6, `Landed halfway through a ${r.tk.name.toLowerCase()}.`); if (r.tk) { add(r.tk.name, r.tk.pts); r.tk = null; }
      if (sl && tr && hit > 13) { r.v *= Math.max(.62, 1 - (hit - 13) * .03); G.shake = .22; } if (hit > (sl ? tr ? 27 : 15 : tr ? 14 : 12.8) || (turns >= 180 && err > (tr ? 1.2 : 1.05))) return fall(fx * r.v * .6, 3, fz * r.v * .6, turns ? 'Landed sideways.' : 'Hard landing.');
      if (r.grab) { if (r.grab.t > .16) add(r.grab.name, (80 + 170 * r.grab.t) / 2); r.grab = null; G.say('Let go before you land for full points.'); }
      if (tr) { if (n) add(`${turns}`, 100 * Math.pow(n, 1.4)); else if (r.airT > 1.1 && !CB.list.length) add('Big air', 80 * r.airT); if (CB.list.length) CB.t = LINK(); r.airbest = Math.max(r.airbest ?? 0, r.airT); }
      else if (turns >= 180) { G.say(`${turns} spin`); gain(q, 4 * Math.pow(turns / 180, 1.6)); G.sfx('chime'); } else if (r.airT > .9) gain(q, 2); r.spin = wrap(r.spin * 2) / 2;
    } else if (P.y - h > (sl && tr ? 60 : 22) && r.vy < -9) { G.vel.set(fx * r.v, r.vy, fz * r.v); drop(); wear(null); return startFall(); }
  }
  r.lastY = P.y; const w = r.grind ? null : collide(P, q === 'bike' || q === 'bmx' ? .5 : .38, P.y), c = hitCars(P, .45), n = c ?? w;
  if (tr && !sl && r.air && w && !c && !r.vert && !r.tk && !r.grab && r.v > 3.2 && has(q, 'grind') && w.o.t !== 1 && w.o.t !== 2 && w.o.y1 > P.y + 1 && r.airT > .06 && !(r.wallT > G.t)) { const k = -(w.x * fx + w.z * fz); if (k > .05 && k < .86) { const tx = -w.z, tz = w.x, d = Math.sign(tx * fx + tz * fz) || 1; r.wall = r.wall ?? { t: 0, nx: w.x, nz: w.z, d }; G.yaw = Math.atan2(tx * d, tz * d); r.spin = 0; r.vy = Math.max(r.vy * .3, .6); G.sfx('snap'); return void pose(dt, r, g, q, sl, tr); } }
  if (r.wall) { pose(dt, r, g, q, sl, tr); return; }
  if (n) { const into = -(n.x * fx + n.z * fz) * r.v; if (into > 7 || (c && Math.abs(c.car.v ?? 0) > 5)) { if (c?.car.stop !== undefined) c.car.stop = 2.5; return fall(n.x * 4, 3, n.z * 4, 'Ouch.'); } if (into > 0) { r.v *= Math.max(0, 1 - into / Math.max(Math.abs(r.v), .1) * 1.1); if (into > 2) G.sfx('bump'); if (sl && r.v >= 0) { const d = Math.sign(-n.z * fx + n.x * fz) || 1; G.yaw += wrap(Math.atan2(-n.z * d, n.x * d) - G.yaw) * Math.min(1, dt * 7); r.v = Math.max(r.v, 2.5); } } }
  pose(dt, r, g, q, sl, tr);
}
function walling(dt, r, q) { // riding along a wall for a moment; jump to kick off it
  const w = r.wall; w.t += dt; r.vy = 1.4 - 4.2 * w.t; r.sv = 0; r.lean = damp(r.lean, -w.d * 1.15, 14, dt); P.x -= w.nx * dt * .6; P.z -= w.nz * dt * .6; const near = W.inside(P.x - w.nx * .75, P.y + .5, P.z - w.nz * .75), hop = I.hit.tb || I.hit.jump, end = w.t > .95 || !near || hop; if (Math.random() < dt * 24) puff(P.x - w.nx * .3, P.y, P.z - w.nz * .3, 1, .8, .1);
  if (end) { add('Wallride', 180 + 320 * w.t); if (hop) { add('Wall kick', 260); r.vy = 5.6; G.sfx('hop'); I.hit.tb = I.hit.jump = false; } G.yaw = Math.atan2(sin(G.yaw) + w.nx * .55, cos(G.yaw) + w.nz * .55); P.x += w.nx * .2; P.z += w.nz * .2; r.wall = null; r.wallT = G.t + .35; }
}
function catchRail(r, fx, fz) { // drop onto a rail and slide along it
  for (const R of W.rails) {
    const dx = R[3] - R[0], dz = R[5] - R[2], L = Math.hypot(dx, dz), t = ((P.x - R[0]) * dx + (P.z - R[2]) * dz) / (L * L); if (t < -.02 || t > .97) continue; const x = R[0] + dx * t, z = R[2] + dz * t, y = lerp(R[1], R[4], t); if (Math.hypot(P.x - x, P.z - z) > 1.15 || P.y > y + .42 || P.y < y - .6) continue;
    const al = (fx * dx + fz * dz) / L; if (Math.abs(al) < .5 || Math.abs(r.v) < 1.2) continue; const n = Math.round(Math.abs(r.spin) / Math.PI); if (n) add(`${n * 180}`, 100 * Math.pow(n, 1.4)); if (r.grab?.t > .16) add(r.grab.name, 80 + 170 * r.grab.t); r.grab = null;
    r.grind = { R, L, s: t * L, d: Math.sign(al), t: 0, side: Math.abs(wrap(r.spin * 2)) > 1 ? 1 : 0, a: (Math.random() - .5) * .2, av: 0 }; { const set = GRINDS[G.gear] ?? GRINDS.slide, k = pressed(); r.grind.name = r.grind.side && !k ? set.left : set[k]; r.grind.k = k; if (/slide|Smith|Feeble/.test(r.grind.name) && G.gear !== 'bmx') r.grind.side = 1; } r.air = false; G.yaw = Math.atan2(dx * r.grind.d, dz * r.grind.d); r.v = Math.max(3.5, Math.abs(r.v) * (.5 + .5 * Math.abs(al))); G.sfx('snap'); return true;
  } return false;
}
function grinding(dt, r, q) {
  const e = r.grind, R = e.R, sl = (R[4] - R[1]) / e.L * e.d; r.v = Math.max(2.5, r.v - (9.8 * sl + .5) * dt); e.s += e.d * r.v * dt; e.t += dt; const t = clamp(e.s / e.L); P.set(lerp(R[0], R[3], t), lerp(R[1], R[4], t) + .02, lerp(R[2], R[5], t)); r.pitch = damp(r.pitch, Math.atan(sl), 12, dt); r.lean = damp(r.lean, sin(G.t * 7) * .06, 9, dt); r.spin = damp(r.spin, e.side ? Math.PI / 2 * Math.sign(r.spin || 1) : 0, 9, dt); gain(q, dt * 1.6); if (Math.random() < dt * 26) puff(P.x, P.y, P.z, 1, 1.4, .13, 0xffd97a);
  { const hard = lerp(3.1, 1.5, clamp((has(q, 'steady') ? .5 : 0) + save.xp[q] / 2600)) * (1 + Math.min(e.t * .09, 1)) * (1 + Math.min(1.6, CB.list.length * .06)); e.av += (e.a * hard + (sin(G.t * 2.9) + sin(G.t * 4.3 + 2)) * .34 - I.x * -6.2) * dt; e.av *= Math.exp(-2.2 * dt); e.a += e.av * dt; r.lean = damp(r.lean, e.a * .5, 10, dt); if (I.hit.ts && RUSH.full > 0 && !e.sp) { e.sp = 1; e.name = TRICKS[q].g; G.onSpecial?.(e.name); G.sfx('whoosh'); RUSH.full = Math.max(RUSH.full, 6); } }
  e.sc = (e.sp ? 900 : 100) + (e.sp ? 420 : 170) * e.t; if (Math.abs(e.a) > 1) { const [gx, gz] = face(), s = Math.sign(e.a); r.grind = null; r.air = true; CB.list = []; CB.pts = 0; r.v *= .6; RUSH.v = RUSH.full = 0; G.onBail?.(); tumble(gx * r.v - gz * s * -2, 2.5, gz * r.v + gx * s * -2, 'Lost your balance.', 3); tum.t = .95; return; }
  const off = e.s <= 0 || e.s >= e.L, hop = I.hit.jump || I.hit.tb; if (!off && !hop) return; if (e.t > .12) { add(e.name, e.sc); save.stat.ground = (save.stat.ground ?? 0) + r.v * e.t; G.onGrind?.(r.v * e.t); } const [fx, fz] = face(); r.grind = null; r.air = true; r.airT = 0; r.spin = e.side ? 0 : r.spin; r.vy = hop ? (G.tuned?.(q) ?? GEAR[q]).jump * K(q, 'high', 1.35) : sl * r.v + .8; P.x += fx * .2; P.z += fz * .2; if (hop) { I.hit.jump = I.hit.tb = false; G.sfx('hop'); }
}
function pose(dt, r, g, q, sl, tr) {
  if (r.bal) r.dir = r.bal; r.lift = damp(r.lift, r.bal ? 1 : 0, r.bal ? 6 : 10, dt); const tk = r.tk, u = tk ? clamp(tk.t / tk.sec) : 0, mv = tk?.mv, over = !!mv?.over, eased = u * u * (3 - 2 * u);
  const wb = g.wb, d = r.dir ?? 1, mid = over ? .85 : 0; pivot.position.set(0, mid, -d * wb); inner.position.set(0, -mid, d * wb); if (over) { pivot.position.z = inner.position.z = 0; } pivot.rotation.x = over ? mv.over * eased * Math.PI * 2 : r.grind && (r.grind.k === 'up' || r.grind.k === 'down') ? (r.grind.k === 'up' ? .22 : -.24) : -d * r.lift * g.tilt * (1 + r.a * .55); pivot.rotation.y = r.spin + (mv?.turn ?? 0) * eased * Math.PI * 2 + (mv?.body ?? 0) * eased * Math.PI * 2 + (r.vert ? r.vyaw * sstep(.1, .95, r.vt / r.vert) : 0);
  const o = RIDE[q], grab = r.grab?.pose; if (o) { o.rotation.set(0, 0, 0); o.position.x = 0; if (o.y0 === undefined) { o.y0 = o.position.y; o.z0 = o.position.z; } o.position.y = o.y0; o.position.z = o.z0; }
  if (q === 'bike' || q === 'bmx') {
    const b = q === 'bike' ? bike : bmx; b.wheels.forEach(w => { w.rotation.x += r.v * dt / b.r; }); b.fork.rotation.y = damp(b.fork.rotation.y, grab === 'xup' ? 1.5 : -I.x * .45 / (1 + Math.abs(r.v) * .09), 10, dt); if (mv?.bar) b.fork.rotation.y = mv.bar * eased * Math.PI * 2;
    if (mv?.whip) { const an = eased * mv.whip * Math.PI * 2; o.rotation.y = an; o.position.x = -sin(an) * .34; o.position.z = o.z0 + .34 - cos(an) * .34; b.fork.rotation.y = -an + (mv.bar ?? 0) * eased * Math.PI * 2; } if (grab === 'table') { r.table = damp(r.table ?? 0, 1.15, 9, dt); } else r.table = damp(r.table ?? 0, 0, 10, dt); if (q === 'bmx') { o.rotation.z = r.table; o.position.x -= sin(r.table) * .5; o.position.y = o.y0 + (1 - cos(r.table)) * .5; }
    if (mv?.pose) fig.pose(mv.pose, dt, { k: 16 }); else if (grab === 'nohand' || grab === 'superman' || grab === 'nofoot') fig.pose(grab, dt, { k: 16 }); else if (mv?.bar && !mv.whip) fig.pose('nohand', dt, { k: 18 }); else if (mv?.whip) fig.pose('nofoot', dt, { k: 18 }); else fig.pose('bike', dt, { rate: (footed() ? r.ped > 0 : I.y > .1) && !r.air && !r.bal && !r.grind ? r.v * .85 : 0, stand: q === 'bmx' ? r.air ? .4 : 1 : r.air || r.bal ? 1 : 0 });
  } else if (q === 'skate' || q === 'board' || (q === 'sled' && r.bal)) {
    const kicks = q === 'skate' && !save.opt.trick, push = q === 'skate' && !r.air && !r.bal && !r.grind && (kicks ? r.kick > .05 : I.y > .15 && r.v < g.max * .8) ? 1 : 0; r.side = damp(r.side ?? 1, push ? .45 : 1, 8, dt); fig.g.rotation.y = -1.25 * r.side;
    if (mv) { const c = Math.PI * 2 * eased, up = sin(u * Math.PI); o.rotation.set((mv.x ?? 0) * c, (mv.y ?? 0) * c, (mv.z ?? 0) * c); o.position.y = o.y0 + up * (.1 + .32 * (mv.lift ?? 0)); if (mv.off) o.position.x = up * .5; } fig.g.position.y = damp(fig.g.position.y, tk && !over ? .3 : q === 'sled' ? .26 : 0, 16, dt);
    fig.pose('stand', dt, { crouch: grab ? 1 : r.air ? tk ? .75 : .5 : r.grind ? .55 : clamp(Math.abs(r.lean) * .8 + (I.y > .3 && sl ? .55 : 0) + (r.vg < -3 ? .15 : 0)), wob: r.bal ? r.a * .6 : r.lean * .5, push, ph: kicks && push ? Math.PI * (Math.min(1, (.55 - r.kick) / .36) - .5) : undefined, rate: push ? 5.5 : 1, grab: grab || null });
  } else if (q === 'ski') fig.pose('ski', dt, { tuck: r.air ? .45 : I.y > .3 && r.v > 5 ? 1 : 0, stop: I.y < -.2 && !r.air ? 1 : 0, steer: I.x, push: I.y > .1 && r.v < g.push * 1.1 && !r.air ? 1 : 0, rate: 5, grab: grab || null });
  else if (q === 'sled') { fig.g.rotation.y = 0; fig.g.position.y = damp(fig.g.position.y, 0, 12, dt); fig.g.position.z = damp(fig.g.position.z, r.prone ? -.75 : 0, 9, dt); fig.pose(r.prone ? 'belly' : 'sled', dt, { lean: -r.pitch * .3, rate: 1 }); }
  else if (r.air) fig.pose('jump', dt); else if (r.lift > .3) fig.pose('tilt', dt, { dir: r.dir, wob: r.a * .5, k: 9 }); else fig.pose('skate', dt, { amp: I.y > .1 ? 1 : .15, rate: 4.5 + r.v * .15, stop: I.y < -.2 });
  rider.position.copy(P); rider.rotation.set(-r.pitch, G.yaw, r.lean * (sl ? .75 : 1) + slip.y * .85);
}

wear(null);
let tum = { t: 0, back: null };
export function tumble(vx, vy, vz, why, sore = 7) { G.onHurt?.(sore); tum = { t: 1.25, back: G.gear, r: 0 }; G.vel.set(vx, vy, vz); if (why) G.say(why); G.sfx('bump'); G.shake = .35; G.mode = 'tumble'; G.veh = null; showRider(true); showRide(null); chute.visible = false; roll.bal = roll.lift = 0; roll.air = false; upright(); G.onHit(5, 'fall'); G.onCrash?.(); }
function tumbling(dt) {
  tum.t -= dt; tum.r += dt * 9 * clamp(tum.t); G.vel.y -= 16 * dt; P.addScaledVector(G.vel, dt); const h = groundAt(P.x, P.z, P.y + .4); if (P.y < h) { P.y = h; G.vel.y = Math.abs(G.vel.y) > 3 ? -G.vel.y * .25 : 0; } if (P.y - h < .2) { G.vel.x = damp(G.vel.x, 0, 3, dt); G.vel.z = damp(G.vel.z, 0, 3, dt); } collide(P, .4, P.y);
  fig.pose('tumble', dt); rider.position.set(P.x, P.y + .1 * clamp(tum.t), P.z); rider.rotation.set(tum.t > .35 ? tum.r : damp(wrap(rider.rotation.x), 0, 10, dt), G.yaw, 0);
  if (tum.t <= 0) { if (P.y - h > 14) { wear(null); return startFall(); } G.ground = true; wear(tum.back); }
}

/* ---------- falling and the parachute ---------- */
export function startFall(top = P.y) { G.noPack = 0; G.mode = 'fall'; G.veh = null; G.fallTop = top; G.flips = 0; G.flipT = 0; showRider(true); fig.helmet.visible = true; chute.visible = false; G.say('Steer with the stick, then open your parachute.'); }
const agl = () => P.y - Math.max(groundAt(P.x, P.z, P.y), SEA);
function falling(dt) {
  const [fx, fz] = face(G.cam.yaw), v = G.vel, wx = fx * I.y - fz * I.x, wz = fz * I.y + fx * I.x; const tr = 17 * K('chute', 'track', 1.4); gain('chute', dt * .9); const w = windAt(P.x, P.y, P.z, wv); v.x = damp(v.x, wx * tr + w.x, .9, dt); v.z = damp(v.z, wz * tr + w.z, .9, dt); v.y += (-9.8 + (v.y < 0 ? 9.8 * (v.y / K('chute', 'slow', 40, 50)) ** 2 : 0)) * dt; if (I.hit.flip && !(G.flipT > 0)) { G.flipT = .8; G.sfx('hop'); } if (G.flipT > 0) { G.flipT -= dt; if (G.flipT <= 0) { gain('chute', 3); G.flips = (G.flips ?? 0) + 1; G.say(G.flips > 1 ? `${G.flips} flips` : 'Flip'); } } P.addScaledVector(v, dt); collide(P, .5, P.y);
  if (Math.hypot(v.x, v.z) > 2) G.yaw = dampAngle(G.yaw, Math.atan2(v.x, v.z), 3, dt); const h = agl(); fig.pose('fall', dt, { rate: 9 }); rider.position.copy(P); rider.rotation.set(G.flipT > 0 ? (1 - G.flipT / .8) * Math.PI * 2 : 0, G.yaw, I.x * .3); G.shake = Math.max(G.shake, clamp(-v.y / 50) * .05);
  const pack = !G.locked?.('chute'); if (!pack && !G.noPack) { G.noPack = 1; G.say('No parachute! Aim for water.'); }
  if (pack && (I.hit.open || (h < 42 && G.fallTop - (P.y - h) > 90))) { if (!I.hit.open) G.say('Your reserve opened automatically.'); G.mode = 'chute'; chute.visible = true; chute.scale.setScalar(.05); G.cs = Math.hypot(v.x, v.z); G.flare = 1; G.sfx('whoosh'); G.cam.yaw = G.yaw; if (!G.toldWind) { G.toldWind = 1; G.say('The wind carries you too. Turn into it before you land.'); } return; }
  if (h <= 0) { const water = heightAt(P.x, P.z) < SEA - .5; P.y = groundAt(P.x, P.z, P.y); puff(P.x, P.y, P.z, 16, 5, .6, water ? 0xd8f4f5 : undefined); if (water) { G.onHurt?.((-22 - v.y) * 1.6); P.y = SEA - 1; wear(null); G.sfx('splash'); } else tumble(v.x * .4, 5, v.z * .4, v.y < -20 ? 'You bounced. Open the parachute sooner next time.' : 'Rough landing.', clamp((-8 - v.y) * 2.6, 10, 100)); }
}
function chuting(dt) {
  const v = G.vel, f = I.b.flare && G.flare > 0; G.flare = clamp(G.flare + (I.b.flare ? -dt / K('chute', 'flare', 5.1, 3.2) : dt / 3), 0, 1); gain('chute', dt * .4); G.yaw -= I.x * 1.05 * K('chute', 'turn', 1.45) * dt; G.lean = damp(G.lean ?? 0, I.x * .5, 4, dt); G.cs = damp(G.cs, f ? 3.6 : (9 + I.y * 3.5) * K('chute', 'fast', 1.28), f ? 1.6 : 1.4, dt); v.y = damp(v.y, f ? -1.5 : I.b.flare ? -6.5 : (-4.7 - Math.max(0, I.y) * 2.2 - Math.abs(I.x) * 1.1) * K('chute', 'float', .78), 2.4, dt);
  const [fx, fz] = face(), wa = windAt(P.x, P.y, P.z, wv); v.x = fx * G.cs + wa.x; v.z = fz * G.cs + wa.z; P.addScaledVector(v, dt); P.y += wa.up * .7 * dt; chute.scale.setScalar(damp(chute.scale.x, 1, 5, dt)); chute.rotation.x = damp(chute.rotation.x, f ? .3 : 0, 5, dt); fig.pose('chute', dt, { x: I.x, flare: f, rate: 1.7 }); rider.position.copy(P); rider.rotation.set(f ? -.25 : 0, G.yaw, G.lean);
  const w = collide(P, .8, P.y); if (w) { G.yaw = Math.atan2(w.x, w.z); }
  if (agl() <= 0) {
    const water = heightAt(P.x, P.z) < SEA - .5; P.y = groundAt(P.x, P.z, P.y); const down = -v.y; chute.visible = false; G.cam.free = 0;
    if (water) { P.y = SEA - 1; wear(null); G.say('Splashdown. Swim for the shore.'); G.sfx('splash'); return; }
    let t = null; for (const q of W.targets) { const d = Math.hypot(P.x - q.x, P.z - q.z); if (d < q.r * K('chute', 'eye', 1.4)) t = [q, d]; }
    if (t) { const pts = Math.max(10, Math.round((1 - t[1] / (t[0].r * K('chute', 'eye', 1.4))) * 100)), k = 'land ' + t[0].name; G.big(pts > 80 ? 'Bullseye' : 'On target', `${t[0].name}: ${pts} points, ${t[1].toFixed(1)} m from the centre.`); gain('chute', pts * .35); if (pts > (save.best[k] ?? 0)) save.best[k] = pts; G.dirty = true; G.sfx('win'); }
    const fast = Math.hypot(v.x, v.z), tail = v.x * fx + v.z * fz > G.cs + 1.5; if (down > K('chute', 'boots', 9, 6.2)) return tumble(v.x * .6, 1, v.z * .6, 'Landed hot. Hold Flare just before you touch down.', 8 + (down - 6) * 2.5); if (fast > K('chute', 'boots', 17, 13)) return tumble(v.x * .6, 1, v.z * .6, tail ? 'Too fast with the wind behind you. Turn into the wind to land.' : 'Too fast. Flare before you touch down.'); gain('chute', 4); wear(null); G.ground = true; puff(P.x, P.y, P.z, 6, 1.6, .25); G.sfx('land'); if (!t) G.say(down < 2.6 ? 'Soft as a feather.' : 'Down safely. Flare for a softer landing.');
  }
}

/* ---------- car, truck, motorcycle ---------- */
function driving(dt) {
  const v = G.veh, s = v.spec, y = clamp(I.y + (I.b.gas ? 1 : 0) - (I.b.brake ? 1 : 0), -1, 1); groundAt(v.x, v.z, v.y); const k = surf.k, ice = k === 3, T = v.type, off = k === 1 || k === 2 ? 1 : ice ? .8 : Math.min(1, s.off * K(T, 'rough', 1.65)), boosting = (v.boost ?? 0) > 0, max = Math.max(9, s.max * off) * K(T, 'top', 1.14) * (boosting ? G.nitro ? 1.38 : 1.3 : 1), brk = s.brk * K(T, 'brakes', 1.35), grip = ice ? .25 : 1; v.kind = k;
  v.boost = (v.boost ?? 0) - dt; if (I.hit.boost && (G.nitro ? G.nitro.n > 0 && v.boost <= 0 : v.boost < -9 && has(T, 'boost'))) { if (G.nitro) G.nitro.n--; v.boost = G.nitro ? 2.4 : 3; G.sfx('whoosh'); G.shake = .12; } if (boosting) { const w = v.type === 'moto' ? .1 : .5 * (Math.random() < .5 ? 1 : -1); puff(v.x - sin(v.yaw) * 2.1 + cos(v.yaw) * w, v.y + .32, v.z - cos(v.yaw) * 2.1 - sin(v.yaw) * w, 1, .5, G.nitro ? .13 : .2, G.nitro ? 0x7fdcff : 0xf7bd3f); }
  if (Math.abs(v.v) > 2) gain(T, dt * Math.min(Math.abs(v.v), 30) * .028 * (v.air ? 4 : 1));
  if (!v.air) {
    let a = 0; if (y > .08) a = v.v < -.3 ? brk * grip * y : (y * s.acc * K(T, 'pull', 1.22) + (boosting ? G.nitro ? 11 : 7 : 0)) * grip * Math.max(0, 1 - v.v / max); else if (y < -.08) a = v.v > .4 ? brk * y * grip : v.v > -s.rev ? s.acc * .5 * y : 0; else a = -clamp(v.v, -1, 1) * 1.3;
    if (v.v > max) a -= (v.v - max) * 1.1; if (I.b.hand) a -= clamp(v.v, -1, 1) * K(T, 'drift', 2.2, 6) * grip; const lowG = y > .1 && v.v > -.5 ? clamp((8.6 - v.v) / 1.2) : 0; if (lowG) a += lowG * (ice ? 0 : 2.4) * y; a -= sin(v.pitch) * 7 * (v.pitch > 0 && v.pitch < .5 ? 1 - lowG : 1); v.v += a * dt; if (Math.abs(v.v) < .25 && Math.abs(y) < .08) v.v = 0;
    const lim = Math.min(s.st * K(T, 'tight', 1.25), Math.atan(s.wb * s.lat * K(T, 'grip', 1.25) / (v.v * v.v + 1))); v.steer = damp(v.steer, I.x * lim, v.type === 'truck' ? 4 : 7, dt); let rate = -v.v * Math.tan(v.steer) / s.wb * (I.b.hand && v.v > 6 ? 1.7 : 1);
    if (T === 'car' && !ice && !v.dr && I.b.hand && v.v > 8.5 && Math.abs(I.x) > .25) { v.dr = -Math.sign(I.x); v.da = Math.max(.12, Math.abs(wrap(v.yaw - v.mv))); v.dw = 1.5; G.sfx('skid'); } // a tug on the handbrake lets the back go
    if (v.dr) { // drifting: the stick sets the angle, the throttle holds it, and the car is pulled round the bend by its tires
      const into = -I.x * v.dr, gas = y > .1, want = clamp((Math.abs(into) < .1 ? .03 : gas ? .3 : .12) + (into > 0 ? .75 : .6) * into + (I.b.hand ? .3 : 0), -.5, 1.12); v.dw = damp(v.dw, (want - v.da) * 3.4, 7, dt); v.da += v.dw * dt; v.dt = (v.dt ?? 0) + dt; const pull = v.dr * Math.sin(Math.min(v.da, 1.2)) * (15 * K(T, 'grip', 1.12)) / Math.max(8, v.v); v.mv += pull * dt; v.yaw = v.mv + v.da * v.dr; rate = pull; v.v -= v.da * v.v * .155 * K(T, 'drift', .55) * dt; v.steer = clamp(-v.da * v.dr * .75, -s.st, s.st) * -1;
      if (v.da < .1 && v.dt > .3) { const flick = into < -.45 && gas && v.v > 8; if (flick) { v.dr = -v.dr; v.da = .1; v.dw = 1.9; v.dt = 0; G.sfx('skid'); G.onFlick?.(); } else if (!I.b.hand) { v.dr = 0; v.dt = 0; } } if (v.v < 5.5 || v.air) { v.dr = 0; v.dt = 0; }
    } else { v.yaw += rate * dt; v.mv = dampAngle(v.mv, v.yaw, (I.b.hand ? 1.7 : 9) * (ice ? .15 : 1), dt); } v.lean = damp(v.lean, clamp(-Math.atan(v.v * rate / 9.8), -.85, .85), 8, dt);
    const sliding = Math.abs(wrap(v.mv - v.yaw)) > .25 && Math.abs(v.v) > 6; if (sliding && has(T, 'drift')) gain(T, dt * 1.4); if (sliding && Math.random() < (v.dr ? .9 : .5)) { const w = v.type === 'moto' ? 0 : Math.random() < .5 ? .75 : -.75; puff(v.x - sin(v.yaw) * 1.3 + cos(v.yaw) * w, v.y + .12, v.z - cos(v.yaw) * 1.3 - sin(v.yaw) * w, 1, .8, v.dr ? .21 : .4, 0xe9e4ee); } if (off < 1 && !ice && Math.abs(v.v) > 8 && Math.random() < .25) puff(v.x - sin(v.yaw) * 1.6, v.y + .1, v.z - cos(v.yaw) * 1.6, 1, 1.2, .35, k === 4 ? 0xf3dda3 : k === 5 ? 0xffffff : 0xcbb58a);
  }
  v.x += sin(v.mv) * v.v * dt; v.z += cos(v.mv) * v.v * dt; if (v.type === 'truck') { v.ty += v.v / K('truck', 'trail', 5, 8) * sin(wrap(v.yaw - v.ty)) * dt; v.ty = v.yaw - clamp(wrap(v.yaw - v.ty), -1.35, 1.35); }
  const q = _p.set(0, v.y, 0);
  for (const o of s.circ) { q.x = v.x + sin(v.yaw) * o; q.z = v.z + cos(v.yaw) * o; q.y = v.y; const ax = q.x, az = q.z, w = collide(q, s.r, v.y, 1.4), nx = w?.x, nz = w?.z, c = hitCars(q, s.r, v); if (!w && !c) continue; v.x += q.x - ax; v.z += q.z - az; const ux = c ? c.x : nx, uz = c ? c.z : nz, rv = c && !c.car.hide && c.car.push !== undefined ? c.car : null, into = -(ux * sin(v.mv) + uz * cos(v.mv)) * v.v + (rv ? (ux * sin(rv.yaw) + uz * cos(rv.yaw)) * rv.v : 0); if (rv && into > .3) G.onBumpRival?.(rv, ux, uz, into); if (c?.car.stop !== undefined) c.car.stop = 2.5; if (into > .3) { v.v *= clamp(1 - into / Math.max(1, Math.abs(v.v)) * (rv ? .7 : 1.25) * K(T, 'bump', .5), rv ? .3 : -.25, 1); if (into > 1.6) { G.sfx('bump'); G.shake = clamp(into * .04, .05, .5); G.onHit(into, 'hit'); if (into > 8 && v.type !== 'moto') G.onHurt?.((into - 8) * 1.8); puff(q.x - ux * s.r, v.y + .6, q.z - uz * s.r, 5, 2, .25); if (v.type === 'moto' && into > K('moto', 'stay', 16, 8)) { P.set(v.x, v.y + .5, v.z); return tumble(ux * 5, 4, uz * 5, 'Thrown off. Get back on.', into * 1.4); } } } if (c && c.car === train && train.v > 2) { v.v = 0; G.shake = .5; G.say('Trains always win. Wait behind the barrier.'); } }
  const f = s.wb / 2, hf = groundAt(v.x + sin(v.yaw) * f, v.z + cos(v.yaw) * f, v.y + .35), hb = groundAt(v.x - sin(v.yaw) * f, v.z - cos(v.yaw) * f, v.y + .35), h = (hf + hb) / 2;
  if (v.air) v.dr = 0; if (!v.air) { if (h < v.y - .25 - Math.abs(v.v) * dt * 1.1) { v.air = true; v.vy = clamp((v.vg ?? 0) * (v.vg > 1 ? K(T, 'air', 1.28) : 1), -3, 15); } else { v.vg = damp(v.vg ?? 0, clamp((h - v.lastY) / Math.max(dt, .004), -20, 20), 18, dt); v.y = h; const w2 = v.type === 'moto' ? 0 : .8, hl = w2 ? groundAt(v.x + cos(v.yaw) * w2, v.z - sin(v.yaw) * w2, v.y + .3) : 0, hr = w2 ? groundAt(v.x - cos(v.yaw) * w2, v.z + sin(v.yaw) * w2, v.y + .3) : 0; v.pitch = damp(v.pitch, Math.atan2(hf - hb, s.wb), 12, dt); v.roll = damp(v.roll, Math.atan2(hl - hr, 1.6) - clamp(v.lean, -.09, .09) * .6, 10, dt); } }
  else { v.vy -= 13 * dt; v.y += v.vy * dt; v.pitch = damp(v.pitch, clamp(v.vy * .03, -.5, .3), 2, dt); if (v.y <= h) { v.y = h; v.air = false; v.vg = 0; if (v.vy < -4) { G.sfx('land'); G.shake = .2; puff(v.x, h, v.z, 8, 2.5, .4); } } }
  v.lastY = v.y; if (heightAt(v.x, v.z) < SEA - .8 && v.y < SEA - .5) { puff(v.x, SEA, v.z, 20, 6, .8, 0xd8f4f5); G.sfx('splash'); G.onHit(9, 'water'); let b = null, bd = 1e9; for (const r of W.roads) { const n = r.nearest(v.x, v.z); if (n.d < bd) { bd = n.d; b = r.at(n.s); } } put(v, b.x, b.z, Math.atan2(b.tx, b.tz)); G.cam.yaw = v.yaw; G.say('Fished out and back on the road.'); }
  P.set(v.x, v.y, v.z); G.yaw = v.yaw; sync(v, dt); if (v.type === 'moto') { fig.pose('moto', dt, { tuck: clamp(v.v / 50) * .4 }); rider.position.copy(P); rider.rotation.set(-v.pitch, v.yaw, v.lean); }
}

/* ---------- plane and glider ---------- */
function crash(v, why) { const x = v.x, z = v.z, w = heightAt(x, z) < SEA - .5, wasTest = G.onHit(20, 'crash'); puff(x, v.y + 1, z, 34, 9, 1.4, w ? 0xd8f4f5 : 0xf3e4d2); G.sfx(w ? 'splash' : 'crash'); reset(v); if (wasTest) return; G.veh = null; G.gear = null; P.set(x, w ? SEA - 1 : groundAt(x, z), z); if (w) { G.onHurt?.(30); wear(null); G.say(why + ' It’s back at the airfield.'); } else tumble(0, 5, 0, why + ` The ${v.type} is back where you found it.`, 40); G.shake = .8; }
function flying(dt) {
  const v = G.veh, T = v.type, gl = T === 'glider', b = v.spec, s = { T: b.T * K(T, 'pull', 1.2), D: b.D * K(T, 'top', .85) * K(T, 'slim', .8), Vs: b.Vs * K(T, 'stall', .85), rot: b.rot * K(T, 'short', .75), bank: K(T, 'steep', 1.28, b.bank), trim: b.trim }, up = I.y * (save.opt.invert ? -1 : 1);
  if (v.air) gain(T, dt * (gl ? .3 + Math.max(0, v.lift ?? 0) * .16 : .42)); if (I.hit.barrel && v.air && has(T, 'barrel') && !(v.trick > 0)) { v.trick = 1.15; v.side = I.x < 0 ? -1 : 1; G.sfx('whoosh'); } if (v.trick > 0) { v.trick -= dt; if (v.trick <= 0) { v.trick = 0; if (G.t - (v.lastTrick ?? -99) > 8) { gain(T, 4); v.lastTrick = G.t; } } }
  if (!gl) v.thr = clamp(v.thr + ((I.b.thrUp ? 1 : 0) - (I.b.thrDn ? 1 : 0)) * .75 * dt); v.spoil = gl && !!I.b.spoil;
  const w = windAt(v.x, v.y, v.z, wv), along = w.x * sin(v.yaw) + w.z * cos(v.yaw), as = v.air ? v.v : v.v - along; v.as = Math.max(0, as);
  const h = groundAt(v.x, v.z, v.y + .5), drag = (s.D + (v.spoil ? .005 : 0)) * v.v * v.v;
  if (!v.air) {
    const roadish = surf.k === 1 || surf.k === 2; if (v.towed > 0) { v.towed -= dt; v.v += 11 * dt; } v.v += (s.T * v.thr - drag - (v.thr > .05 || v.towed > 0 ? (roadish ? .15 : 1.4) : I.y < -.3 ? 6 : gl ? 1.6 : 2.6) * clamp(v.v, 0, 1)) * dt; if (v.v < .1 && v.thr < .02 && v.towed <= 0) v.v = 0;
    v.yaw -= I.x * clamp(v.v / 5) * .9 / (1 + v.v * .05) * dt; v.bank = damp(v.bank, 0, 6, dt); v.x += sin(v.yaw) * v.v * dt; v.z += cos(v.yaw) * v.v * dt; const f = 1.6, g1 = groundAt(v.x + sin(v.yaw) * f, v.z + cos(v.yaw) * f, v.y + .5), g0 = groundAt(v.x - sin(v.yaw) * f, v.z - cos(v.yaw) * f, v.y + .5), g = (g1 + g0) / 2; v.pitch = damp(v.pitch, Math.atan2(g1 - g0, 3.2) + (as > s.rot && up > .1 ? .16 : 0), 5, dt);
    if (g < v.y - .7) { v.air = true; v.vy = 0; v.v = Math.max(as, 4); } else v.y = g; if (as > s.rot * .97 && (up > .12 || as > s.rot * 1.28 || (gl && as > s.rot))) { v.air = true; v.v = as; v.y += .15; v.pitch = .1; if (gl && v.y < 60) v.winch = 13 * K('glider', 'winch', 1.5); G.sfx('whoosh'); }
    q3.set(v.x, v.y, v.z); if (collide(q3, 1.2, v.y, 2) && v.v > 6) return crash(v, 'Straight into a wall.'); if (v.v < 6) { v.x = q3.x; v.z = q3.z; } if (heightAt(v.x, v.z) < SEA - .6) return crash(v, 'Off the end and into the sea.');
  } else {
    v.aloft = (v.aloft ?? 0) + dt; const slow = clamp(v.v / s.Vs), au = clamp(v.v / (s.Vs * 1.1), .25, 1); let tp = up * (up > 0 ? .5 : .62) + (gl ? clamp(-.042 - (s.trim - v.v) * .022, -.3, .12) : .02 + (v.thr < .25 && v.v < s.Vs * 1.35 ? -.1 : 0)); if (v.winch > 0) { v.winch -= dt; tp = .68; v.v = damp(v.v, 30, 2, dt); if (v.winch <= 0) G.say('Cable released. Look for the pale rings: that’s rising air.'); }
    if (slow < 1) tp = Math.min(tp, -(1 - slow) * 1.3); v.pitch = damp(v.pitch, tp, 1.9 * au, dt); v.bank = damp(v.bank, I.x * s.bank, 2.3 * K(T, 'roll', 1.45) * au, dt); v.yaw -= 9.8 * Math.tan(v.bank) / Math.max(v.v, 14) * dt;
    v.v = Math.max(3, v.v + (s.T * v.thr - drag * (1 + v.bank * v.bank * .25) - 9.8 * sin(v.pitch)) * dt); const bump = (.02 + w.s * .011 + Math.max(0, -w.up) * .05) * dt, bt = G.t * 1.7; v.bank += (sin(bt * 1.9 + v.x * .021) + sin(bt * 3.1 + v.z * .017)) * bump; v.pitch += (sin(bt * 2.3 + v.z * .023) + sin(bt * 1.3)) * bump * .45; v.lift = damp(v.lift ?? 0, thermalAt(v.x, v.y, v.z, K('glider', 'cloud', 660, 460)) + w.up, 2, dt); v.vy = sin(v.pitch) * v.v - (1 - slow * slow) * 9 - (v.spoil ? 3.5 : 0) + (gl ? v.lift * (v.lift > 0 ? K('glider', 'nose', 1.35) : 1) : v.lift * .5); v.x += (sin(v.yaw) * cos(v.pitch) * v.v + w.x) * dt; v.z += (cos(v.yaw) * cos(v.pitch) * v.v + w.z) * dt; v.y = Math.min(v.y + v.vy * dt, 900);
    v.stall = slow < .98; const far = Math.hypot(v.x, v.z); if (far > 2100) { v.yaw = dampAngle(v.yaw, Math.atan2(-v.x, -v.z), .8, dt); if ((v.turnMsg = (v.turnMsg ?? 0) - dt) < 0) { v.turnMsg = 12; G.say('Turning back toward the island.'); } }
    if (inside(v.x, v.y + 1, v.z) && v.y > h + 1) return crash(v, 'That building was not on the flight plan.');
    if (v.y <= h) { const wet = heightAt(v.x, v.z) < SEA - .5 && h < SEA, hf = groundAt(v.x + sin(v.yaw) * 4, v.z + cos(v.yaw) * 4, v.y + 3), climb = (hf - h) / 4, gs = Math.max(0, v.v * cos(v.pitch) + along), sink = -v.vy + climb * gs; const hard = K(T, 'wheels', 12.5, 8.5), rf = K(T, 'field', 1.6); if (wet || sink > hard || Math.abs(v.bank) > .75 * rf || climb > .45 * rf) return crash(v, wet ? 'Splash.' : sink > hard ? 'Too steep, too fast.' : 'Rough ground.'); v.y = h; v.air = false; v.winch = 0; v.v = gs; G.shake = clamp(sink * .05, .04, .3); G.sfx('land'); puff(v.x, h, v.z, 6, 2, .4); if ((v.aloft ?? 0) > 45) gain(T, sink < 2 ? 26 : sink < 4.5 ? 14 : 5); const flew = v.aloft; v.aloft = 0; if (flew > 3) G.say(sink < 2 ? 'Lovely landing.' : sink < 4.5 ? 'Good landing.' : 'Firm landing.'); }
    if (v.y < SEA + .3 && heightAt(v.x, v.z) < SEA) return crash(v, 'Splash.');
  }
  P.set(v.x, v.y, v.z); G.yaw = v.yaw; sync(v, dt);
}
const q3 = new V3(), wv = {}, ln = {};

/* ---------- balloon: the wind turns as you climb, so height is your steering ---------- */
function ballooning(dt) {
  const v = G.veh, h = Math.max(groundAt(v.x, v.z, v.y + .5), heightAt(v.x, v.z) < SEA ? SEA - .3 : -99); const pk = G.perk?.('balloon') ?? 1; v.heat = clamp(v.heat + ((I.b.burn ? .24 * pk * K('balloon', 'burner', 1.45) : 0) - (I.b.vent ? .34 * pk * K('balloon', 'vent', 1.5) : 0) - (.022 + v.heat * .012) * K('balloon', 'warm', .6)) * dt); v.obj.flame.visible = !!I.b.burn; if (I.b.burn) v.obj.flame.scale.set(1, .8 + Math.random() * .5, 1);
  v.vy = damp(v.vy, (v.heat - .5) * 15 * (v.y > K('balloon', 'high', 820, 520) && v.heat > .5 ? 0 : 1), K('balloon', 'quick', 1.1, .5), dt); const aloft = v.y > h + .15, w = windAt(v.x, v.y, v.z, wv), k = aloft ? .3 : 5, tw = 1.55 * K('balloon', 'tail', 1.4) * clamp((v.y - h) / 12), sd = K('balloon', 'side', 4.5, 0) * clamp((v.y - h) / 6), [cx, cz] = face(G.cam.yaw); v.vx = damp(v.vx, aloft ? w.x * tw + (cx * I.y - cz * I.x) * sd : 0, k, dt); v.vz = damp(v.vz, aloft ? w.z * tw + (cz * I.y + cx * I.x) * sd : 0, k, dt); if (aloft) { gain('balloon', dt * .38); v.aloft = (v.aloft ?? 0) + dt; } const far = Math.hypot(v.x, v.z); if (far > 1500) { v.vx -= v.x / far * 6 * dt; v.vz -= v.z / far * 6 * dt; }
  v.x += v.vx * dt; v.z += v.vz * dt; v.y += (v.vy + (aloft ? w.up * .5 : 0)) * dt; q3.set(v.x, v.y, v.z); collide(q3, 1.3, v.y, 12); v.x = q3.x; v.z = q3.z; if (v.y <= h) { if ((v.aloft ?? 0) > 15) { if (v.aloft > 60) gain('balloon', 16); G.say('Touchdown.'); } v.aloft = 0; if (v.vy < -3.5) { if (!has('balloon', 'basket')) G.shake = .3; else v.vx = v.vz = 0; G.sfx('land'); } v.y = h; v.vy = Math.max(0, v.vy); } v.yaw += dt * .015;
  P.set(v.x, v.y, v.z); fig.pose('walk', dt, { amp: 0 }); if (I.b.burn) fig.arm[0].rotation.x = -2.8; if (Math.hypot(I.x, I.y) > .2) G.yaw = dampAngle(G.yaw, G.cam.yaw + Math.atan2(-I.x, I.y), 8, dt); rider.position.set(v.x, v.y + .18, v.z); rider.rotation.set(0, G.yaw, 0); sync(v, dt);
}

/* ---------- driving the train ---------- */
function conducting(dt) {
  const T = train; if (I.hit.power || I.hit.up) T.notch = Math.min(4, T.notch + 1); if (I.hit.brakeN || I.hit.down) T.notch = Math.max(-4, T.notch - 1);
  let st = W.stations[T.next], d = stopS(st) - T.s; d = wrap(d / L * 2 * Math.PI) / (2 * Math.PI) * L; T.dist = d; if (d < -K('train', 'marker', 22, 14)) { G.say(`Missed ${st.name}. On to the next one.`); G.onHit(3, 'missed'); T.next = (T.next + 1) % 4; }
  T.ready = T.v < .05 && Math.abs(d) < K('train', 'marker', 20, 12) && !T.open; { const need = T.v * T.v / (2 * 1.55 * K('train', 'brakes', 1.35)); T.hint = has('train', 'guide') && d > 1 && d < 500 && T.v > 1 ? need > d - 3 ? 2 : need > d * .72 ? 1 : 0 : 0; } if (I.hit.doors) { if (T.ready) { T.open = true; T.wait = K('train', 'doors', 2.1, 4.2); T.notch = 0; T.served = T.next; const off = Math.abs(d), n = Math.round((5 + Math.floor(Math.random() * 9)) * K('train', 'crowd', 1.5)); gain('train', (off < 2 ? 32 : off < 5 ? 16 : 5) * K('train', 'bonus', 2)); save.stat.riders += n; G.dirty = true; G.big(off < 2 ? 'Perfect stop' : off < 5 ? 'Good stop' : 'Stopped', `${off.toFixed(1)} m from the marker. ${n} people got on.`); G.sfx(off < 5 ? 'win' : 'chime'); T.next = (T.next + 1) % 4; T.onStop?.(off); } else if (T.open) { T.wait = .01; } else G.say(T.v > .05 ? 'Stop first.' : 'Line up with the red diamond at the end of the platform.'); }
  if (I.hit.up || I.hit.down || I.hit.power || I.hit.brakeN) { if (T.notch > 0 && T.open) { T.notch = 0; G.say('Close the doors first.'); } G.sfx('tick'); } if (T.held && !T.warned) { T.warned = 1; G.say('Too fast for this bend. Automatic brakes on.'); G.onHit(4, 'overspeed'); } if (!T.held) T.warned = 0; P.set(T.x, T.y, T.z); G.yaw = T.yaw;
}

/* ---------- getting in and out ---------- */
export function board(v) {
  v.spec = G.model?.(v) ?? v.spec;
  G.gear = null; fig.gear(''); showRide(null); upright(); G.veh = v; if (v.mine && v.type !== 'boat') { save.opt.ride = 'my:' + v.type; G.dirty = true; } G.cam.free = 0; G.cam.pitch = .2; G.sfx('door');
  if (v.type === 'train') { G.mode = 'train'; showRider(false); G.cam.yaw = v.yaw; const n = W.stations.findIndex((_, i) => i === v.next); G.say(`Next stop: ${W.stations[n].name}. Watch the speed limit.`); return; }
  G.mode = v.spec.mode ? v.spec.mode : v.spec.circ ? 'drive' : v.type === 'balloon' ? 'balloon' : 'fly'; showRider(v.type === 'moto' || v.type === 'balloon' || !!v.spec.rider); fig.helmet.visible = v.type === 'moto'; if (v.type !== 'balloon') G.cam.yaw = v.yaw; else { G.yaw = G.cam.yaw; v.heat = Math.max(v.heat, .3); }
  if (v.type === 'plane') G.say('Full throttle, then stick up to lift off.'); if (v.type === 'glider') G.say('Tap Launch when you’re ready.'); if (v.type === 'balloon') G.say('Hold Burner to rise. The wind changes direction as you climb.'); v.spec.board?.(v);
}
export function exit() {
  const v = G.veh; if (!v) return; const out = (x, z, y) => { leave(); wear(null); P.set(x, y ?? groundAt(x, z), z); collide(P, .4, P.y); P.y = groundAt(P.x, P.z, P.y + 1); G.ground = true; G.sfx('door'); };
  if (v.type === 'train') { if (v.v > .3) return G.say('Stop the train first.'); v.notch = 0; const st = W.stations.find(s => Math.hypot(s.x - v.x, s.z - v.z) < 62), rx = -cos(v.yaw), rz = sin(v.yaw), o = 4.4; return out(v.x + rx * o, v.z + rz * o, st ? BASE + 1 : undefined); }
  if (v.spec.exit) return v.spec.exit(v, out);
  if (v.spec.circ) { if (Math.abs(v.v) > 3.5) return G.say('Slow down first.'); v.v = 0; const o = v.spec.side; return out(v.x + cos(v.yaw) * o, v.z - sin(v.yaw) * o, groundAt(v.x + cos(v.yaw) * o, v.z - sin(v.yaw) * o, v.y + .5)); }
  const h = groundAt(v.x, v.z, v.y + .5); if (v.type === 'balloon' ? v.y - h < 1.5 : !v.air) { if (v.type !== 'balloon' && v.v > 3) return G.say('Brake to a stop first.'); v.v = v.thr = 0; v.obj.flame && (v.obj.flame.visible = false); return out(v.x + cos(v.yaw) * 2.2, v.z - sin(v.yaw) * 2.2, groundAt(v.x + cos(v.yaw) * 2.2, v.z - sin(v.yaw) * 2.2, v.y + .5)); }
  if (v.y - h < 25) return G.say('Too low to jump. Climb or land.'); if (G.locked?.('chute')) return G.say('You need a parachute to jump out.'); const [fx, fz] = face(v.yaw), sp = v.type === 'balloon' ? 0 : v.v; leave(); wear(null); P.set(v.x + cos(v.yaw) * 2.5, v.y - 1.5, v.z - sin(v.yaw) * 2.5); G.vel.set(v.type === 'balloon' ? v.vx : fx * sp * .7 + wv.x, -2, v.type === 'balloon' ? v.vz : fz * sp * .7 + wv.z); v.lostT = 14; if (v.obj.flame) v.obj.flame.visible = false; G.sfx('whoosh'); startFall(v.y);
}
function drift(v, dt) { // an aircraft you jumped out of flies on, then goes home
  v.lostT -= dt; if (v.type === 'balloon') { v.y += 2 * dt; v.x += v.vx * dt; v.z += v.vz * dt; } else { v.pitch = damp(v.pitch, .05, 1, dt); v.bank = damp(v.bank, 0, 1, dt); v.x += sin(v.yaw) * 32 * dt; v.z += cos(v.yaw) * 32 * dt; v.y += 2.5 * dt; } if (v.lostT <= 0) reset(v); else sync(v, dt);
}

/* ---------- what's within reach ---------- */
export const spots = [
  { x: W.TOWER.x, z: W.TOWER.z + 15.5, r: 3.6, y: BASE, label: 'Take the lift up', go() { teleport(W.TOWER.x, W.TOWER.z - 3, 0, W.TOWER.top); G.say('Walk off the diving board, then open your parachute.'); G.sfx('chime'); } },
  { x: W.TOWER.x, z: W.TOWER.z - 5, r: 3.4, y: W.TOWER.top, label: 'Take the lift down', go() { teleport(W.TOWER.x, W.TOWER.z + 17, 0); G.sfx('chime'); } },
  { get x() { return G.harbour?.x ?? 0; }, get z() { return G.harbour?.z ?? 0; }, get y() { return G.harbour?.y ?? 0; }, r: 4, label: 'Licence tests', go() { G.askLicence(null); } },
  { x: -40, z: 43, r: 4.6, y: BASE, label: 'Licence tests', go() { G.askLicence(null); } }
];
export function reach() {
  G.near = null; if (!['foot', 'roll', 'dive', 'swim'].includes(G.mode)) return; let b = 1e9;
  for (const v of vehicles) { if (v.lostT > 0) continue; const d = Math.hypot(v.x - P.x, v.z - P.z); if (d < v.spec.reach && d < b && Math.abs(v.y - P.y) < 3) { b = d; const n = NEED[v.type], ok = !n || save.lic[n], no = G.locked?.(v.type); G.near = { label: no ? G.tag(v.type) : ok ? (v.spec.verb ? v.spec.verb : v.type === 'moto' ? 'Ride motorcycle' : v.type === 'plane' || v.type === 'glider' || v.type === 'balloon' ? `Fly ${v.type === 'balloon' ? 'balloon' : v.type}` : `Drive ${v.type}`) : `${v.spec.name}: licence test`, go: () => no ? G.onNeed(v.type) : ok ? board(v) : G.askLicence(n), x: v.x, y: v.y, z: v.z }; } }
  if (G.mode === 'swim') return; if (!G.near && train.v < .3) for (const c of train.cars) if (Math.hypot(c.position.x - P.x, c.position.z - P.z) < 7.5 && Math.abs(P.y - train.y) < 3) { const ok = save.lic.train, no = G.locked?.('train'); G.near = { label: no ? G.tag('train') : ok ? 'Drive the train' : 'Train: licence test', go: () => no ? G.onNeed('train') : ok ? board(train) : G.askLicence('train') }; }
  if (!G.near) for (const s of spots) if (Math.hypot(s.x - P.x, s.z - P.z) < s.r && Math.abs(s.y - P.y) < 3 && (!s.on || s.on())) G.near = { label: s.label, go: s.go };
}

/* ---------- one tick ---------- */
export const MODES = { climb: climbing, foot, roll: rolling, tumble: tumbling, fall: falling, chute: chuting, drive: driving, fly: flying, balloon: ballooning, train: conducting };
let upd = 0;
export function step(dt) {
  G.t += dt; trainUpdate(dt); trafficUpdate(dt); if (G.mode === 'fly' && G.veh.type === 'glider' && I.hit.launch && !G.veh.air && G.veh.v < 3) { G.veh.towed = 1.75; G.sfx('whoosh'); }
  recover(dt); if (I.hit.use && G.mode !== 'climb' && !LIGHT.has(G.mode)) { if (G.veh) exit(); else if (G.near && !G.running) { const n = G.near; n.go(); } else if (G.mode === 'roll' && !roll.air && !roll.grind) wear(null); } MODES[G.mode]?.(dt); for (const v of vehicles) if (v.lostT > 0) drift(v, dt); puffUpdate(dt); reach(); G.shake = Math.max(0, G.shake - dt * 1.4);
  for (const k in I.hit) I.hit[k] = false;
  weather(dt, G.calm ? Math.min(1, save.opt.wind ?? 1) : save.opt.wind ?? 1);
  const show = G.mode === 'fly' && G.veh.type === 'glider'; W.thermalMesh.visible = show; if (show) W.thermals.forEach((t, i) => { for (let j = 0; j < 7; j++) { const y = ((j / 7 + G.t * .035) % 1) * 400 + 40, r = t.r * (.7 + .3 * sin(j * 2 + G.t)); lean(y, ln); _m.compose(_p.set(t.x + ln.x, y, t.z + ln.z), _q.identity(), new V3(r, r, r)); W.thermalMesh.setMatrixAt(i * 7 + j, _m); } W.thermalMesh.instanceMatrix.needsUpdate = true; });
}
export const altitude = () => Math.max(0, agl());
