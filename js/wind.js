// The wind. One field covers the whole island: it wanders over minutes, gusts, strengthens and turns with height,
// is sheltered near the ground, and rides up the windward side of hills and sinks behind them.
import { THREE, clamp, lerp, sstep } from './core.js';
import * as W from './world.js';
const sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3;

export const air = { t: 600 + Math.random() * 5000, a: 0, s: 6, power: 1, season: 1, heat: 1 };
const base = () => { const t = air.t; air.a = .9 + t / 900 + .8 * sin(t / 240) + .25 * sin(t / 95); air.s = 6.5 + 1.9 * sin(t / 71 + 1) + 1 * sin(t / 29); };
base();
const H = (x, z) => Math.max(W.heightAt(x, z), W.SEA);
// x, z: metres per second the air moves; up: rising or sinking air; a: heading it blows toward; s: speed; q: gustiness
export function windAt(x, y, z, o = {}) {
  const g = H(x, z), h = Math.max(0, y - g), t = air.t, q = sin(x / 130 + t * .5 + sin(z / 90)) * sin(z / 110 - t * .37);
  let s = air.s * (.36 + .5 * Math.sqrt(clamp(h / 90)) + Math.min(Math.max(y, 0), 800) / 1300) * (1 + .32 * q); if (y < W.BASE + 32 && Math.hypot(x, z) < 230) s *= .6; s *= air.power;
  const a = air.a + Math.min(Math.max(y - W.BASE, 0), 600) / 450 * 4.7 + .2 * sin(x / 170 + z / 140 + t * .23);
  o.a = a; o.s = s; o.q = q; o.x = sin(a) * s; o.z = cos(a) * s; o.up = 0;
  if (h < 320) { const e = 32, d = (o.x * (H(x + e, z) - H(x - e, z)) + o.z * (H(x, z + e) - H(x, z - e))) / (2 * e); o.up = clamp(d * (d > 0 ? .95 : .5) * Math.exp(-h / 90), -3, 5); }
  return o;
}
// thermals lean downwind as they rise
export function lean(y, o) { const k = Math.min(75, air.s * air.power * 9) * clamp(y / 470, 0, 1.4), a = air.a + 2.4; o.x = sin(a) * k; o.z = cos(a) * k; return o; }
export function thermalAt(x, y, z, top) { const l = lean(y, _l); let m = 0; if (y < top) for (const t of W.thermals) { const d = Math.hypot(x - t.x - l.x, z - t.z - l.z); if (d < t.r) m = Math.max(m, 6.5 * air.heat * (1 - (d / t.r) ** 2) * (1 - sstep(top - 40, top, y))); } return m; }
const _l = {}, _w = {};

