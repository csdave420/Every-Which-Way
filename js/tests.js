// Licence tests: a short written paper, then a practical course with faults.
import { THREE, Builder, PAL, mat, clamp } from './core.js';
import * as W from './world.js';
import { G, save, scene, vehicles, first, put, reset, board, exit, wear, teleport, train, putTrain, limitAt, vehicles as V } from './play.js';
import { equip } from './sky.js';
import { PIER, startFish, D } from './water.js';

const N = Math.PI, S = 0, E = Math.PI / 2, WE = -Math.PI / 2;
const gate = (x, z, yaw, r = 5.5) => ({ t: 'gate', x, z, yaw, r }), stop = (x, z, yaw, say, r = 4.5) => ({ t: 'stop', x, z, yaw, say, r }), ringAt = (x, y, z, yaw) => ({ t: 'ring', x, y, z, yaw, r: 21 });
export const LIC = {
  car: {
    name: 'Car', limit: 50, start: [first('car'), 182, 77.5, WE], brief: 'Drive a loop of the town. Keep right, pass through each gate, stop where you’re told, then park in the bay.',
    steps: [gate(120, 77.5, WE), stop(91, 77.5, WE, 'Stop at the junction, then turn right'), gate(82.5, 56, N), gate(82.5, 0, N), gate(82.5, -40, N), stop(82.5, -69, N, 'Stop at the junction, then turn right'), gate(104, -77.5, E), gate(146, -77.5, E), gate(157.5, -56, S), gate(157.5, 0, S), gate(157.5, 60, S), gate(176, 82.5, E), stop(W.BAY.x, W.BAY.z, N, 'Park in the marked bay', 3.4)]
  },
  moto: {
    name: 'Motorcycle', limit: 60, start: [first('moto'), 187, 60, E], brief: 'Weave through the cones in the test yard, show a controlled stop, then ride out through town.',
    steps: [gate(199, 57, E, 2.7), gate(209, 63, E, 2.7), gate(219, 57, E, 2.7), gate(229, 63, E, 2.7), gate(239, 57, E, 2.7), gate(247, 78, S, 4), gate(236, 95, WE, 4), { t: 'speed', v: 11.2, say: 'Get up to 40 km/h' }, stop(192, 95, WE, 'Brake to a stop in the box', 5), gate(146, 77.5, WE), gate(98, 77.5, WE), gate(82.5, 56, N), stop(82.5, 8, N, 'Pull up and stop')]
  },
  truck: {
    name: 'Truck', limit: 50, needs: 'car', start: [first('truck'), 262, 52, WE], brief: 'Take the trailer out of town and over the railway. Swing wide on corners and brake early.',
    steps: [gate(200, 66, WE, 7), gate(178, 77.5, WE), gate(162.5, 50, N, 6), gate(162.5, -20, N), gate(162.5, -90, N), gate(162.5, -140, N), gate(136, -162.5, WE, 6.5), gate(80, -162.5, WE), gate(24, -162.5, WE), gate(2.5, -188, N, 6.5), gate(2.5, -260, N), gate(2.5, -330, N), stop(2.5, -426, N, 'Stop before the railway line', 5), gate(2.5, -470, N), stop(2.5, -519, N, 'Stop at the ring road', 5)]
  },
  train: {
    name: 'Train', brief: 'Take the train from Town Central to Meadow. Obey the limits, stop at the red diamond and open the doors.',
    steps: [{ t: 'speed', v: 13.8, say: 'Raise the power and reach 50 km/h' }, { t: 'station', say: 'Stop at Meadow and open the doors' }]
  },
  plane: {
    name: 'Pilot', brief: 'Take off, fly through the rings, come back to the same runway and land.', start: [first('plane'), -900, 285, N],
    steps: [{ t: 'alt', y: 35, say: 'Full throttle, then stick up to take off' }, ringAt(-900, 80, -400, N), ringAt(-760, 115, -760, Math.PI * .75), ringAt(-470, 125, -640, .45), ringAt(-380, 125, -200, .1), ringAt(-430, 120, 300, -.35), ringAt(-600, 105, 700, -.75), ringAt(-800, 85, 800, -1.9), ringAt(-900, 48, 580, N), { t: 'land', say: 'Throttle to zero, glide down and stop on the runway' }]
  }
};

