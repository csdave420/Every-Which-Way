// Things from your bag that live on the wind: a hang glider, a kite and a bunch of party balloons.
// Also the ones other people are flying: kites on the beach, hang gliders on the ridge, hot air balloons drifting over.
import { THREE, Builder, PAL, mat, matDS, clamp, lerp, sstep, damp, dampAngle, wrap, rng } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { has, k as K, gain } from './skills.js';
import { air, windAt, thermalAt, lean } from './wind.js';
import { G, scene, rider, fig, foot, wear, tumble, startFall, puff, MODES, LIGHT, people, save } from './play.js';
const { groundAt, heightAt, collide, inside, SEA, BASE } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp, w = {}, w2 = {}, l = {};
export const BAG = {
  hang: { name: 'Hang glider', verb: 'Carry', tip: 'Run off anything high, into the wind if you can.' },
  kite: { name: 'Kite', verb: 'Fly', tip: 'Let out line to climb. In light wind, run to keep it up.' },
  bunch: { name: 'Party balloons', verb: 'Hold', tip: 'Hold Blow up to add balloons. Six will hold you up, more will lift you.' }
};
export const face = (y = G.yaw) => [sin(y), cos(y)], high = () => P.y - Math.max(groundAt(P.x, P.z, P.y), SEA);

/* ---------- ribbons: kite lines, tails and balloon strings ---------- */
const NS = 64, NQ = 14, SP = new Float32Array(NS * NQ * 6), SC = new Float32Array(NS * NQ * 6), SI = []; let sn = 0;
for (let i = 0; i < NS; i++) for (let k = 0; k < NQ - 1; k++) { const v = (i * NQ + k) * 2; SI.push(v, v + 1, v + 2, v + 2, v + 1, v + 3); }
const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.BufferAttribute(SP, 3).setUsage(THREE.DynamicDrawUsage)); sg.setAttribute('color', new THREE.BufferAttribute(SC, 3).setUsage(THREE.DynamicDrawUsage)); sg.setIndex(SI);
const strings = new THREE.Mesh(sg, new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.DoubleSide })); strings.frustumCulled = false; scene.add(strings);
const c1 = new THREE.Color(), e1 = new V3(), t1 = new V3(), s1 = new V3();
export function strand(f, col, px, eye) { // f(u, out) gives a point for u in 0..1
  if (sn >= NS) return; const b = sn++ * NQ, pt = [0, 1, 2].map(() => new V3()); c1.set(col);
  for (let k = 0; k < NQ; k++) { const u = k / (NQ - 1); f(Math.max(0, u - .02), pt[0]); f(u, pt[1]); f(Math.min(1, u + .02), pt[2]); t1.subVectors(pt[2], pt[0]); e1.subVectors(eye, pt[1]); const d = e1.length(); s1.crossVectors(t1, e1).normalize().multiplyScalar(Math.max(.006, d * .0011) * px); const v = (b + k) * 6; SP.set([pt[1].x + s1.x, pt[1].y + s1.y, pt[1].z + s1.z, pt[1].x - s1.x, pt[1].y - s1.y, pt[1].z - s1.z], v); SC.set([c1.r, c1.g, c1.b, c1.r, c1.g, c1.b], v); }
}
function endStrands() { SP.fill(0, sn * NQ * 6); sg.attributes.position.needsUpdate = sg.attributes.color.needsUpdate = true; sn = 0; }

