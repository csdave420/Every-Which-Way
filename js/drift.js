// Drifting: points for angle and speed anywhere you like, chains that multiply, tire marks, and three drift events.
import { THREE, Builder, PAL, mat, sign, clamp, wrap } from './core.js';
import * as W from './world.js';
import { gain, k as K } from './skills.js';
import { G, scene, save, vehicles, first, put, board, wear, spots } from './play.js';
import { extra } from './sky.js';
import { J } from './jobs.js';
import { T, markSteps } from './tests.js';
import { LADDER } from './street.js';
const { groundAt, heightAt, surf, ring, roads } = W, sin = Math.sin, cos = Math.cos, hypot = Math.hypot, Path = ring.constructor, P = G.p, I = G.inp;

/* ---------- the chain you're on ---------- */
export const DR = { live: false, pts: 0, mult: 1, t: 0, run: 0, ang: 0, cool: 0, msg: '', show: 0, last: 0, near: 0, links: 0, top: 0 };
const bank = () => { if (DR.pts < 1) return; const total = Math.round(DR.pts * DR.mult / 10) * 10; DR.pts = 0; DR.live = false; DR.last = total; DR.show = 1.7; const m = DR.mult; DR.mult = 1; DR.run = 0; if (total < 100) { DR.show = 0; return; } gain('car', Math.min(40, total / 140)); if (total > (save.best.drift ?? 0)) { save.best.drift = total; G.dirty = true; G.scored?.('drift', total); if (!DE.on && total > 800) G.big(`${total.toLocaleString('en-CA')} points`, 'Your best drift yet.'); } G.sfx('chime'); if (DE.on) { DE.score += total; DE.big = Math.max(DE.big, total); DE.chain = Math.max(DE.chain, m); } save.stat.drifts = (save.stat.drifts ?? 0) + 1; };
const lose = () => { if (DR.pts < 1) return; DR.pts = 0; DR.live = false; DR.mult = 1; DR.run = 0; DR.last = -1; DR.show = 1.3; G.sfx('bad'); if (DE.on) DE.lost++; };
G.onFlick = () => { if (DR.pts > 0) { DR.mult = Math.min(9, DR.mult + 1); DR.links++; DR.msg = 'Switchback'; DR.msgT = 1; G.sfx('tick2'); } };
G.onHit = (was => (n, why) => { const r = was(n, why); if (n > 2.2 && G.mode === 'drive') lose(); return r; })(G.onHit);
function points(dt) {
  DR.show = Math.max(0, DR.show - dt); DR.msgT = Math.max(0, (DR.msgT ?? 0) - dt); const v = G.veh; if (!v || G.mode !== 'drive' || v.type !== 'car') { if (DR.pts) bank(); return; }
  const deg = v.dr ? v.da * 57.3 : 0; DR.ang = deg; const good = v.dr && deg > 12 && v.v > 6.5 && (!DE.on || DE.st === 'go' && DE.in);
  if (good) { DR.live = true; DR.cool = 0; DR.t += dt; DR.run += dt; DR.pts += Math.min(deg, 62) * v.v * .42 * dt; if (DR.run > 2.2) { DR.run = 0; DR.mult = Math.min(9, DR.mult + 1); }
    if ((DR.near -= dt) < 0 && v.v > 9) for (const s of [-1, 1]) { const x = v.x - sin(v.yaw) * 1.9 + cos(v.yaw) * 2.1 * s, z = v.z - cos(v.yaw) * 1.9 - sin(v.yaw) * 2.1 * s; if (W.inside(x, v.y + .8, z)) { DR.near = 1.6; DR.pts += 220; DR.msg = 'Wall tap'; DR.msgT = 1; G.sfx('tick2'); break; } } }
  else if (DR.pts > 0 && (DR.cool += dt) > 1.3) bank();
}
G.driftNow = () => { const v = G.veh, live = DR.pts > 0; if (!live && DR.show <= 0 && !DE.on) return null; if (live) return { a: DR.msgT > 0 ? DR.msg : v?.dr ? `Drift ${Math.round(DR.ang)}°` : 'Keep it going', b: `${(Math.round(DR.pts / 10) * 10).toLocaleString('en-CA')} × ${DR.mult}`, c: v?.dr ? '' : 'fade' }; if (DR.show > 0) return { a: '', b: DR.last < 0 ? 'Lost it' : DR.last.toLocaleString('en-CA'), c: DR.last < 0 ? 'bad' : 'good' }; return { a: '', b: '', c: '' }; };