const wgate = (x, z, yaw, r = 6) => ({ t: 'gate', x, z, yaw, r, y: W.SEA, say: 'Steer through the buoys' }), under = (x, y, z, yaw, r = 8) => ({ t: 'ring', x, y: W.SEA - y, z, yaw, r, say: 'Go through the ring' }), act = (key, say, o = {}) => ({ t: 'do', key, say, ...o });
Object.assign(LIC, {
  fish: {
    name: 'Fishing', free: 'fish', brief: 'Cast at least 14 m from the pier, hook a fish, land it, then follow the size limit.', at: [PIER.x, 1194, 0, PIER.y],
    steps: [act('cast', 'Hold Cast, let go, and reach at least 14 m'), act('hook', 'Wait for the bite, then tap Hook'), act('land', 'Reel it in without snapping the line'), act('rule', 'Check the size limit, then keep it or let it go')]
  },
  boat: {
    name: 'Boating', brief: 'Leave the harbour slowly, follow the buoys, stop beside the life ring, then bring the boat back to the pier. This licence covers motorboats and sailboats.', start: [first('boat'), PIER.x + 21, 1152, 0, W.SEA], limit: 60, water: true,
    steps: [{ ...wgate(PIER.x + 22, 1190, 0), max: 20, say: 'Slowly out of the harbour: 20 km/h at most' }, wgate(PIER.x + 28, 1250, .3), wgate(380, 1310, 1.1), wgate(460, 1300, 2.2), wgate(478, 1230, 3.1), { ...stop(450, 1190, 3.6, 'Stop beside the life ring', 7), y: W.SEA }, wgate(385, 1200, -1.6), { ...stop(PIER.x + 12, 1150, Math.PI, 'Come alongside the pier and stop', 6), y: W.SEA, max: 20 }]
  },
  dive: {
    name: 'Diving', free: 'dive', brief: 'Go down to the reef, swim through the rings, then come up the safe way with a stop at 5 m.', at: [PIER.x + 8, 1199, .2, PIER.y],
    steps: [act('under', 'Step off the end of the pier and hold Down'), { t: 'depth', d: 8, say: 'Go down to 8 m' }, under(318, 9, 1222, .7), under(336, 11, 1238, .8), under(322, 12, 1256, -1), { t: 'safe', say: 'Hold at 5 m for 5 seconds' }, act('surface', 'Come up to the surface')]
  },
  bungee: {
    name: 'Jump master', free: 'bungee', any: 'bungeeStart', brief: 'Rig three jumpers with the right cord and safe straps, then jump yourself.', at: [W.GORGE.x, W.GORGE.z + .6, 0, W.GORGE.y],
    steps: [act('rig', 'Rig three jumpers safely'), act('jump', 'Now jump, and get within 3.5 m of the water')]
  },
  hunt: {
    name: 'Hunting', free: 'hunt', brief: 'Tap Sneak and creep up on the foam deer, hit the rings, then show you know when not to shoot.', at: [-176, 513, -1.3],
    steps: [act('close', 'Tap Sneak, then creep to within 20 m of the foam deer', { x: -222, z: 527 }), act('vital', 'Draw, and hit the rings on the deer'), act('wait', 'Someone’s walking past. Keep your bow down until they’ve gone')]
  },
  sub: {
    name: 'Submarine', needs: 'boat', brief: 'Take her down, thread the rings, try the sonar, then surface in the box and stop.', start: [first('sub'), PIER.x, 1212, .1, W.SEA - .55], water: true,
    steps: [{ t: 'depth', d: 7, say: 'Move clear of the pier, then hold Down to reach 7 m' }, under(305, 11, 1262, .1, 11), under(300, 20, 1330, -.1, 11), under(330, 28, 1400, .5, 11), act('ping', 'Tap Sonar'), under(390, 18, 1370, 2.5, 11), { ...stop(400, 1290, 3, 'Surface inside the box and stop', 9), y: W.SEA, up: true }]
  }
});