/* ---------- models ---------- */
function wing(a, b, c, pilot) {
  const B = new Builder(), nose = [0, .12, 1.9], S = 6, tip = s => [s * 4.9, .3, -1.25];
  for (const s of [1, -1]) { const L = u => [lerp(0, tip(s)[0], u), lerp(.12, .3, u) + sin(u * 3.1) * .08, lerp(1.9, -1.25, u)], T = u => [lerp(0, tip(s)[0], u), lerp(-.02, .3, u) + sin(u * 3.1) * .34, lerp(-1.5, -1.45, u) + sin(u * 3.1) * .25]; for (let i = 0; i < S; i++) { const u = i / S, v = (i + 1) / S, q = [a, b, c, a, b, a][i]; s > 0 ? B.quad(L(u), T(u), T(v), L(v), q) : B.quad(L(u), L(v), T(v), T(u), q); } B.rod(PAL.dark, ...nose, ...tip(s), .035); B.rod(PAL.steel, 0, .1, .3, s * .62, -1.25, .15, .022).rod(PAL.dark, s * .62, -1.25, .15, s * 3.2, .22, -.15, .007).rod(PAL.dark, s * 3.2, .3, -.15, 0, .75, .2, .007); }
  B.rod(PAL.dark, ...nose, 0, 0, -1.7, .035).rod(PAL.steel, -.62, -1.25, .15, .62, -1.25, .15, .022).rod(PAL.steel, 0, .1, .2, 0, .75, .2, .02);
  if (pilot) B.box(PAL.blue, 0, -.72, -.75, .34, .26, 1.5).box(pilot, 0, -.7, .05, .42, .28, .6).ball(PAL.mustard, 0, -.62, .5, .17).rod(PAL.skin, .2, -.72, .2, .3, -1.2, .2, .05).rod(PAL.skin, -.2, -.72, .2, -.3, -1.2, .2, .05);
  return B.mesh(matDS);
}
const KC = [[PAL.coral, PAL.mustard, PAL.teal, PAL.cream], [PAL.blue, PAL.white, PAL.coral, PAL.mustard], [PAL.teal, PAL.cream, PAL.plum, PAL.coral], [PAL.mustard, PAL.red, PAL.cream, PAL.blue]];
function diamond(q, s = 1) { const B = new Builder(), T = [0, 1.05 * s, .1], D = [0, -1.35 * s, .05], L = [.85 * s, .25 * s, 0], Rr = [-.85 * s, .25 * s, 0], M = [0, .25 * s, .22 * s]; B.tri(T, L, M, q[0]).tri(T, M, Rr, q[1]).tri(D, M, L, q[2]).tri(D, Rr, M, q[3]).rod(PAL.dark, ...T, ...D, .02 * s, 4).rod(PAL.dark, ...L, ...Rr, .02 * s, 4); const m = B.mesh(matDS, true, false); m.rotation.order = 'YXZ'; return m; }

const hang = wing(PAL.coral, PAL.cream, PAL.mustard); hang.visible = false; rider.add(hang);
const kite = diamond(KC[0], 1.15); kite.visible = false; scene.add(kite);
const ballG = new Builder().ball(0xffffff, 0, 0, 0, .34, .42, .34, 2).cone(0xffffff, 0, -.44, 0, .07, .1, 6).build(), COL = [PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum, PAL.red, PAL.cream, PAL.leaf2];
const bunchI = new THREE.InstancedMesh(ballG, mat, 12), looseI = new THREE.InstancedMesh(ballG, mat, 30); for (const [m, n] of [[bunchI, 12], [looseI, 30]]) { m.frustumCulled = false; m.castShadow = m === bunchI; for (let i = 0; i < n; i++) m.setColorAt(i, c1.set(COL[i % 8])); scene.add(m); }
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _p = new V3(), _s = new V3(), UP = new V3(0, 1, 0);
const loose = Array.from({ length: 30 }, () => ({ on: false })); let li = 0;
function release(x, y, z) { Object.assign(loose[li++ % 30], { on: true, x, y, z, p: Math.random() * 6, top: 170 + Math.random() * 160 }); }

/* ---------- equip ---------- */
export const H = { air: false, v: 0, pitch: 0, bank: 0, vy: 0, t: 0, loop: 0, off: 0, last: -99 }, T = { L: 14, az: 0, el: .6, p: new V3(), h: 0, trick: '', tt: 0, last: {}, s: 0 }, B = { n: 0, air: false, puff: 0, pop: 0, t: 0, sway: [0, 0] };
G.equip = id => equip(id);
export function equip(id) {
  if (id && G.locked?.(id)) return G.onNeed?.(id); wear(null); if (!id) return; if (id === 'hang') save.opt.ride = id; G.mode = id; G.sfx('pop'); fig.helmet.visible = id === 'hang'; fig.pack.visible = id !== 'hang' && id !== 'dive';
  if (id === 'hang') Object.assign(H, { air: false, v: 0, pitch: 0, bank: 0, vy: 0, t: 0, loop: 0, off: 0 }); if (id === 'kite') { windAt(P.x, P.y + 10, P.z, w); Object.assign(T, { L: 14, az: w.a, el: .7, trick: '', tt: 0 }); G.cam.yaw = w.a; } if (id === 'bunch') Object.assign(B, { n: 3, air: false, puff: 0, pop: 2, t: 0 });
  BAG[id].start?.(); if (BAG[id].tip) G.say(BAG[id].tip);
}
export const stow = () => { wear(null); fig.pack.visible = true; };

