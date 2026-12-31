// Snow: the weather that brings it, the ski hill with its lift, runs, slalom and snow park, and the tracks you leave.
import { THREE, Builder, PAL, mat, matS, cover, sign, clamp, lerp, sstep, damp, wrap, rng } from './core.js';
import { winter, YR } from './season.js';
import * as W from './world.js';
import * as MD from './models.js';
import { gain } from './skills.js';
import { windAt } from './wind.js';
import './water.js'; // its teleport and gear hooks go on first
import { G, scene, rider, fig, roll, GEAR, RIDE, wear, teleport, puff, spots, MODES, save } from './play.js';
const { heightAt, groundAt, skiAt, SKI, SEA, addBox, addCyl, addRamp } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp, w = {}, R = rng(808);
const add = (o, x, y, z, yaw = 0) => { o.position.set(x, y, z); o.rotation.y = yaw; o.updateMatrixWorld(); o.matrixAutoUpdate = false; scene.add(o); return o; };
export const slides = () => G.mode === 'roll' && !!GEAR[G.gear].slide;

/* ---------- weather ---------- */
export const snow = { fall: 0, t: 8, on: false, here: 0 }; // fall: how hard it's snowing, t: time until it starts or stops
const setting = () => save.opt.snow ?? 'Sometimes'; // Sometimes: on low ground, only in winter
function weatherTick(dt) {
  const s = setting(); if (s === 'Sometimes') { if (!winter()) { snow.on = false; snow.t = 9; } else if ((snow.t -= dt) < 0) { snow.on = !snow.on; snow.t = snow.on ? 150 + Math.random() * 80 : 70 + Math.random() * 70; if (G.mode !== 'title') G.say(snow.on ? 'It’s starting to snow.' : 'The snow is stopping.'); } } else { snow.on = s === 'Always'; snow.t = Math.min(snow.t, 30); }
  const want = !snow.on ? 0 : s === 'Always' ? .65 + .35 * sin(G.t / 47) : 1; snow.fall = damp(snow.fall, want, s === 'Never' ? 1.5 : .16, dt);
  cover.value = clamp(cover.value + (snow.fall > .35 ? snow.fall / 70 : s === 'Never' ? -1 / 6 : s === 'Sometimes' && winter() ? 0 : -1 / 40) * dt);
}
const NF = 2200, fg = new THREE.BufferGeometry(), seed = new Float32Array(NF * 4), dummy = new Float32Array(NF * 3); for (let i = 0; i < NF * 4; i++) seed[i] = Math.random();
fg.setAttribute('position', new THREE.BufferAttribute(dummy, 3)); fg.setAttribute('s', new THREE.BufferAttribute(seed, 4)); fg.setAttribute('q', new THREE.BufferAttribute(Float32Array.from({ length: NF }, () => Math.random()), 1));
const drift = new V3(), fm = new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, uniforms: { uC: { value: new V3() }, uD: { value: drift }, uT: { value: 0 }, uN: { value: 0 }, uS: { value: 800 } },
  vertexShader: `attribute vec4 s;attribute float q;uniform vec3 uC,uD;uniform float uT,uN,uS;varying float a;
    void main(){vec3 B=vec3(64.,40.,64.),p=s.xyz*B+uD*(.75+.5*s.w);p.x+=sin(uT*1.4+s.w*40.)*.7;p.z+=cos(uT*1.1+s.y*40.)*.7;p=mod(p-uC,B)-B*.5+uC;
      vec4 m=viewMatrix*vec4(p,1.);float d=-m.z;gl_Position=q<uN&&d>.7?projectionMatrix*m:vec4(2.,2.,2.,1.);gl_PointSize=clamp(uS*(.09+.1*s.w)/max(d,.1),2.2,34.);a=smoothstep(.7,2.5,d)*(1.-smoothstep(24.,32.,d)*.8);}`,
  fragmentShader: 'varying float a;void main(){float r=length(gl_PointCoord-.5)*2.;if(r>1.)discard;gl_FragColor=vec4(mix(vec3(1.),vec3(.66,.75,.88),smoothstep(.5,.95,r)),a*(1.-smoothstep(.9,1.,r)*.5));}'
}), flakes = new THREE.Points(fg, fm); flakes.frustumCulled = false; flakes.renderOrder = 6; scene.add(flakes);
const dull = new THREE.Color(0xe1e6ee);
function flakesTick(dt, cam, px) {
  const p = cam.position, d = W.skiR(p.x, p.z), high = Math.max(clamp((p.y - 170) / 70) * (1 - sstep(330, 420, p.y)), (1 - sstep(380, 520, d)) * (1 - sstep(260, 340, p.y)), (1 - sstep(170, 260, Math.hypot(p.x - W.LAKE.x, p.z - W.LAKE.z))) * (1 - sstep(260, 340, p.y))); snow.here = Math.max(snow.fall * (1 - sstep(420, 560, p.y)), setting() === 'Never' ? 0 : high * .3); // it snows a little on high ground even on clear days
  const below = p.y < SEA; flakes.visible = snow.here > .02 && !below; windAt(p.x, p.y, p.z, w); drift.x += w.x * .8 * dt; drift.z += w.z * .8 * dt; drift.y -= 2.3 * dt; fm.uniforms.uC.value.copy(p); fm.uniforms.uT.value = G.t; fm.uniforms.uN.value = snow.here; fm.uniforms.uS.value = px;
  if (!below) { const f = snow.fall * (1 - sstep(420, 560, p.y)); scene.fog.color.copy(YR.haze).lerp(dull, f * .92); scene.fog.near = lerp(700, 90, f); scene.fog.far = lerp(3000, 1150, f); W.grey.value = f * .9; }
}