/* ---------- black lines on the road ---------- */
const TN = 520, tp = new Float32Array(TN * 18), tg = new THREE.BufferGeometry(); tg.setAttribute('position', new THREE.BufferAttribute(tp, 3).setUsage(THREE.DynamicDrawUsage)); const marks = new THREE.Mesh(tg, new THREE.MeshBasicMaterial({ color: 0x2b2436, transparent: true, opacity: .55, depthWrite: false, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -50 })); marks.frustumCulled = false; marks.renderOrder = 2; scene.add(marks); let ti = 0, tl = null;
function lay() { const v = G.veh, on = v && G.mode === 'drive' && !v.air && v.type !== 'truck' && Math.abs(wrap(v.mv - v.yaw)) > .16 && v.v > 5 && (v.kind === 1 || v.kind === 2); if (!on) { tl = null; return; } const y = (x, z) => groundAt(x, z, v.y + .6) + .045, L = (v.type === 'moto' ? [0] : [.74, -.74]).map(s => { const x = v.x - sin(v.yaw) * 1.25 + cos(v.yaw) * s, z = v.z - cos(v.yaw) * 1.25 - sin(v.yaw) * s, wx = cos(v.mv) * .11, wz = -sin(v.mv) * .11; return [x + wx, z + wz, x - wx, z - wz]; }); if (tl && hypot(L[0][0] - tl[0][0], L[0][1] - tl[0][1]) < .5) return; const k = surf.k, r = surf.ramp; if (tl && tl.length === L.length && hypot(L[0][0] - tl[0][0], L[0][1] - tl[0][1]) < 4) L.forEach((b, i) => { const a = tl[i], A = [a[0], y(a[0], a[1]), a[1]], B = [a[2], y(a[2], a[3]), a[3]], C = [b[0], y(b[0], b[1]), b[1]], D = [b[2], y(b[2], b[3]), b[3]]; tp.set([...A, ...B, ...C, ...C, ...B, ...D], ti * 18); ti = (ti + 1) % TN; }); surf.k = k; surf.ramp = r; tg.attributes.position.needsUpdate = true; tl = L; }

/* ---------- drift events ---------- */
const mt = roads.find(r => r.name === 'mountain');
export const EVENTS = [
  { id: 'apron', name: 'Apron Loop', text: 'Two laps of a cone circuit on the airfield apron.', laps: 2, w: 9, marks: [[6000, 'Ozzie', 40], [20000, 'Duke', 90], [50000, 'Vesper', 200]], make: () => new Path('drift', [[-832, 108], [-831, 78], [-842, 48], [-831, 18], [-843, -10], [-832, -40], [-833, -78], [-843, -101], [-860, -108], [-873, -94], [-875, -66], [-863, -36], [-875, -2], [-862, 32], [-875, 64], [-873, 98], [-862, 118], [-845, 122]], { closed: true, w: 14, step: 3 }) },
  { id: 'blocks', name: 'Night Blocks', text: 'Round the corners of town, with traffic about.', laps: 1, w: 8, marks: [[4000, 'Nell', 40], [14000, 'Marlo', 90], [28000, 'Rook', 200]], make: () => LADDER[1].p ?? LADDER[1].make() },
  { id: 'down', name: 'Long Way Down', text: 'From the top of the mountain to the bottom, one bend after another.', laps: 1, w: 8, marks: [[12000, 'Pip', 40], [45000, 'Ada Quill', 90], [120000, 'Ada, on a good day', 200]], make: () => { const o = []; for (let s = mt.len - 60; s > 16; s -= 16) { const p = mt.at(s); o.push([p.x, p.z]); } return new Path('drift', o, { w: 9, step: 4 }); } }
];
export const DE = { on: null, st: '', t: 0, s: 0, lap: 0, score: 0, big: 0, chain: 1, lost: 0, cd: 0, in: true, v: null, i: 0, stuck: 0 };
export const beat = (id, i) => !!save.stat[`drift_${id}_${i}`];
const apron = EVENTS[0]; apron.p = apron.make(); const coneI = (() => { // cones both sides, tires round the hairpins
  const L = []; const p = apron.p; for (let s = 0; s < p.len; s += 7) for (const e of [-1, 1]) { const q = p.at(s), x = q.x + q.tz * 7.6 * e, z = q.z - q.tx * 7.6 * e; if (p.nearest(x, z).d > 7.1 && !L.some(l => hypot(l[0] - x, l[1] - z) < 3.5)) L.push([x, z]); } const m = new THREE.InstancedMesh(new Builder().cone(0xf28a3a, 0, .38, 0, .24, .72, 10).cyl(PAL.white, 0, .42, 0, .165, .13, 0, 0, 0, 10, .13).box(0xf28a3a, 0, .03, 0, .52, .06, .52).build(), mat, L.length), M = new THREE.Matrix4(); L.forEach(([x, z], i) => m.setMatrixAt(i, M.makeTranslation(x, heightAt(x, z), z))); m.castShadow = true; m.computeBoundingSphere(); m.visible = false; scene.add(m); return m; })();