/* ---------- hang glider ---------- */
MODES.hang = dt => {
  const h = H, up = I.y * (save.opt.invert && h.air ? -1 : 1); windAt(P.x, P.y + 1.5, P.z, w); const pk = G.perk?.('hang') ?? 1, Vs = 8 * K('hang', 'stall', .85);
  if (!h.air) {
    foot(dt, { v: K('hang', 'run', 1.2) * (.8 + .2 * pk), light: true }); if (G.mode !== 'hang') return; const [fx, fz] = face(), run = G.vel.x * fx + G.vel.z * fz, as = run - (w.x * fx + w.z * fz), below = P.y - groundAt(P.x + fx * 4.5, P.z + fz * 4.5, P.y); h.off = G.ground ? 0 : h.off + dt;
    fig.arm.forEach((a, i) => { a.rotation.x = -2.9; a.rotation.z = i ? -.35 : .35; a.e.rotation.x = -.1; }); hang.position.set(0, damp(hang.position.y, 2.75, 8, dt), .25); hang.rotation.x = damp(hang.rotation.x, -.12, 8, dt); h.as = Math.max(0, as);
    if ((h.off > .12 && high() > 1.1) || (as > Vs * .82 && I.y > .3 && below > 1.4)) { h.air = true; h.v = Math.max(as + 1.2, 6.2); h.pitch = .02; h.bank = 0; h.vy = G.vel.y * .5; h.t = 0; h.yaw = G.yaw; G.sfx('whoosh'); if (h.v < Vs) h.pitch = -.2; }
    if (I.hit.use) stow(); return;
  }
  h.t += dt; const slow = clamp(h.v / Vs), D = .0062 / pk * K('hang', 'slim', .8), rf = .02 + w.s * .013 + Math.max(0, -w.up) * .06, bt = G.t * 1.7;
  let tp = up * (up > 0 ? .4 : .62) + clamp(-.096 - (12.5 - h.v) * .03, -.36, .1); if (slow < 1) tp = Math.min(tp, -(1 - slow) * 1.5);
  h.pitch = damp(h.pitch, tp, 2.1, dt) + (sin(bt * 2.3 + P.z * .03) + sin(bt * 1.3)) * rf * .4 * dt; h.bank = damp(h.bank, I.x * K('hang', 'steep', 1.12, .85), 2.4 * K('hang', 'roll', 1.45), dt) + (sin(bt * 1.9 + P.x * .03) + sin(bt * 3.1)) * rf * dt; G.yaw -= 9.8 * Math.tan(h.bank) / Math.max(h.v, 9) * dt;
  h.v = Math.max(2.5, h.v + (-D * h.v * h.v * (1 + h.bank * h.bank * .3) - 9.8 * sin(h.pitch)) * dt); h.lift = damp(h.lift ?? 0, (thermalAt(P.x, P.y, P.z, K('hang', 'cloud', 660, 460)) + w.up) * 1, 2, dt); h.vy = damp(h.vy, sin(h.pitch) * h.v - (1 - slow * slow) * 4.5 + h.lift * (h.lift > 0 ? K('hang', 'nose', 1.35) : 1), 6, dt);
  const [fx, fz] = face(), c = cos(h.pitch) * h.v, along = w.x * fx + w.z * fz; G.vel.set(fx * c + w.x, h.vy, fz * c + w.z); P.addScaledVector(G.vel, dt); h.as = h.v; h.gs = c + along; h.stall = slow < .97; gain('hang', dt * (.34 + Math.max(0, h.lift) * .16));
  if (Math.hypot(P.x, P.z) > 2000) G.yaw = dampAngle(G.yaw, Math.atan2(-P.x, -P.z), .8, dt);
  if (I.hit.loop && has('hang', 'loop') && h.loop <= 0) { h.loop = 1.7; G.sfx('whoosh'); } if (h.loop > 0) { h.loop -= dt; if (h.loop <= 0) { h.loop = 0; if (G.t - h.last > 8) { gain('hang', 5); h.last = G.t; } G.say('Loop'); } }
  fig.pose('prone', dt, {}); hang.position.set(0, damp(hang.position.y, 1.1, 7, dt), damp(hang.position.z, .95, 7, dt)); hang.rotation.x = damp(hang.rotation.x, 0, 7, dt); const lp = h.loop > 0 ? sstep(0, 1, 1 - h.loop / 1.7) * Math.PI * 2 : 0; rider.position.copy(P); rider.rotation.set(-h.pitch - lp, G.yaw, h.bank);
  if (I.hit.use) { if (high() < 25) G.say('Too low to let go. Land first.'); else { stow(); G.vel.set(fx * c * .7 + w.x, Math.min(h.vy, -2), fz * c * .7 + w.z); return startFall(); } }
  const g = groundAt(P.x, P.z, P.y + .4), wet = heightAt(P.x, P.z) < SEA - .5 && g < SEA;
  if (wet && P.y < SEA + .3) { stow(); P.y = SEA - 1; puff(P.x, SEA, P.z, 14, 4, .5, 0xd8f4f5); G.sfx('splash'); return G.say('Splash. Your wing is back in your bag.'); }
  if (inside(P.x, P.y + 1.4, P.z) && P.y > g + .5) return tumble(-fx * 4, 1, -fz * 4, 'Into the wall.');
  if (P.y <= g) {
    P.y = g; const slope = (groundAt(P.x + fx * 3, P.z + fz * 3, P.y + 3) - g) / 3, sink = -h.vy + slope * Math.max(h.gs, 0); if (h.loop > 0 || sink > K('hang', 'feet', 9, 5.5) || h.gs > K('hang', 'feet', 17, 12.5)) return tumble(fx * h.gs * .5, 2, fz * h.gs * .5, h.gs > 12.5 ? 'Too fast. Land into the wind, nose up at the last moment.' : 'Too steep. Nose up just before you land.');
    h.air = false; h.off = 0; G.ground = true; G.vel.y = 0; G.sfx('land'); puff(P.x, g, P.z, 5, 1.5, .25); if (h.t > 4) { G.say(sink < 1.6 && h.gs < 9 ? 'Landed on your feet.' : 'Good landing.'); if (h.t > 20) gain('hang', sink < 1.6 && h.gs < 9 ? 16 : 8); if (h.t > (save.best.hang ?? 0)) { save.best.hang = Math.round(h.t); G.dirty = true; } }
  }
};