/* ---------- markers ---------- */
const mk = f => { const o = f(); o.visible = false; scene.add(o); return o; };
const gateGeo = new Builder().rod(PAL.white, 1, 0, 0, 1, 1, 0, .05).rod(PAL.white, -1, 0, 0, -1, 1, 0, .05).box(PAL.mustard, 0, 1, 0, 2.1, .16, .07);
const gates = [0, 1].map(i => mk(() => { const g = new THREE.Group(), b = new Builder(); for (const s of [-1, 1]) { b.cyl(PAL.red, s * 4, 1.6, 0, .16, 3.2).cyl(PAL.white, s * 4, 1.2, 0, .175, .5).cyl(PAL.white, s * 4, 2.3, 0, .175, .5).cone(PAL.red, s * 4, .5, 1, .35, 1); } b.box(i ? PAL.steel : PAL.mustard, 0, 3.5, 0, 8.6, .7, .14); if (!i) for (const x of [-2.4, 0, 2.4]) b.box(PAL.ink, x, 3.5, 0, .9, .22, .2, 0, 0, .7).box(PAL.ink, x + .52, 3.5, 0, .9, .22, .2, 0, 0, -.7); g.add(b.mesh()); return g; }));
const box = mk(() => { const b = new Builder(); for (const [x, z, w, d] of [[0, 3.6, 4, .25], [0, -3.6, 4, .25], [2, 0, .25, 7.4], [-2, 0, .25, 7.4]]) b.box(PAL.mustard, x, .16, z, w, .08, d); b.rod(PAL.dark, -3.2, 0, 3.6, -3.2, 2.4, 3.6, .06).cyl(PAL.white, -3.2, 2.9, 3.6, .62, .08, Math.PI / 2, Math.PI / 8, 0, 8).cyl(PAL.red, -3.2, 2.9, 3.58, .54, .12, Math.PI / 2, Math.PI / 8, 0, 8); return b.mesh(); });
const rings = [0, 1].map(i => mk(() => new THREE.Mesh(new THREE.TorusGeometry(18, i ? .5 : 1.1, 8, 36), new THREE.MeshBasicMaterial({ color: i ? 0xfff6d8 : PAL.mustard }))));
export const arrow = mk(() => { const m = new Builder().cone(PAL.mustard, 0, 0, .55, .32, .8, 8, Math.PI / 2, 0, 0).cyl(PAL.mustard, 0, 0, -.2, .12, .8, Math.PI / 2, 0, 0).mesh(new THREE.MeshBasicMaterial({ vertexColors: true }), false, false); m.material.userData.glow = true; return m; });