/* ---------- wisps: short ribbons of air that ride the wind, brightest at the front ---------- */
const N = 64, SEG = 20, P = new Float32Array(N * SEG * 6), A = new Float32Array(N * SEG * 2), E = new Float32Array(N * SEG * 2), I = [];
for (let i = 0; i < N; i++) for (let k = 0; k < SEG; k++) { const v = (i * SEG + k) * 2; E[v] = 1; E[v + 1] = -1; if (k < SEG - 1) I.push(v, v + 1, v + 2, v + 2, v + 1, v + 3); }
const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.BufferAttribute(P, 3).setUsage(THREE.DynamicDrawUsage)); geo.setAttribute('alpha', new THREE.BufferAttribute(A, 1).setUsage(THREE.DynamicDrawUsage)); geo.setAttribute('edge', new THREE.BufferAttribute(E, 1)); geo.setIndex(I);
export const wisps = new THREE.Mesh(geo, new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, side: THREE.DoubleSide,
  vertexShader: 'attribute float alpha,edge;varying float a,e;void main(){a=alpha;e=edge;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
  fragmentShader: 'varying float a,e;void main(){float r=abs(e);vec3 c=mix(vec3(1.),vec3(.36,.55,.74),smoothstep(.45,.75,r));gl_FragColor=vec4(c,a*(1.-smoothstep(.85,1.,r)*.6)*mix(1.,.55,smoothstep(.5,.8,r)));}'
}));
wisps.frustumCulled = false; wisps.renderOrder = 5; wisps.visible = false;
const L = Array.from({ length: N }, () => ({ p: new Float32Array(SEG * 3), life: 0, max: 1, ph: 0, amp: 0, age: 0, acc: 0, wait: Math.random() * 1.5 }));
const side = new V3(), tan = new V3(), eye = new V3(); let on = 0;
export function blow(dt, show, c, vel, tall, cam, view = 0) { // c: centre, vel: how the craft is moving, tall: spread up and down, view: where the camera looks
  on = clamp(on + (show ? dt * 1.5 : -dt * 1.5)); wisps.visible = on > 0; if (!wisps.visible) return;
  for (let i = 0; i < N; i++) {
    const w = L[i], p = w.p;
    if (w.life <= 0) {
      if ((w.wait -= dt) > 0 || !show) { for (let k = 0; k < SEG; k++) A[(i * SEG + k) * 2] = A[(i * SEG + k) * 2 + 1] = 0; continue; }
      const ahead = Math.random() < .8, r = 14 + Math.sqrt(Math.random()) * 58, th = ahead ? view + (Math.random() - .5) * 1.5 : Math.random() * 6.283, x = c.x + vel.x * 1.7 + sin(th) * r, z = c.z + vel.z * 1.7 + cos(th) * r, y = Math.max(c.y + vel.y + (Math.random() * 2 - 1) * tall + 2, H(x, z) + 3 + Math.random() * 6);
      for (let k = 0; k < SEG; k++) { p[k * 3] = x; p[k * 3 + 1] = y; p[k * 3 + 2] = z; } w.max = w.life = 2.6 + Math.random() * 1.8; w.ph = Math.random() * 6.3; w.amp = .8 + Math.random() * 1.9; w.age = w.acc = 0; w.wait = Math.random() * .3;
    }
    w.life -= dt; w.age += dt; w.acc += dt; if (w.acc > .085) { w.acc = 0; p.copyWithin(3, 0, (SEG - 1) * 3); }
    windAt(p[0], p[1], p[2], _w); const f = 1.7, sw = cos(w.ph + w.age * 2.6) * w.amp, up = _w.up + thermalAt(p[0], p[1], p[2], 460) * .8, nx = cos(_w.a), nz = -sin(_w.a);
    p[0] += (_w.x * f + nx * sw) * dt; p[2] += (_w.z * f + nz * sw) * dt; p[1] = Math.max(p[1] + (up * f + sin(w.ph + w.age * 3.4) * w.amp * .8) * dt, H(p[0], p[2]) + .8);
    const fade = clamp((w.max - w.life) * 2) * clamp(w.life * 1.3) * on;
    for (let k = 0; k < SEG; k++) {
      const j = k * 3, a = Math.max(k - 1, 0) * 3, b = Math.min(k + 1, SEG - 1) * 3, v = (i * SEG + k) * 6; tan.set(p[a] - p[b], p[a + 1] - p[b + 1], p[a + 2] - p[b + 2]); eye.set(cam.x - p[j], cam.y - p[j + 1], cam.z - p[j + 2]); const d = eye.length(); side.crossVectors(tan, eye); const l = side.length() || 1, u = k / (SEG - 1), wd = (.06 + d * .0062) * Math.min(1, u * 9 + .15) * (1 - u * .85) / l;
      P[v] = p[j] + side.x * wd; P[v + 1] = p[j + 1] + side.y * wd; P[v + 2] = p[j + 2] + side.z * wd; P[v + 3] = p[j] - side.x * wd; P[v + 4] = p[j + 1] - side.y * wd; P[v + 5] = p[j + 2] - side.z * wd; A[v / 3] = A[v / 3 + 1] = fade * Math.pow(1 - u, .8) * clamp((d - 4) / 9);
    }
  }
  geo.attributes.position.needsUpdate = geo.attributes.alpha.needsUpdate = true;
}

/* ---------- windsocks, trees, clouds and waves follow the same wind ---------- */
const m = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new V3(0, 1, 0), pos = new V3(), scl = new V3(), wave = { x: 0, z: 0 };
export function weather(dt, power) {
  power *= air.season; air.power = power; air.t += dt; base();
  for (const s of W.socks) { const o = s.o, w = windAt(o.position.x, o.position.y, o.position.z, _w); o.rotation.y = w.a + sin(air.t * 2.7 + o.position.x) * .1; o.rotation.x = (1 - clamp(w.s / 7)) * 1.2 + sin(air.t * 5) * .04; }
  const g = windAt(W.MT.x, W.BASE + 20, 0, _w); W.treeWind.value.set(sin(air.a) * air.s * power, cos(air.a) * air.s * power, air.t);
  wave.x += sin(air.a) * dt * .005 * power; wave.z += cos(air.a) * dt * .005 * power; W.sea.material.map.offset.set(-wave.x, wave.z);
  const l = lean(470, _l), hi = windAt(0, 450, 0, _w);
  W.cloudSpots.forEach((c, i) => { if (c.th) pos.set(c.x + l.x, c.y, c.z + l.z); else { c.x += hi.x * dt; c.z += hi.z * dt; if (Math.abs(c.x) > 1950) c.x = -Math.sign(c.x) * 1940; if (Math.abs(c.z) > 1950) c.z = -Math.sign(c.z) * 1940; pos.set(c.x, c.y, c.z); } W.clouds.setMatrixAt(i, m.compose(pos, q.setFromAxisAngle(up, c.r), scl.setScalar(c.s))); }); W.clouds.instanceMatrix.needsUpdate = true;
}