/* ---------- kite ---------- */
const TR = { loop: [1.5, 4], eight: [2.6, 6], dive: [2, 5] };
function kiteAim(k, dt, need, wobble) { // k: {L, az, el, p}; hand at k.hx..; returns the pull on the line
  windAt(k.p.x, Math.max(k.p.y, 2), k.p.z, w); const ax = w.x - (k.vx ?? 0), az = w.z - (k.vz ?? 0), s = Math.hypot(ax, az), f = clamp((s - need) / 3.2);
  k.az = dampAngle(k.az, Math.atan2(ax, az), .5 + s * .12, dt); k.el = f > 0 ? damp(k.el, lerp(.42, 1.12, f), .35 + f, dt) : Math.max(-.2, k.el - dt * .32); const b = G.t * 1.3 + (k.ph ?? 0), wob = wobble * (.4 + f); let da = sin(b) * .09 * wob + sin(b * 2.3) * .05 * wob, de = sin(b * 1.7) * .05 * wob, spin = 0;
  if (k.tt > 0) { k.tt -= dt; const u = 1 - Math.max(k.tt, 0) / TR[k.trick][0], q = u * Math.PI * 2, r = .3 * (f > 0 ? 1 : .3); if (k.trick === 'loop') { da += sin(q) * r; de += (cos(q) - 1) * r * .75; spin = q; } if (k.trick === 'eight') { da += sin(q) * r * 1.7; de += sin(q * 2) * r * .8 - r * .4 * sin(u * Math.PI); spin = cos(q) * 1.2 * sin(u * Math.PI); } if (k.trick === 'dive') { de -= sin(u * Math.PI) * Math.max(0, k.el - .16); spin = u < .5 ? Math.PI * sstep(0, .2, u) : Math.PI * (1 - sstep(.5, .75, u)); } }
  const A = k.az + da, E = k.el + de; k.p.set(k.hx + sin(A) * cos(E) * k.L, k.hy + sin(E) * k.L, k.hz + cos(A) * cos(E) * k.L); const g = Math.max(heightAt(k.p.x, k.p.z), SEA) + .5; k.down = k.p.y <= g; if (k.down) k.p.y = g; k.A = A; k.E = E; k.spin = spin; k.s = s; k.f = f; return f;
}
function poseKite(m, k) { m.position.copy(k.p); m.rotation.set(k.E * .75 - .5, k.A + Math.PI, k.spin + sin(G.t * 2 + (k.ph ?? 0)) * .07); }
function rig(k, size, col, eye) { // the line sags, the tail streams downwind
  const sag = k.L * lerp(.09, .03, k.f); strand((u, o) => o.set(lerp(k.hx, k.p.x, u), lerp(k.hy, k.p.y, u) - sin(u * Math.PI) * sag, lerp(k.hz, k.p.z, u)), 0xfffaf0, .8, eye); const a = k.A, x = sin(a), z = cos(a), q = k.spin, ox = cos(a) * sin(q) * 1.3 * size, oy = -cos(q) * 1.35 * size;
  strand((u, o) => { const r = u * 3.6 * size, wv = sin(u * 9 - G.t * 7 + (k.ph ?? 0)) * .3 * u * size; o.set(k.p.x + ox + x * r * .85 + cos(a) * wv, k.p.y + oy - r * .5 + sin(u * 7 - G.t * 5) * .15 * u, k.p.z - sin(a) * sin(q) * 1.3 * size + z * r * .85 - sin(a) * wv); }, col, 3.2, eye);
}
export const lineMax = () => 60 + 40 * has('kite', 'line1') + 70 * has('kite', 'line2');
MODES.kite = dt => {
  const held = has('kite', 'lift') && !T.down && T.f > .2; foot(dt, { light: held, g: held && !G.ground ? .3 : 1, j: held ? 1.25 : 1 }); if (G.mode !== 'kite') return;
  const r = 9 * K('kite', 'reel', 2) * dt; if (I.b.out) T.L = Math.min(lineMax(), T.L + r); if (I.b.reel) T.L = Math.max(7, T.L - r * 1.2); const [fx, fz] = face(); T.hx = P.x + fx * .35; T.hy = P.y + 1.55; T.hz = P.z + fz * .35; T.vx = G.vel.x; T.vz = G.vel.z;
  if (I.b.reel && T.el < .6) T.el += dt * .5; // tugging the line lifts a drooping kite
  for (const t in TR) if (I.hit[t] && has('kite', t) && T.tt <= 0) { if (T.f < .05 || T.p.y - P.y < 6) G.say('Get the kite higher first.'); else { T.trick = t; T.tt = TR[t][0]; G.sfx('whoosh'); if (G.t - (T.last[t] ?? -99) > 6) { gain('kite', TR[t][1]); T.last[t] = G.t; } } }
  kiteAim(T, dt, 1.7 * K('kite', 'light', .6), K('kite', 'steady', .35)); T.h = T.p.y - heightAt(T.p.x, T.p.z); if (T.down && !T.was) { G.say('The kite came down. Reel in, or run into the wind.'); G.sfx('land'); } T.was = T.down; if (!T.down) { gain('kite', dt * (.18 + clamp(T.h / 90) * .5)); if (T.h > (save.best.kite ?? 0) + 1) { save.best.kite = Math.round(T.h); G.dirty = true; } } if (T.down && T.f > .15) T.el = Math.max(T.el, .1);
  if (Math.hypot(I.x, I.y) < .1) G.yaw = dampAngle(G.yaw, T.A, 3, dt); rider.rotation.y = G.yaw; const pull = -1.5 - T.E * .8; fig.arm[1].rotation.set(pull, 0, -.12); fig.arm[1].e.rotation.x = -.15; fig.arm[0].rotation.set(pull + .35, 0, .3); fig.arm[0].e.rotation.x = -.7; if (I.hit.use) stow();
};