/* ---------- tracks in the snow ---------- */
const TN = 420, tp = new Float32Array(TN * 2 * 18), tg = new THREE.BufferGeometry(); tg.setAttribute('position', new THREE.BufferAttribute(tp, 3).setUsage(THREE.DynamicDrawUsage)); const tracks = new THREE.Mesh(tg, new THREE.MeshBasicMaterial({ color: 0xc3d2e8, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -40 })); tracks.frustumCulled = false; scene.add(tracks);
let ti = 0, tl = null;
function tracksTick() {
  if (!slides() || roll.air || roll.grind || roll.v < .3 && roll.v > -.3 || W.surf.k !== 5) { if (roll.air || !slides()) tl = null; return; }
  const q = G.gear, fx = sin(G.yaw), fz = cos(G.yaw), y = (x, z) => groundAt(x, z, P.y + .5) + .035, here = (o, hw) => [P.x + fz * (o + hw), P.z - fx * (o + hw), P.x + fz * (o - hw), P.z - fx * (o - hw)], L = q === 'board' ? [here(0, roll.carve ? .06 : .13)] : [here(.12, .05), here(-.12, .05)], m = tl && Math.hypot(P.x - tl.x, P.z - tl.z);
  if (tl && m < .55) return; if (tl && m < 3) for (let i = 0; i < 2; i++) { const a = tl.L[i], b = L[i], o = (ti * 2 + i) * 18; if (!a || !b) { tp.fill(0, o, o + 18); continue; } const A = [a[0], y(a[0], a[1]), a[1]], B = [a[2], y(a[2], a[3]), a[3]], C = [b[0], y(b[0], b[1]), b[1]], D = [b[2], y(b[2], b[3]), b[3]]; tp.set([...A, ...B, ...C, ...C, ...B, ...D], o); tp.set([...A, ...C, ...B, ...C, ...D, ...B], o); }
  if (tl && m < 3) { ti = (ti + 1) % TN; tg.attributes.position.needsUpdate = true; } tl = { x: P.x, z: P.z, L };
}
tracks.material.side = THREE.DoubleSide;

