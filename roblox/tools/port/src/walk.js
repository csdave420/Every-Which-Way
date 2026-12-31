// Walking with something in your hands, and the people about town. Cut down from the web game's play.js for Roblox:
// ordinary walking, climbing and riding are Roblox's own there.
import { THREE, PAL, mat, clamp, lerp, damp, dampAngle, rng } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { G, scene, rider, fig, C, LIGHT, people, train, vehicles } from './stage.js';
import { puff, wear, tumble, startFall } from './moves.js';
const { groundAt, collide, SEA, BASE } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp;
const face = (y = G.yaw) => [sin(y), cos(y)];
export function foot(dt, o = null) { // o: carrying something that changes how you walk {v speed, j jump, g gravity, light}
  const [fx, fz] = face(G.cam.yaw), m0 = Math.hypot(I.x, I.y), m = Math.min(1, m0), wq = 1 / Math.max(1, m0), wx = (fx * I.y - fz * I.x) * wq, wz = (fz * I.y + fx * I.x) * wq;
  const g = groundAt(P.x, P.z, P.y), lvl = G.waterAt?.(P.x, P.z) ?? SEA, wade = P.y < lvl ? clamp((lvl - g) / 1.2) : 0, swim = lvl - g > 1.2 && P.y < lvl - .6, sp = (swim ? 3 : m > .85 ? o?.light ? 6.2 : 5 : m * 4) * (o?.v ?? 1) * (G.legs ?? 1) * (1 - wade * .55), k = G.ground ? 12 : 3;
  if (wade > .1 && G.ground && Math.random() < dt * 5 * Math.hypot(G.vel.x, G.vel.z)) puff(P.x, lvl, P.z, 1, 1.1 + wade, .1, 0xd8f4f5);
  G.vel.x = damp(G.vel.x, m > .05 ? wx / m * sp : 0, k, dt); G.vel.z = damp(G.vel.z, m > .05 ? wz / m * sp : 0, k, dt); if (m > .05) G.yaw = dampAngle(G.yaw, Math.atan2(wx, wz), 11, dt);
  if (G.ground && !swim) { const h2 = groundAt(P.x + G.vel.x * .12, P.z + G.vel.z * .12, P.y), v = Math.hypot(G.vel.x, G.vel.z); if (v > .5 && (h2 - g) / (v * .12) > 1.05) { G.vel.x *= .2; G.vel.z *= .2; } }
  P.x += G.vel.x * dt; P.z += G.vel.z * dt; collide(P, .36, P.y);
  if (swim) { wear(null); G.say('That doesn’t swim. It’s back in your bag.'); return; }
  if (G.ground && I.hit.jump) { G.vel.y = 7.4 * (o?.j ?? 1); G.ground = false; G.sfx('hop'); }
  const h = groundAt(P.x, P.z, P.y); G.vel.y -= 21 * (G.vel.y < 0 || !o ? o?.g ?? 1 : 1) * dt; P.y += G.vel.y * dt;
  if (P.y <= h || (G.ground && P.y - h < .55 && G.vel.y <= 0)) { const vy = G.vel.y; P.y = h; if (!G.ground && vy < -5) { puff(P.x, h, P.z, 5, 1.4, .22); G.sfx('land'); } G.ground = true; G.vel.y = 0; if (vy < -17) return tumble(G.vel.x, 2, G.vel.z, 'That was a long way down.', 16 + (-17 - vy) * 4); if (vy < -13.5) G.onHurt?.((-13.5 - vy) * 3); }
  else G.ground = false;
  if (!o?.light && !G.ground && G.vel.y < -8 && P.y - Math.max(h, SEA) > 13) return startFall();
  const v = Math.hypot(G.vel.x, G.vel.z); fig.pose(G.ground || swim ? 'walk' : 'jump', dt, { amp: Math.min(v / 7, 1) * .95 + (swim ? .3 : 0), rate: 4 + v * 1.35 }); rider.position.copy(P); rider.rotation.set(0, G.yaw, 0);
}