/* ---------- party balloons ---------- */
const most = () => K('bunch', 'more', 12, 8);
function popOne(why) { if (B.n < 1) return; B.n--; G.sfx('snap'); puff(P.x + (Math.random() - .5), P.y + 3.6, P.z + (Math.random() - .5), 4, 2, .14, COL[Math.floor(Math.random() * 8)]); if (why) G.say(why); }
function letFly() { for (let i = 0; i < B.n; i++) release(P.x + (Math.random() - .5) * 1.4, P.y + 3.2 + Math.random(), P.z + (Math.random() - .5) * 1.4); B.n = 0; }
MODES.bunch = dt => {
  if (I.b.blow && B.n < most()) { B.puff += dt / K('bunch', 'puff', .38, .75); if (B.puff >= 1) { B.puff = 0; B.n++; G.sfx('pop'); } } else if (!I.b.blow) B.puff = 0; else if (I.hit.blow) G.say('That’s as many as you can hold.'); if (I.hit.popone) popOne();
  if (!B.air) {
    foot(dt, { light: B.n > 1, j: K('bunch', 'hop', 1.35) }); if (G.mode !== 'bunch') return; if ((!G.ground && B.n > 1 && P.y > SEA) || B.n > 6) { B.air = true; B.t = 0; if (B.n > 6 && G.ground) G.vel.y = .4; }
  } else {
    windAt(P.x, P.y + 2, P.z, w); B.t += dt; const [fx, fz] = face(G.cam.yaw), sw = 2.4 * K('bunch', 'swim', 2.1), sl = K('bunch', 'sail', 1.4); G.vel.x = damp(G.vel.x, w.x * sl + (fx * I.y - fz * I.x) * sw, .9, dt); G.vel.z = damp(G.vel.z, w.z * sl + (fz * I.y + fx * I.x) * sw, .9, dt); G.vel.y = damp(G.vel.y, (B.n - 6) * (B.n > 6 ? 1.05 : 1.5) + w.up * .6, G.vel.y > (B.n - 6) * 1.5 ? .8 : 1.3, dt);
    if (I.hit.dash && has('bunch', 'dash') && B.n > 1) { B.n--; const m = Math.hypot(I.x, I.y) > .2 ? [fx * I.y - fz * I.x, fz * I.y + fx * I.x] : face(); G.vel.x += m[0] * 15; G.vel.z += m[1] * 15; G.vel.y += 3; G.sfx('rasp'); puff(P.x, P.y + 1.4, P.z, 6, 2, .2); gain('bunch', 1); }
    if (P.y > 650) G.vel.y = Math.min(G.vel.y, 0); P.addScaledVector(G.vel, dt); collide(P, .45, P.y, 4); const far = Math.hypot(P.x, P.z); if (far > 1700) { G.vel.x -= P.x / far * 8 * dt; G.vel.z -= P.z / far * 8 * dt; } gain('bunch', dt * .36);
    if (P.y > K('bunch', 'tough', 520, 290) && (B.pop -= dt) < 0) { B.pop = K('bunch', 'spare', 3.4, 1.7); popOne('They’re popping! The air is thin up here.'); }
    if (Math.hypot(I.x, I.y) > .2) G.yaw = dampAngle(G.yaw, G.cam.yaw + Math.atan2(-I.x, I.y), 5, dt); fig.pose('chute', dt, { x: 0, rate: 2 }); fig.arm[0].rotation.set(-.35 + sin(G.t * 1.4) * .15, 0, .45); rider.position.copy(P); rider.rotation.set(0, G.yaw, sin(G.t * 1.1) * .05);
    const g = groundAt(P.x, P.z, P.y); if (P.y <= g && G.vel.y <= 0) { const v = -G.vel.y; P.y = g; B.air = false; G.ground = true; G.vel.y = 0; if (B.t > 25) gain('bunch', 9); if (v > 7.6 && !has('bunch', 'soft')) return tumble(G.vel.x * .5, 2, G.vel.z * .5, 'Not enough balloons for a soft landing.'); if (v > 2.5) G.sfx('land'); } else if (P.y < SEA - .6) { stow(); P.y = SEA - 1; G.sfx('splash'); return G.say('Splash.'); }
    if (B.n < 2) { const hi = high(); stow(); if (hi > 20) return startFall(); G.ground = false; return; }
  }
  fig.arm[1].rotation.set(-3, 0, -.05); fig.arm[1].e.rotation.x = -.05; if (I.hit.use) { letFly(); const hi = high(), v = G.vel.clone(); stow(); G.vel.copy(v); if (hi > 20) return startFall(); G.ground = false; }
};
for (const m of ['hang', 'kite', 'bunch']) LIGHT.add(m);
export const flyingBag = () => (G.mode === 'hang' && H.air) || (G.mode === 'bunch' && B.air);
G.onTeleport = () => { H.air = B.air = false; H.off = 0; H.v = 0; if (G.mode === 'bunch') B.n = Math.min(B.n, 5); if (G.mode === 'kite') { T.L = Math.min(T.L, 14); T.el = .7; } };