/* ---------- running a test ---------- */
export const T = { on: null, i: 0, faults: [], ui: null };
const fault = why => { if (!T.on) return; T.faults.push(why); G.sfx('bad'); if (T.faults.length >= 3) finish(false); else G.say(`Fault: ${why}`); };
export function begin(id) {
  const L = LIC[id]; T.on = id; T.L = L; T.i = 0; T.faults = []; T.cool = 0; T.off = 0; T.slow = 0; T.near = 1e9; T.did = null; if (G.veh) { G.veh.v = 0; G.veh = null; }
  G.testing = true; if (L.free) { wear(null); if (L.any) G[L.any]?.(); else equip(L.free); teleport(L.at[0], L.at[1], L.at[2], L.at[3]); } else if (id === 'train') { putTrain(0); board(train); train.onStop = off => { if (T.on === 'train') finish(true, off); }; } else { const [v, x, z, yaw] = L.start; v.lostT = 0; put(v, x, z, yaw, L.start[4]); G.p.set(x, v.y, z); board(v); }
  G.say(L.brief);
}
export function quit(back = true) { const v = G.veh; T.on = null; G.testing = false; mark(); if (v) { if (v !== train) reset(v); else { train.v = 0; train.notch = 0; } G.veh = null; } wear(null); if (back) teleport(-40, 55, Math.PI); }
function finish(ok, extra) {
  const id = T.on, L = T.L; T.on = null; G.testing = false; mark(); if (ok) { T.first = !save.lic[id]; save.lic[id] = true; G.dirty = true; G.sfx('win'); } T.ui.result(id, ok, T.faults.slice(), extra);
}
function mark() { G.calm = !!T.on; const st = T.on ? T.L.steps : []; markSteps(st[T.i], st[T.i + 1]); }
export function markSteps(a, b) {
  for (const m of [...gates, box, ...rings]) m.visible = false; G.target = null; if (!a) arrow.visible = false; const place = (m, s, y) => { m.visible = true; m.position.set(s.x, y ?? s.y ?? W.groundAt(s.x, s.z, 30), s.z); m.rotation.y = s.yaw; }, ringed = (m, s) => { place(m, s, s.y); m.scale.setScalar(s.r / 21); };
  if (!a) return; if (a.t === 'gate') { place(gates[0], a); gates[0].scale.set(a.r / 5.5 * 1.05, 1, 1); } if (a.t === 'stop') { place(box, a); box.scale.setScalar(a.r / 4.5); } if (a.t === 'ring') ringed(rings[0], a); if (b?.t === 'ring') ringed(rings[1], b); if (b?.t === 'gate') { place(gates[1], b); gates[1].scale.set(b.r / 5.5 * 1.05, 1, 1); }
  if (a.x !== undefined) G.target = a; else if (a.t === 'land') G.target = { x: -900, z: 150, y: W.BASE }; else if (a.t === 'station') { const s = W.stations[1]; G.target = { x: s.x, z: s.z, y: 12 }; }
}
G.onHit = (n, why) => { // returns true when a crash ends a test
  if (!T.on) return false; if (why === 'crash') { T.faults.push('Crashed'); finish(false); return true; } if (T.cool > 0) return true;
  if (why === 'hit' && n > 1.6) { T.cool = 2.5; fault('Hit something'); } if (why === 'fall') { T.faults.push('Fell off'); finish(false); } if (why === 'overspeed') { T.cool = 6; fault('Over the speed limit'); } if (why === 'missed') { T.faults.push('Missed the station'); finish(false); } if (why === 'size') { T.i = 0; T.cool = 3; fault('Broke the size rule'); } if (why === 'safety') { T.cool = 3; fault('Drew with someone in front of you'); } if (why === 'rig') fault('That setup wasn’t right'); if (why === 'cord') fault('Too far from the water'); if (why === 'loud') { T.cool = 3; fault('Too loud. Tap Sneak'); } if (why === 'air') { T.faults.push('Ran out of air'); finish(false); } if (why === 'bends') { T.cool = 3; fault('Came up too fast'); } if (why === 'water') { T.faults.push('Ended up in the water'); finish(false); } return true;
};
export function tick(dt) {
  if (!T.on) return; const L = T.L, v = L.free ? me() : G.veh, a = L.steps[T.i]; if (!v) { T.faults.push(L.free ? 'Put the gear away' : 'Left the vehicle'); return finish(false); } T.cool -= dt; mark();
  if (L.limit) { const sp = Math.abs(v.v) * 3.6; T.slow = sp > L.limit * 1.1 ? T.slow + dt : 0; if (T.slow > 1.6 && T.cool <= 0) { T.cool = 5; T.slow = 0; fault(`Over ${L.limit} km/h`); } T.off = L.water || v.kind === 1 || v.kind === 2 ? 0 : T.off + dt; if (T.off > 1.3 && T.cool <= 0) { T.cool = 5; fault('Left the road'); } }
  if (!T.on) return; let ok = false; const d = a.x !== undefined ? Math.hypot(v.x - a.x, v.z - a.z) : 0;
  if (a.max) { T.zone = Math.abs(v.v) * 3.6 > a.max * 1.15 ? (T.zone ?? 0) + dt : 0; if (T.zone > 1.2 && T.cool <= 0) { T.cool = 5; T.zone = 0; fault(`Over ${a.max} km/h in the harbour`); if (!T.on) return; } }
  if (a.t === 'gate') ok = d < a.r; if (a.t === 'depth') ok = W.SEA - v.y > a.d; if (a.t === 'safe') ok = D.stop >= 5; if (a.t === 'do') { if (L.free === 'hunt') { G.huntTest?.(dt, a.key); if (!T.on) return; } if (L.free === 'bungee') { G.bungeeTest?.(dt, a.key); if (!T.on) return; } ok = T.did === a.key; T.did = null; } if (a.t === 'ring') ok = Math.hypot(d, v.y - a.y) < a.r; if (a.t === 'speed') ok = v.v >= a.v; if (a.t === 'alt') ok = v.y - W.BASE > a.y; if (a.t === 'land') ok = !v.air && v.v < 1.5 && Math.abs(v.x + 900) < 24 && Math.abs(v.z) < 345;
  if (a.t === 'stop') { ok = d < a.r && Math.abs(v.v) < (L.water ? .9 : .5) && (!a.up || v.y > W.SEA - 1.2); T.near = Math.min(T.near, d); if (!ok && T.near < a.r + 2 && d > a.r + 11) { fault('Didn’t stop'); ok = !!T.on; } }
  if (ok) { T.near = 1e9; T.i++; G.sfx('tick2'); if (T.i >= L.steps.length) return finish(true); mark(); }
}
const me = () => G.mode === T.L.free || T.L.any ? { x: G.p.x, y: G.p.y, z: G.p.z, v: Math.hypot(G.vel.x, G.vel.z), kind: 1 } : null;
G.onDo = key => { if (T.on) T.did = key; };
export const stepText = () => { const a = T.L.steps[T.i]; return a?.say ?? (a?.t === 'gate' ? 'Drive through the gate' : a?.t === 'ring' ? 'Fly through the ring' : ''); };