/* ---------- townspeople ---------- */
const R = rng(5), blockLoop = (cx, cz, h, rad) => { const Q = [], c = [[h, -h, -1], [h, h, 0], [-h, h, 1], [-h, -h, 2]]; for (const [x, z, q] of c) for (let i = 0; i <= 3; i++) { const a = (q + i / 3) * Math.PI / 2; Q.push([cx + x - Math.sign(x) * rad + cos(a) * rad, cz + z - Math.sign(z) * rad + sin(a) * rad]); } return new W.Path('loop', Q, { closed: true, step: 3 }); };
export const peds = []; for (let i = 0; i < 26; i++) { const b = [[1, 2], [1, 1], [2, 2], [2, 1], [0, 2], [3, 1], [1, 3], [2, 0]][i % 8]; peds.push({ path: blockLoop(-120 + b[0] * 80, -120 + b[1] * 80, 34.2, 3), dir: R() > .5 ? 1 : -1, s: R() * 260, v: 1 + R() * .7, dodge: 0, x: 0, z: 0, cx: -120 + b[0] * 80, cz: -120 + b[1] * 80 }); }
export const waiting = W.stations.flatMap((st, i) => Array.from({ length: 7 }, (_, k) => { const f = -22 + k * 7 + R() * 3, s = 6 + R() * 1.4, tx = sin(st.yaw), tz = cos(st.yaw); return { st: i, x: st.px + tx * f - tz * s, z: st.pz + tz * f + tx * s, y: BASE + 1, yaw: st.yaw + Math.PI / 2 + (R() - .5), show: 1 }; }));
const pedI = new THREE.InstancedMesh(MD.pedGeo(), mat, peds.length + waiting.length + 90); pedI.far = 170; scene.add(pedI);
{ const c = new THREE.Color(), T = [PAL.white, PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.cream, PAL.plum]; for (let i = 0; i < pedI.count; i++) pedI.setColorAt(i, c.set(T[(i * 3 + 1) % 7])); }
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(0, 0, 0, 'YXZ'), _p = new V3(), _s = new V3(1, 1, 1), _o = {};
export function crowds(dt, sp) { // sp: how fast you're riding, so people step out of the way
  const nearTown = Math.hypot(P.x, P.z) < 420;
  peds.forEach((c, i) => {
    c.s += c.v * c.dir * dt; if (!nearTown) { pedI.setMatrixAt(i, _m.makeScale(0, 0, 0)); return; } c.path.at(c.s, _o); const near = sp > 2.5 && Math.hypot(P.x - _o.x, P.z - _o.z) < 4 + sp * .5; c.dodge = damp(c.dodge, near ? 1 : 0, near ? 6 : 1, dt); const k = c.dodge * .09, x = c.x = lerp(_o.x, c.cx, k), z = c.z = lerp(_o.z, c.cz, k);
    _m.compose(_p.set(x, BASE + .06 + Math.abs(sin(c.s * 3.2)) * .06 + c.dodge * .12, z), _q.setFromEuler(_e.set(0, Math.atan2(_o.tx * c.dir, _o.tz * c.dir), sin(c.s * 3.2) * .06)), _s); pedI.setMatrixAt(i, _m);
  });
  waiting.forEach((w, i) => { const gone = train.served === w.st && train.open, was = w.show; w.show = damp(w.show, gone ? 0 : 1, gone ? 1.6 : .06, dt); if (w.set && Math.abs(was - w.show) < 1e-5) return; w.set = true; const k = w.show < .02 ? 0 : w.show; _m.compose(_p.set(w.x, w.y, w.z), _q.setFromEuler(_e.set(0, w.yaw, 0)), new V3(k, k, k)); pedI.setMatrixAt(peds.length + i, _m); });
  for (let i = 0; i < 90; i++) { const w = people[i]; if (!w || w.hide) pedI.setMatrixAt(peds.length + waiting.length + i, _m.makeScale(0, 0, 0)); else pedI.setMatrixAt(peds.length + waiting.length + i, _m.compose(_p.set(w.x, w.y, w.z), _q.setFromEuler(_e.set(0, w.yaw ?? 0, 0)), _s)); }
}