/* ---------- lodge, signs, run markers, snow park ---------- */
const yaw = SKI.yaw, up = yaw + Math.PI, at = (u, v) => { const [x, z] = skiAt(u, v); return { x, z, y: heightAt(x, z) }; };
export const kick = (path, d, len, h, wd, pow, off = 0) => { // a snow jump part way down a run
  const p = path.at(d), y1 = Math.atan2(p.tx, p.tz), x = p.x + p.tz * off, z = p.z - p.tx * off, bx = x - sin(y1) * len / 2, bz = z - cos(y1) * len / 2, y = heightAt(bx, bz), o = addRamp(x, z, y1, len, wd, h, pow, y); o.k = 5; const fallen = y - heightAt(x + sin(y1) * len / 2, z + cos(y1) * len / 2) + 1, pts = [[len / 2, -Math.max(fallen, .5)], [-len / 2, -.6], [-len / 2, 0]]; for (let i = 1; i <= 6; i++) pts.push([-len / 2 + len * i / 6, h * Math.pow(i / 6, pow)]); add(new Builder().prism(0xe8eefa, pts, wd).box(0xf28a3a, 0, h + .02, len / 2 - .12, wd, .05, .22).mesh(mat), x, y, z, y1); return { x, z, y1, y: y + h }; };
export const POLES = []; // every pole you can curve around
{
  const l = at(402, -64), b = new Builder().box(PAL.wood, 0, 2.2, 0, 17, 5.6, 9).box(0x8d5a34, 0, .4, 0, 17.4, 1.4, 9.4).prism(PAL.brick, [[-6.2, 0], [0, 4.6], [6.2, 0]], 19, 0, 4.9, 0).box(PAL.dark, 0, 1.3, -4.56, 2.2, 2.7, .15).box(PAL.white, 5.5, 8.6, 1.5, 1.4, 3.6, 1.4).box(PAL.wood, 0, .12, -6.6, 17, .35, 4.4); for (const x of [-6, -3.4, 3.4, 6]) b.box(0xffdf9a, x, 2.4, -4.56, 1.7, 1.6, .15); for (let i = 0; i < 9; i++) b.box(PAL.cream, -8 + i * 2, .85, -8.7, .14, 1.1, .14); b.box(PAL.cream, 0, 1.4, -8.7, 16.4, .14, .18);
  add(b.mesh(matS), l.x, l.y, l.z, yaw); addBox(l.x, l.z, 8.6, 4.6, l.y - 2, l.y + 8, yaw); const s = sign('SKI HILL', 8, 1.7, '#1f4fa3'); add(s, l.x - sin(yaw) * 4.8, l.y + 4.6, l.z - cos(yaw) * 4.8, up);
  const B = new Builder(); // poles down both edges of every run, in the run's colour; curve around one for experience
  for (const r of W.runs) for (let d = 14; d < r.len - 8; d += 24) { const p = r.at(d); for (const e of [-1, 1]) { const x = p.x + p.tz * e * (r.w / 2 - 1), z = p.z - p.tx * e * (r.w / 2 - 1), y = heightAt(x, z); if (W.runs.some(q => q !== r && q.nearest(x, z).d < q.w / 2 - 3)) continue; POLES.push({ x, z }); B.rod(r.col, x, y - .3, z, x, y + 1.7, z, .055, 5).cyl(PAL.white, x, y + 1.35, z, .075, .22, 0, 0, 0, 6); } }
  // snow park: three kickers, two rails and a quarter pipe to finish
  const pk = W.runs[2];
  kick(pk, 92, 6, 1.1, 8, 1.3); kick(pk, 168, 7, 1.7, 8, 1.35); kick(pk, 244, 7.5, 2.2, 8, 1.4);
  for (const [d, off, len, h] of [[128, 5, 13, .55], [206, -5, 15, .6], [282, 5, 16, .75]]) { const a = pk.at(d), c = pk.at(d + len), ax = a.x + a.tz * off, az = a.z - a.tx * off, bx = c.x + c.tz * off, bz = c.z - c.tx * off; W.rail3(B, ax, heightAt(ax, az) + h, az, bx, heightAt(bx, bz) + h, bz, 0xf28a3a); }
  const q = at(424, 40), qy = yaw, o = addRamp(q.x, q.z, qy, 7, 26, 3, 1.9, q.y - .1); o.k = 5; const pts = [[3.5, -1], [-3.5, -1], [-3.5, 0]]; for (let i = 1; i <= 9; i++) pts.push([-3.5 + 7 * i / 9, 3 * Math.pow(i / 9, 1.9)]); add(new Builder().prism(0xe8eefa, pts, 26).box(0xf28a3a, 0, 3.02, 3.4, 26, .05, .22).mesh(mat), q.x, q.y - .1, q.z, qy);
  add(B.mesh(mat), 0, 0, 0);
  W.runs.forEach((r, i) => { const p = r.at(16), s = sign(r.title.toUpperCase(), 5.4, 1.15, ['#2f9e6e', '#3f7fd0', '#d9702a', '#2a1e3d'][i]), a = Math.atan2(p.tx, p.tz), x = p.x + p.tz * (r.w / 2 - 3.6), z = p.z - p.tx * (r.w / 2 - 3.6), y = heightAt(x, z); add(s, x, y + 2.3, z, a + Math.PI); const back = new Builder().rod(PAL.wood, -2.3, -2.6, .1, -2.3, .5, .1, .08).rod(PAL.wood, 2.3, -2.6, .1, 2.3, .5, .1, .08).box(PAL.wood, 0, 0, .06, 5.4, 1.15, .06).mesh(); add(back, x + p.tx * .02, y + 2.3, z + p.tz * .02, a); });
}
// racks at both ends of the lift: help yourself
const rackB = new Builder(), racks = [['ski', 'Put on skis', 0], ['board', 'Ride a snowboard', 5], ['sled', 'Grab a sled', 10]];
for (const [u, v0] of [[394, -40], [6, 4]]) for (const [g, label, dv] of racks) {
  const p = at(u, v0 + dv), m = new THREE.Group(), b = new Builder().rod(PAL.wood, -1.3, 0, 0, -1.3, 1.3, 0, .07).rod(PAL.wood, 1.3, 0, 0, 1.3, 1.3, 0, .07).rod(PAL.wood, -1.3, 1.15, 0, 1.3, 1.15, 0, .06);
  if (g === 'ski') for (let i = 0; i < 5; i++) b.box([PAL.red, PAL.blue, PAL.mustard, PAL.teal, PAL.plum][i], -1 + i * .5, .85, -.12, .1, 1.7, .04, .12, 0, 0).box([PAL.red, PAL.blue, PAL.mustard, PAL.teal, PAL.plum][i], -.87 + i * .5, .85, -.12, .1, 1.7, .04, .12, 0, 0); else if (g === 'board') for (let i = 0; i < 4; i++) b.box([PAL.teal, PAL.coral, PAL.mustard, PAL.plum][i], -.95 + i * .63, .78, -.14, .28, 1.5, .05, .14, 0, 0); else for (let i = 0; i < 2; i++) b.box(PAL.wood, -.65 + i * 1.3, .72, -.2, .48, 1.2, .06, .2, 0, 0).box(PAL.red, -.87 + i * 1.3, .7, -.12, .04, 1.3, .1, .2, 0, 0).box(PAL.red, -.43 + i * 1.3, .7, -.12, .04, 1.3, .1, .2, 0, 0);
  add(b.mesh(), p.x, p.y, p.z, yaw); spots.push({ x: p.x, z: p.z, y: p.y, r: 2.4, label, on: () => G.gear !== g, go() { const y = u < 50 ? yaw : up; wear(g); G.yaw = G.cam.yaw = y; G.say(g === 'sled' ? 'Point it downhill. Pull back to drag your heels.' : 'Point downhill for speed. Turn across the slope or pull back to slow down.'); } });
}