const edge = (() => { const B = new Builder(), p = apron.p, f = (s, o) => { const q = p.at(s); return [q.x + q.tz * o, W.BASE + .07, q.z - q.tx * o]; }; for (let s = 0; s < p.len; s += 3) for (const e of [-1, 1]) { const o = 7 * e, w = .2, c = Math.floor(s / 3) % 2 ? 0xffd34d : 0xfffaf0; B.quad(f(s, o - w), f(s + 3, o - w), f(s + 3, o + w), f(s, o + w), c); } const m = B.mesh(new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -30 })); m.material.userData.glow = true; m.castShadow = false; m.visible = false; scene.add(m); return m; })();
const board1 = sign('DRIFT LOOP', 7, 1.6, '#7c4c7d'); board1.position.set(-822, W.BASE + 3, 124); board1.rotation.y = -Math.PI / 2 - .4; scene.add(board1);
export function start(i) {
  const E = EVENTS[i]; E.p ??= E.make(); if (G.locked?.('car')) return G.onNeed('car'); if (!save.lic.car) return G.askLicence?.('car'); if (J.on || T.on || G.running) return G.say('Finish what you’re doing first.');
  let v = G.veh?.type === 'car' ? G.veh : vehicles.find(q => q.type === 'car' && q.mine) ?? first('car'); if (G.veh && G.veh !== v) { G.veh.v = 0; G.veh = null; } const q = E.p.at(4), yaw = Math.atan2(q.tx, q.tz); if (G.veh !== v) { wear(null); v.lostT = 0; put(v, q.x, q.z, yaw); P.set(v.x, v.y, v.z); board(v); } else put(v, q.x, q.z, yaw);
  Object.assign(DE, { on: E, n: i, st: 'grid', t: 0, s: 4, lap: 0, i: 0, score: 0, big: 0, chain: 1, lost: 0, cd: 3.4, beep: 9, in: true, v, stuck: 0, off: 0, at: [q.x, q.z, yaw], prize: [], end: 0 }); DR.pts = 0; DR.mult = 1; v.dr = 0; G.running = true; G.forceNight = true; coneI.visible = edge.visible = i === 0; G.cam.yaw = yaw; G.say('Tap Slide in a bend to kick the back out. Hold Go, steer into the bend to hold it, and let go to straighten up.');
}
export function stop(why) { if (!DE.on) return; DE.on = null; G.running = false; G.forceNight = false; coneI.visible = edge.visible = false; markSteps(null); G.target = null; if (why) G.say(why); }
G.quitRun = (was => () => { if (was?.()) return true; if (DE.on) { stop('Drift over.'); return true; } return false; })(G.quitRun);
G.onTeleport = (w => () => { w(); if (DE.on) stop('Drift over.'); })(G.onTeleport);
function finish() {
  bank(); const E = DE.on, key = `drift_${E.id}`, was = save.best[key] ?? 0, s = Math.round(DE.score / 10) * 10, r = { n: DE.n, name: E.name, score: s, best: s > was, was, big: DE.big, chain: DE.chain, lost: DE.lost, prize: [] }; if (s > was) save.best[key] = s; G.scored?.(key, s);
  E.marks.forEach(([m, who, pay], i) => { if (s >= m && !beat(E.id, i)) { save.stat[`${key}_${i}`] = 1; G.pay(pay); r.prize.push([who, pay]); } }); gain('car', 14 + Math.min(20, s / 900)); G.dirty = true; stop(); G.sfx('win'); G.onDriftEnd?.(r);
}
export function driftTick(dt) {
  points(dt); lay(); if (!DE.on) return; const E = DE.on, v = DE.v, p = E.p; if (G.veh !== v) return stop('Drift over.');
  if (DE.st === 'grid') { const [x, z, yaw] = DE.at; v.x = x; v.z = z; v.yaw = v.mv = yaw; v.v = 0; v.dr = 0; v.y = groundAt(x, z, v.y + 3); DE.cd -= dt; const n = Math.ceil(DE.cd); if (n < DE.beep) { DE.beep = n; if (n > 0 && n < 4) { G.big(String(n), E.name); G.sfx('tick2'); } } if (DE.cd <= 0) { DE.st = 'go'; G.big('Go!', ''); G.sfx('whistle'); } return; }
  DE.t += dt; const n = p.P.length; let m = 1e9, b = DE.i; for (let k = -4; k <= 12; k++) { const j = p.closed ? (DE.i + k + n) % n : clamp(DE.i + k, 0, n - 1), q = p.P[j], d = (q.x - v.x) ** 2 + (q.z - v.z) ** 2; if (d < m) { m = d; b = j; } } if (p.closed && DE.i > n * .8 && b < n * .2) { DE.lap++; if (DE.lap === E.laps) return finish(); G.big(DE.lap === E.laps - 1 ? 'Last lap' : `Lap ${DE.lap + 1}`, ''); } else if (p.closed && DE.i < n * .2 && b > n * .8) DE.lap--; DE.i = b; const q = p.P[b], d = Math.sqrt(m); DE.s = b * p.step; const fwd = cos(v.mv - Math.atan2(q.tx, q.tz)) > -.1; DE.in = d < E.w && fwd;
  if (d > E.w + 1) { if ((DE.off += dt) > .7 && DR.pts > 0) { bank(); G.say('Off the course. Points count between the cones.'); } } else DE.off = 0; const a = p.closed ? p.at(DE.s + 26) : p.at(Math.min(p.len - .1, DE.s + 30)); G.target = { x: a.x, z: a.z };
  if (d > 45 || Math.abs(v.v) < 1.3 && (I.b.gas || I.y > .3)) { if ((DE.stuck += dt) > 2) { const o = p.at(DE.s); put(v, o.x, o.z, Math.atan2(o.tx, o.tz)); v.v = 7; v.dr = 0; DE.stuck = 0; G.cam.yaw = v.yaw; G.say('Back on the course.'); } } else DE.stuck = 0;
  if (!p.closed && DE.s >= p.len - 14 || DE.t > 330) { if ((DE.end += dt) > 6 || DR.pts <= 0 || !v.dr) finish(); }
}
export const driftStatus = () => { const E = DE.on; if (!E) return null; const L = E.p.len, left = E.p.closed ? 0 : Math.max(0, L - 14 - DE.s); return { t: DE.t, up: 1, score: DE.score, word: E.p.closed && E.laps > 1 ? `Lap ${Math.max(1, DE.lap + 1)} of ${E.laps}` : E.p.closed ? `${Math.round((L - DE.s) / 10) * 10} m to go` : `${left > 950 ? (left / 1000).toFixed(1) + ' km' : Math.round(left / 10) * 10 + ' m'} to go` }; };
{ const q = apron.p.at(0); spots.push({ x: q.x + 12, z: q.z + 6, y: W.BASE, r: 5, label: 'Drift events', on: () => !G.running && !G.testing && !J.on && !T.on, go: () => G.onDrift?.() }); } void extra; void K;