/* ---------- other people's ---------- */
const R = rng(91), flyers = [[-250, 1052], [-120, 1058], [60, 1050], [215, 1052], [330, 1040], [FX(0), FZ(0)], [FX(1), FZ(1)], [52, -52]].map(([x, z], i) => { const y = heightAt(x, z), k = { L: 30 + R() * 34, az: 0, el: .8, p: new V3(x, y + 20, z), hx: x, hy: y + 1.6, hz: z, ph: R() * 9, tt: 0, trick: 'loop', next: 4 + R() * 9, m: diamond(KC[i % 4], 1.7), col: KC[i % 4][2] }; scene.add(k.m); k.who = { st: -1, x, z, y, yaw: 0, show: 1 }; people.push(k.who); return k; });
function FX(i) { return W.FIELD.x + [-62, 45][i]; } function FZ(i) { return W.FIELD.z + [-40, 62][i]; }
const ridge = [[150, -700, 190, 70, 1], [120, -560, 150, 48, -1], [-250, -120, 120, 45, 1], [600, -330, 135, 50, -1]].map(([x, z, y, r, d], i) => { const m = wing(...[[PAL.teal, PAL.cream, PAL.coral], [PAL.mustard, PAL.plum, PAL.cream], [PAL.blue, PAL.white, PAL.mustard], [PAL.red, PAL.cream, PAL.teal]][i], KC[i][0]); m.rotation.order = 'YXZ'; m.scale.setScalar(1.25); scene.add(m); return { m, x, z, y, r, d, a: R() * 6 }; });
const drifters = [[PAL.teal, PAL.cream, PAL.mustard], [PAL.blue, PAL.white, PAL.coral], [PAL.mustard, PAL.coral, PAL.cream], [PAL.red, PAL.cream, PAL.teal]].map((c, i) => { const m = MD.makeBalloon(...c); m.g.scale.setScalar(1.15); scene.add(m.g); return { m, x: (R() * 2 - 1) * 900, z: (R() * 2 - 1) * 900, y: 170 + i * 45, ph: R() * 6 }; });
let nextLoose = 3;
export const extra = []; // more things that draw strings (fishing lines)
export function skyTick(dt, eye) {
  const on = G.mode; hang.visible = on === 'hang'; kite.visible = on === 'kite'; bunchI.visible = on === 'bunch'; if (on !== 'hang') { hang.position.set(0, 2.4, .25); fig.pack.visible = !['dive', 'swim', 'lift', 'golf', 'putt', 'sport'].includes(on); }
  for (const k of flyers) { if ((k.next -= dt) < 0 && k.tt <= 0) { k.trick = ['loop', 'eight', 'dive'][Math.floor(Math.random() * 3)]; k.tt = TR[k.trick][0] * 1.4; k.next = 7 + Math.random() * 14; } kiteAim(k, dt, .5, .8); if (k.el < .5) k.el = .5; k.who.yaw = k.A; poseKite(k.m, k); if (Math.hypot(eye.x - k.hx, eye.z - k.hz) < 420) rig(k, 1.7, k.col, eye); }
  if (kite.visible) { poseKite(kite, T); kite.scale.setScalar(1 + clamp((T.L - 18) / 60, 0, 1.6)); rig(T, 1.15 * kite.scale.x, PAL.coral, eye); }
  for (const g of ridge) { g.a += g.d * dt * 12.5 / g.r; lean(g.y, l); const y = g.y + sin(G.t * .07 + g.r) * 28, x = g.x + l.x + sin(g.a) * g.r, z = g.z + l.z + cos(g.a) * g.r; g.m.position.set(x, Math.max(y, heightAt(x, z) + 30), z); g.m.rotation.set(.03, g.a + g.d * Math.PI / 2, -g.d * .32 + sin(G.t * 1.3 + g.r) * .04); }
  for (const b of drifters) { windAt(b.x, b.y, b.z, w2); b.x += w2.x * dt; b.z += w2.z * dt; const y = 215 + 65 * sin(G.t * .021 + b.ph * 3) + sin(G.t * .3 + b.ph) * 2; b.y = Math.max(y, heightAt(b.x, b.z) + 45); if (Math.hypot(b.x, b.z) > 1500) { b.x *= -.96; b.z *= -.96; } b.m.g.position.set(b.x, b.y, b.z); b.m.flame.visible = sin(G.t * .5 + b.ph * 5) > .75; }
  if ((nextLoose -= dt) < 0) { nextLoose = 5 + Math.random() * 9; const q = Math.random() > .5 ? [40, -40] : [W.FIELD.x, W.FIELD.z]; release(q[0] + Math.random() * 24 - 12, BASE + 2, q[1] + Math.random() * 24 - 12); }
  loose.forEach((b, i) => { if (b.on) { windAt(b.x, b.y, b.z, w2); b.x += w2.x * dt; b.z += w2.z * dt; b.y += (2.6 + sin(G.t * 2 + b.p) * .4) * dt; if (b.y > b.top) b.on = false; } const s = b.on ? 1 : 0; looseI.setMatrixAt(i, _m.compose(_p.set(b.x ?? 0, b.y ?? -50, b.z ?? 0), _q.identity(), _s.setScalar(s))); if (b.on && Math.hypot(eye.x - b.x, eye.z - b.z) < 160) strand((u, o) => o.set(b.x + sin(u * 4 + G.t * 2 + b.p) * .12 * u, b.y - .48 - u * 1.4, b.z + cos(u * 3 + G.t) * .1 * u), 0xfffaf0, .6, eye); }); looseI.instanceMatrix.needsUpdate = true;
  if (bunchI.visible) { // strings meet at the raised hand; the bunch leans with the air moving past it
    windAt(P.x, P.y + 3, P.z, w2); B.sway[0] = damp(B.sway[0], clamp((w2.x - G.vel.x) * .1, -1, 1), 3, dt); B.sway[1] = damp(B.sway[1], clamp((w2.z - G.vel.z) * .1, -1, 1), 3, dt); const hx = P.x - cos(G.yaw) * .27, hz = P.z + sin(G.yaw) * .27, hy = P.y + 1.95 + (B.air ? 0 : -.05);
    for (let i = 0; i < 12; i++) { const show = i < B.n ? 1 : i === B.n && B.puff > 0 ? B.puff : 0, a = i * 2.4, r = .28 + .2 * Math.sqrt(i) * 1.15, y = 1.75 + (i % 4) * .34 + sin(G.t * 1.7 + i) * .05, x = hx + sin(a) * r + B.sway[0] * y * .6, z = hz + cos(a) * r + B.sway[1] * y * .6; bunchI.setMatrixAt(i, _m.compose(_p.set(x, hy + y, z), _q.setFromAxisAngle(UP, a), _s.setScalar(show))); if (show) strand((u, o) => o.set(lerp(hx, x, u * u * .5 + u * .5), lerp(hy, hy + y - .45, u), lerp(hz, z, u * u * .5 + u * .5)), 0xfffaf0, .6, eye); } bunchI.instanceMatrix.needsUpdate = true;
  }
  for (const f of extra) f(dt, eye);
  endStrands();
}