/* ---------- chairlift ---------- */
const A = at(384, 26), Z = at(10, 22), LL = Math.hypot(Z.x - A.x, Z.z - A.z), NT = 7, cable = Array.from({ length: NT + 1 }, (_, i) => { const t = i / NT, x = lerp(A.x, Z.x, t), z = lerp(A.z, Z.z, t); return { x, z, g: heightAt(x, z), y: heightAt(x, z) + (i === 0 || i === NT ? 5.4 : 9.5) }; }), lx = cos(yaw), lz = -sin(yaw); // lx, lz: across the line
const cableY = t => { const f = clamp(t) * NT, i = Math.min(NT - 1, Math.floor(f)); return lerp(cable[i].y, cable[i + 1].y, f - i) - sin((f - i) * Math.PI) * .7; };
{
  const B = new Builder(); cable.forEach((c, i) => { const end = i === 0 || i === NT; if (end) { B.box(PAL.coral, c.x, c.y + .5, c.z, 7.4, 1.3, 5.4, 0, yaw, 0).box(PAL.white, c.x, c.y + 1.35, c.z, 7.9, .4, 5.9, 0, yaw, 0).cyl(PAL.dark, c.x, (c.y + c.g) / 2, c.z, .55, c.y - c.g + 1).cyl(PAL.steel, c.x, c.y - .3, c.z, 2.5, .22, 0, 0, 0, 16); addCyl(c.x, c.z, .6, c.g - 1, c.y); } else { B.cyl(PAL.steel, c.x, (c.y + c.g) / 2 - .3, c.z, .32, c.y - c.g + 1.6, 0, 0, 0, 8, .7).box(PAL.steel, c.x, c.y + .25, c.z, 5.8, .3, .35, 0, yaw, 0); for (const s of [-1, 1]) B.box(PAL.mustard, c.x + lx * 2.5 * s, c.y + .05, c.z + lz * 2.5 * s, .3, .3, 1.4, 0, yaw, 0); addCyl(c.x, c.z, .36, c.g - 1, c.y); } });
  for (const s of [-1, 1]) for (let i = 0; i < NT * 6; i++) { const p = t => [lerp(A.x, Z.x, t) + lx * 2.5 * s, cableY(t), lerp(A.z, Z.z, t) + lz * 2.5 * s]; B.rod(PAL.dark, ...p(i / NT / 6), ...p((i + 1) / NT / 6), .045, 4); } add(B.mesh(matS), 0, 0, 0);
}
const chairG = new Builder().rod(PAL.dark, 0, 0, 0, 0, -.5, -.36, .035).rod(PAL.dark, 0, -.5, -.36, 0, -1.7, -.4, .035).rod(PAL.dark, -.7, -1.7, -.4, .7, -1.7, -.4, .03).box(PAL.mustard, 0, -2.25, .05, 1.5, .08, .56).box(PAL.mustard, 0, -1.92, -.3, 1.5, .58, .07, -.12, 0, 0).rod(PAL.dark, .72, -1.7, -.4, .72, -2.25, .3, .03).rod(PAL.dark, -.72, -1.7, -.4, -.72, -2.25, .3, .03).rod(PAL.dark, .72, -1.86, -.2, .72, -1.9, .44, .025).rod(PAL.dark, -.72, -1.86, -.2, -.72, -1.9, .44, .025).rod(PAL.dark, -.72, -1.9, .44, .72, -1.9, .44, .03).build(); // you face +z, so the back is at -z and the lap bar in front
const NC = 20, chairs = new THREE.InstancedMesh(chairG, mat, NC); chairs.castShadow = true; chairs.frustumCulled = false; scene.add(chairs);
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(0, 0, 0, 'YXZ'), _p = new V3(), one = new V3(1, 1, 1), nil = new V3(1e-4, 1e-4, 1e-4), UP = new V3(0, 1, 0), col = new THREE.Color();
const lift = { s: 0, on: false, d: 0, gear: null }, SPD = 7;
const chairAt = (s, o) => { s = ((s % (2 * LL)) + 2 * LL) % (2 * LL); const down = s > LL, t = down ? 2 - s / LL : s / LL, side = down ? 1 : -1; o.x = lerp(A.x, Z.x, t) + lx * 2.5 * side; o.z = lerp(A.z, Z.z, t) + lz * 2.5 * side; o.y = cableY(t); o.yaw = down ? yaw : up; o.t = t; o.down = down; return o; }, ch = {};
spots.push({ x: A.x - lx * 2.5, z: A.z - lz * 2.5, y: A.y, r: 5.5, label: 'Ride the lift up', go() { const gear = G.mode === 'roll' ? G.gear : null; wear(null); if (gear) { fig.gear(gear); if (gear === 'ski') fig.helmet.visible = true; } const k = 2 * LL / NC; Object.assign(lift, { on: true, d: 3, gear, base: Math.round((lift.s - 3) / k) * k }); lift.s = lift.base + 3; G.mode = 'lift'; G.yaw = up; G.cam.free = 0; G.sfx('door'); if (!lift.told) { lift.told = 1; G.say('Enjoy the view, or tap Skip to go straight to the top.'); } } });
spots.push({ x: Z.x - lx * 6, z: Z.z - lz * 6, y: Z.y, r: 4, label: 'Take the lift down', on: () => G.mode === 'foot', go() { teleport(A.x + lx * 6, A.z + lz * 6, yaw); G.sfx('chime'); } });
MODES.lift = dt => {
  lift.d += SPD * dt; if (I.hit.skip) lift.d = LL; chairAt(lift.d, ch); P.set(ch.x, ch.y - 2.72, ch.z); G.yaw = up; fig.pose('sit', dt, {}); rider.position.set(ch.x, ch.y - 2.72, ch.z); rider.rotation.set(0, up, 0); rider.visible = true;
  if (lift.d >= LL - 2) { const p = at(4, 0), g = lift.gear; lift.on = false; wear(null); teleport(p.x, p.z, yaw); if (g) wear(g); G.yaw = G.cam.yaw = yaw; G.sfx('chime'); G.say(g ? 'Green is easy, blue is faster, orange has jumps, black is steep.' : 'Racks up here have skis, snowboards and sleds.'); }
};

/* ---------- slalom ---------- */
const blue = W.runs[1], gates = []; for (let i = 0, d = 38; d < blue.len - 40; i++, d += 25) { const p = blue.at(d), s = i % 2 ? 1 : -1, x = p.x + p.tz * 5.5 * s, z = p.z - p.tx * 5.5 * s; gates.push({ x, z, tx: p.tx, tz: p.tz, y: heightAt(x, z), c: i % 2 ? PAL.blue : PAL.red }); }
{ const p = blue.at(blue.len - 26); gates.push({ x: p.x, z: p.z, tx: p.tx, tz: p.tz, y: heightAt(p.x, p.z), c: PAL.mustard, end: true }); }
{ const B = new Builder(); for (const g of gates) { const hw = g.end ? 6 : 3; for (const s of [-1, 1]) { const x = g.x + g.tz * hw * s, z = g.z - g.tx * hw * s, y = heightAt(x, z); POLES.push({ x, z }); B.rod(g.c, x, y - .3, z, x, y + 2, z, .05, 6); if (!g.end) B.box(g.c, x + g.tz * .45 * s, y + 1.45, z - g.tx * .45 * s, .9, .7, .04, 0, Math.atan2(g.tx, g.tz), 0); } if (g.end) { const y = g.y + 4.2; for (const s of [-1, 1]) B.rod(PAL.dark, g.x + g.tz * 6 * s, g.y - .5, g.z - g.tx * 6 * s, g.x + g.tz * 6 * s, y, g.z - g.tx * 6 * s, .1); B.box(PAL.red, g.x, y, g.z, 12.2, 1.1, .2, 0, Math.atan2(g.tx, g.tz), 0); for (let i = 0; i < 12; i++) B.box(i % 2 ? PAL.white : PAL.ink, g.x + g.tz * (i - 5.5), y - .8, g.z - g.tx * (i - 5.5), 1, .5, .2, 0, Math.atan2(g.tx, g.tz), 0); } } add(B.mesh(), 0, 0, 0); }
export const SL = { on: false, t: 0, i: 0, miss: 0, cd: 0, n: gates.length, gates }, MEDAL = [[25, 'Gold', 150], [30, 'Silver', 100], [40, 'Bronze', 50]];
const S0 = blue.at(14); spots.push({ x: S0.x, z: S0.z, get y() { return heightAt(S0.x, S0.z); }, r: 7, label: 'Start the slalom', on: () => slides() && !SL.on && !roll.air && roll.v < 9, go() { Object.assign(SL, { on: true, t: 0, i: 0, miss: 0, cd: 2.6, last: 9 }); teleport(S0.x, S0.z, Math.atan2(S0.tx, S0.tz)); } });
/* ---------- gates and poles pay out on every run, race or no race ---------- */
const paid = (what, n, more = '') => gain(G.gear, n, [what, more]);
export const ST = { gates: 0, last: 0, pole: -9 }; let px0 = 0, pz0 = 0;
function markers() {
  const now = G.t, jump = Math.hypot(P.x - px0, P.z - pz0) > 4; if (G.mode !== 'roll' || !slides() || SL.cd > 0 || W.skiR(P.x, P.z) > 520) { px0 = P.x; pz0 = P.z; return; } if (jump || now - ST.last > 9) ST.gates = 0;
  if (!jump) for (const g of gates) { // did this step cross the line between two poles?
    const f0 = (px0 - g.x) * g.tx + (pz0 - g.z) * g.tz, f1 = (P.x - g.x) * g.tx + (P.z - g.z) * g.tz; if ((f0 < 0) === (f1 < 0)) continue; const l = Math.abs((P.x - g.x) * g.tz - (P.z - g.z) * g.tx), hw = g.end ? 6.2 : 3.2;
    if (l < hw) { if (now - (g.at ?? -99) < 3) continue; g.at = now; ST.gates++; ST.last = now; paid(g.end ? 'Finish gate!' : 'Gate!', ST.gates > 2 ? 2 : 1, ST.gates > 1 ? `, ${ST.gates} in a row` : ''); G.sfx('tick2'); } else if (l < 11) ST.gates = 0; }
  for (const q of POLES) { // curving around a pole: it has to stay on the inside of your turn
    const dx = P.x - q.x, dz = P.z - q.z, d2 = dx * dx + dz * dz; if (d2 > 50 || jump) { q.on = false; continue; } const a = Math.atan2(dx, dz); if (!q.on) { Object.assign(q, { on: true, a, yaw: G.yaw, swept: 0, turned: 0, near: 99 }); continue; }
    q.swept += wrap(a - q.a); q.turned += wrap(G.yaw - q.yaw); q.a = a; q.yaw = G.yaw; q.near = Math.min(q.near, d2); if (roll.air || roll.v < 2.5) continue;
    if (q.near < 20 && Math.abs(q.swept) > 1.3 && Math.abs(q.turned) > .6 && q.swept * q.turned > 0 && now - ST.pole > .9 && now - (q.at ?? -99) > 5) { q.at = ST.pole = now; const tight = Math.abs(q.turned) > 1.35 || q.near < 2.6; paid(tight ? 'Tight turn!' : 'Around the pole!', tight ? 2 : 1); G.sfx('tick2'); q.on = false; }
  }
  px0 = P.x; pz0 = P.z;
}
function slalomTick(dt) { markers(); race(dt); }
function race(dt) {
  if (!SL.on) return; if (!['roll', 'tumble'].includes(G.mode) || (G.mode === 'roll' && !slides())) { SL.on = false; G.target = null; return G.say('Slalom stopped.'); }
  if (SL.cd > 0) { SL.cd -= dt; const n = Math.ceil(SL.cd / .85); if (n !== SL.last) { SL.last = n; G.big(n > 0 ? String(n) : 'Go', n > 0 ? 'Pass between each pair of poles' : 'Two seconds added for every gate you miss'); G.sfx(n > 0 ? 'tick2' : 'win'); } P.set(S0.x, heightAt(S0.x, S0.z), S0.z); roll.v = 0; roll.lastY = P.y; return; }
  SL.t += dt; const g = gates[SL.i], dx = P.x - g.x, dz = P.z - g.z, f = dx * g.tx + dz * g.tz, l = dx * g.tz - dz * g.tx; G.target = { x: g.x, z: g.z, y: g.y };
  if (f >= 0 && f < 30) { const ok = Math.abs(l) < (g.end ? 14 : 3.6); if (ok) G.sfx('tick2'); else { SL.miss++; SL.t += 2; G.say('Missed a gate. Two seconds added.'); G.sfx('bad'); } if (++SL.i >= gates.length) finish(); }
  if (SL.on && (SL.t > 180 || W.skiR(P.x, P.z) > 460)) { SL.on = false; G.target = null; G.say('Slalom stopped.'); }
}
function finish() {
  SL.on = false; G.target = null; G.scored?.('slalomT', +SL.t.toFixed(1)); const t = +SL.t.toFixed(1), was = save.best.slalomT, m = MEDAL.findIndex(x => t <= x[0]), won = m < 0 ? 9 : m, had = 3 - (save.best.slalomM ?? 0), q = G.gear; if (!was || t < was) save.best.slalomT = t; // lower is better, so the save merge keeps the smaller one
  let prize = 0; if (won < had) { for (let i = had - 1; i >= won; i--) prize += MEDAL[i][2]; save.best.slalomM = 3 - won; G.onPrize?.(prize); } gain(q, 22 + (m < 0 ? 0 : (3 - m) * 8) - SL.miss * 3); G.dirty = true;
  G.big(`${t.toFixed(1)} seconds${m < 0 ? '' : `: ${MEDAL[m][1].toLowerCase()}`}`, `${SL.miss ? `${SL.miss} missed. ` : 'Every gate made. '}${prize ? `You win $${prize}.` : was && t < was ? 'That’s your best.' : m === 0 ? '' : `${MEDAL[m < 0 ? 2 : m - 1][1]} needs ${MEDAL[m < 0 ? 2 : m - 1][0]} s.`}`); G.sfx('win');
}

/* ---------- everyone else on the hill ---------- */
const NS = 9, bodies = new THREE.InstancedMesh(MD.skierGeo(), mat, NS + 8); bodies.castShadow = true; bodies.frustumCulled = false; scene.add(bodies);
for (let i = 0; i < NS + 8; i++) bodies.setColorAt(i, col.set([PAL.coral, PAL.teal, PAL.mustard, PAL.blue, PAL.plum, PAL.cream, PAL.red][i % 7]));
const folk = Array.from({ length: NS }, (_, i) => ({ r: W.runs[[0, 1, 0, 1, 0, 3, 1, 0, 2][i]], s: R() * 380, v: 6 + R() * 4, ph: R() * 6, a: 4 + R() * 6, yaw: 0, off: 0 }));
function folkTick(dt) {
  const far = W.skiR(P.x, P.z) > 1100 && G.mode !== 'title'; chairs.visible = bodies.visible = !far; if (lift.on && G.mode !== 'lift') lift.on = false; if (lift.on) lift.s = lift.base + lift.d; else lift.s += SPD * dt; if (far) return;
  for (let i = 0; i < NC; i++) { chairAt(lift.s + i * 2 * LL / NC, ch); chairs.setMatrixAt(i, _m.compose(_p.set(ch.x, ch.y, ch.z), _q.setFromEuler(_e.set(sin(G.t * 1.2 + i) * .03, ch.yaw, 0)), one)); if (i < 8) { const k = i % 2 === 0 && !ch.down && !(lift.on && Math.hypot(P.x - ch.x, P.z - ch.z) < 4); bodies.setMatrixAt(NS + i, _m.compose(_p.set(ch.x, ch.y - 2.95, ch.z), _q.setFromAxisAngle(UP, ch.yaw), k ? one : nil)); } } chairs.instanceMatrix.needsUpdate = true;
  folk.forEach((f, i) => { const o = f.r.at(f.s), d = Math.hypot(o.x - P.x, o.z - P.z), stop = d < 5 && G.mode !== 'fly'; f.s += f.v * (stop ? .25 : 1) * dt; if (f.s > f.r.len - 6) { f.s = 8 + R() * 10; f.v = 6 + R() * 4; } const off = sin(f.s / 13 + f.ph) * f.a, x = o.x + o.tz * off, z = o.z - o.tx * off, sl = cos(f.s / 13 + f.ph) * f.a / 13, y = heightAt(x, z), a = Math.atan2(o.tx + o.tz * sl, o.tz - o.tx * sl), pit = Math.atan((y - heightAt(x + sin(a), z + cos(a)))); bodies.setMatrixAt(i, _m.compose(_p.set(x, y, z), _q.setFromEuler(_e.set(pit, a, -sin(f.s / 13 + f.ph) * -.25)), one)); }); bodies.instanceMatrix.needsUpdate = true;
}
export function snowTick(dt, cam, px) { weatherTick(dt); flakesTick(dt, cam, px); folkTick(dt); tracksTick(); }
export const slalomStep = slalomTick;
export const SPOT = { ski: [...skiAt(386, -16), up], skitop: [...skiAt(6, -4), yaw] };
G.onTeleport = (was => () => { was(); tl = null; if (SL.on && SL.cd <= 0) { SL.on = false; G.target = null; } })(G.onTeleport);
export const settle = () => { if (save.opt.snow === 'Always' || setting() === 'Sometimes' && winter()) { cover.value = 1; snow.fall = .6; snow.on = true; snow.t = 60; } }; // once your settings have loaded
