// The island: heights, roads, railway, town, airfield, mountain, frozen lake, and everything solid in it.
// Directions: +x east, +z south. A heading of `yaw` faces (sin yaw, cos yaw); its right-hand side is (-cos yaw, sin yaw).
import { THREE, Builder, PAL, matG, matS as mat, matSDS as matDS, matLayer, snowable, cover, season, sign, clamp, lerp, sstep, rng, dark, dusk } from './core.js';

export const SEA = 2, BASE = 8, HALF = 1600, CELL = 10, N = 321;
export const MT = { x: 150, z: -1000 }, LAKE = { x: 750, z: -760, r: 130 }, FIELD = { x: 912, z: 335, r: 95 }, STRIP = { x: -900, z: 0, hw: 16, hl: 330 };
const KS = 2, KN = HALF * 2 / KS;
export const KIND = { grass: 0, road: 1, pave: 2, ice: 3, sand: 4, snow: 5, rail: 6, dirt: 7 };
const H = new Float32Array(N * N), K = new Uint8Array(KN * KN);
const rand = rng(77);

/* ---------- noise ---------- */
const hash = (x, y) => { let n = Math.imul(x, 374761393) + Math.imul(y, 668265263); n = Math.imul(n ^ n >>> 13, 1274126177); return ((n ^ n >>> 16) >>> 0) / 4294967296; };
function noise(x, y) { const i = Math.floor(x), j = Math.floor(y), u = x - i, v = y - j, a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v); return lerp(lerp(hash(i, j), hash(i + 1, j), a), lerp(hash(i, j + 1), hash(i + 1, j + 1), a), b); }
const fbm = (x, y) => noise(x, y) * .55 + noise(x * 2.1 + 9, y * 2.1) * .28 + noise(x * 4.3, y * 4.3 + 7) * .17;

/* ---------- land shape ---------- */
const flats = [[0, 0, 330], [235, 90, 110], [LAKE.x, LAKE.z, 200], [FIELD.x, FIELD.z, 110], [0, 235, 170], [800, 120, 100], [500, -470, 110], [-650, -80, 110], [0, 1010, 60], [200, 1010, 60], [-200, 1010, 60], [380, 1000, 40], [-300, 1000, 40], [MT.x, MT.z, 80]];
function flatD(x, z) {
  let d = Math.hypot(Math.max(Math.abs(x + 900) - 130, 0), Math.max(Math.abs(z) - 380, 0));
  for (const f of flats) d = Math.min(d, Math.max(0, Math.hypot(x - f[0], z - f[1]) - f[2]));
  return d;
}
export const roadE = (x, z) => BASE + 3 * (Math.sin(x / 300 + 1) + Math.cos(z / 260) + 1.2) * sstep(0, 260, flatD(x, z));
const mtR = (x, z) => { const dz = z - MT.z; return Math.hypot(x - MT.x, dz < 0 ? dz * 1.7 : dz); };
const mtH = r => 285 * Math.pow(clamp(1 - Math.max(r, 42) / 460), 1.2);
export const SUMMIT = BASE + mtH(0);
// the ski hill, in the north-west: u runs straight downhill from the top, v across it (positive is west)
export const SKI = { x: -640, z: -1010, R: 400, yaw: Math.atan2(68, 370), top: 128 };
const su = Math.sin(SKI.yaw), sw = Math.cos(SKI.yaw);
export const skiAt = (u, v = 0) => [SKI.x + su * u - sw * v, SKI.z + sw * u + su * v];
export const skiR = (x, z) => Math.hypot(x - SKI.x, z - SKI.z);
const skiH = (x, z, r) => { const dx = x - SKI.x, dz = z - SKI.z, u = dx * su + dz * sw, v = -dx * sw + dz * su; return 138 * Math.pow(clamp(1 - Math.max(r, 24) / SKI.R), 1.2) + 17 * Math.exp(-((u - 165) ** 2 + (v - 135) ** 2) / 4000); };
// the golf course, south-east of town: tee, bends, green, green radius, par, bunkers [x, z, rx, rz, turn]
export const COURSE = { x0: 205, z0: 385, x1: 775, z1: 830 }, MINI = { x: 232, z: 442, hx: 27, hz: 25 }, CLUB = { x: 224, z: 520 }, RANGE = { x: 296, z: 412 };
export const WILD = { x: -245, z: 605, r: 158, lodge: [-168, 508] }; // the hunting grounds, in the hills south-west of town
export const GORGE = { x: -405, z: 600, y: 45, a: -446, b: -364 }; // the bungee bridge, 43 m above the river
export const FUN = { x0: 830, z0: 20, x1: 986, z1: 192, y: 8 }; // the amusement park, between Meadow station and the ring road
export const PARK = { x0: -338, z0: -335, x1: -168, z1: -12, soccer: [-252, -46], hoops: [-190, -46], field: [-252, -120], ball: [-326, -236], gate: [-176, -86] }; // the sports park, west of town: field centres, and home plate
export const holes = [
  { par: 4, w: 30, g: [522, 502, 12], pts: [[272, 508], [400, 512]], sand: [[404, 534, 9, 5, .3], [503, 486, 6, 4, -.4], [520, 521, 8, 4, .1]], tilt: [.018, -.012] },
  { par: 3, w: 24, g: [664, 452, 11], pts: [[550, 484]], sand: [[652, 469, 7, 4, .6], [680, 446, 4, 7, .2]], tilt: [-.02, .015] },
  { par: 4, w: 28, g: [698, 652, 12], pts: [[694, 420], [736, 524]], sand: [[715, 566, 5, 9, 0], [680, 644, 4, 7, .2], [711, 668, 7, 4, .5]], tilt: [.012, .02] },
  { par: 3, w: 24, g: [548, 690, 12], pts: [[672, 682]], sand: [[563, 703, 6, 4, -.5], [560, 675, 7, 4, .4]], tilt: [.028, .008] },
  { par: 4, w: 30, g: [240, 776, 12], pts: [[522, 736], [398, 772]], sand: [[386, 750, 9, 5, 0], [256, 762, 6, 4, .6], [252, 791, 7, 4, -.3]], tilt: [.02, -.018] },
  { par: 3, w: 22, g: [234, 640, 10], pts: [[226, 744]], sand: [[220, 650, 4, 6, 0], [246, 652, 5, 5, 0], [232, 625, 8, 3, 0]], tilt: [-.012, -.022] },
  { par: 4, w: 28, g: [506, 624, 11], pts: [[264, 650], [392, 658]], sand: [[380, 636, 8, 5, .2], [490, 637, 6, 4, -.6], [505, 607, 8, 3, 0]], tilt: [-.024, .01] },
  { par: 3, w: 22, g: [654, 586, 11], pts: [[544, 616]], sand: [[640, 599, 7, 4, .4], [656, 570, 7, 3, 0]], tilt: [.01, -.026] },
  { par: 5, w: 32, g: [262, 572, 13], pts: [[668, 542], [520, 560], [388, 566]], sand: [[476, 578, 9, 5, 0], [360, 546, 8, 5, .3], [280, 585, 6, 5, 0], [277, 558, 6, 4, -.3]], tilt: [.016, .016] }
];
export const ponds = [[607, 466, 17], [430, 586, 15], [600, 712, 15], [322, 790, 16]].map(([x, z, r]) => ({ x, z, r, y: 0 }));
const boxD = (x, z, x0, z0, x1, z1) => Math.hypot(Math.max(x0 - x, 0, x - x1), Math.max(z0 - z, 0, z - z1));
const holeD = (x, z, h) => segD(x, z, [...h.pts, h.g]);
const RIV = [[-300, -760], [-320, -640], [-335, -500], [-370, -330], [-400, -160], [-420, 60], [-445, 230], [-430, 420], [-405, 600], [-400, 800], [-440, 960], [-470, 1230]];
function segD(x, z, P) {
  let m = 1e9;
  for (let i = 0; i < P.length - 1; i++) { const [ax, az] = P[i], dx = P[i + 1][0] - ax, dz = P[i + 1][1] - az, t = clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz)); m = Math.min(m, Math.hypot(x - ax - dx * t, z - az - dz * t)); }
  return m;
}
function coast(x, z) {
  const t = Math.atan2(x, z), R = 1330 - 250 * Math.exp(-t * t / .35) + 60 * Math.sin(t * 3 + 1) + 35 * Math.sin(t * 7 + 2);
  return sstep(R - 110, R + 70, Math.hypot(x, z));
}

/* ---------- paths ---------- */
class Path {
  constructor(name, pts, { closed = false, w = 10, elev = null, step = 4 } = {}) {
    this.name = name; this.w = w; this.closed = closed; this.elev = elev;
    const c = new THREE.CatmullRomCurve3(pts.map(p => new THREE.Vector3(p[0], p[2] ?? 0, p[1])), closed, 'centripetal'); c.arcLengthDivisions = 3000;
    this.len = c.getLength(); const n = this.n = Math.round(this.len / step); this.step = this.len / n; this.P = [];
    for (let i = 0; i < (closed ? n : n + 1); i++) { const p = c.getPointAt(i / n), t = c.getTangentAt(i / n), l = Math.hypot(t.x, t.z); this.P.push({ x: p.x, y: elev ? p.y : roadE(p.x, p.z), z: p.z, tx: t.x / l, tz: t.z / l, br: segD(p.x, p.z, RIV) < 50 }); }
  }
  at(s, o = {}) {
    const m = this.P.length; let f = s / this.step;
    if (this.closed) f = ((f % m) + m) % m; else f = clamp(f, 0, m - 1.001);
    const i = Math.floor(f), t = f - i, a = this.P[i], b = this.P[(i + 1) % m];
    o.x = lerp(a.x, b.x, t); o.y = lerp(a.y, b.y, t); o.z = lerp(a.z, b.z, t); o.tx = lerp(a.tx, b.tx, t); o.tz = lerp(a.tz, b.tz, t); o.br = a.br; return o;
  }
  nearest(x, z) { let m = 1e9, k = 0; this.P.forEach((p, i) => { const d = (p.x - x) ** 2 + (p.z - z) ** 2; if (d < m) { m = d; k = i; } }); return { s: k * this.step, d: Math.sqrt(m) }; }
}
export const roads = [];
for (let i = -2; i <= 2; i++) { roads.push(new Path('town', [[i * 80, -160], [i * 80, 160]], { w: 10 }), new Path('town', [[-160, i * 80], [160, i * 80]], { w: 10 })); }
export const ring = new Path('ring', [[0, 965], [350, 960], [640, 840], [900, 620], [1025, 320], [1035, 0], [1010, -300], [885, -500], [650, -565], [400, -545], [100, -535], [-250, -560], [-530, -580], [-690, -470], [-715, -260], [-715, 0], [-715, 280], [-640, 600], [-420, 850], [-250, 950]], { closed: true, w: 11 });
roads.push(ring,
  new Path('north', [[0, -160], [0, -300], [0, -440], [0, -541]], { w: 10 }), new Path('south', [[160, 160], [160, 300], [165, 600], [170, 964]], { w: 10 }),
  new Path('east', [[160, -80], [400, -80], [700, -80], [1033, -80]], { w: 10 }), new Path('west', [[-160, 80], [-400, 80], [-600, 80], [-855, 80]], { w: 10 }),
  new Path('yard', [[160, 80], [186, 80]], { w: 10 }), new Path('lake', [[760, -537], [757, -632]], { w: 6 }), new Path('field', [[1032, 330], [985, 333]], { w: 6 }));
{ // spiral road up the mountain at a steady climb
  const top = mtH(42), pts = [[100, -535, BASE + .5]]; let th = Math.atan2(1, -.1); const L = 2500, n = 90;
  for (let i = 0; i <= n; i++) {
    const m = top * i / n, r = Math.max(460 * (1 - Math.pow(m / 285, 1 / 1.2)), 42), dz = r * Math.sin(th);
    if (i > 0) pts.push([MT.x + r * Math.cos(th), MT.z + (dz < 0 ? dz / 1.7 : dz), BASE + m]);
    th += L / n / Math.max(r, 60);
  }
  roads.push(new Path('mountain', pts, { w: 9, elev: true }));
}
export const mountainRoad = roads[roads.length - 1];
export const rail = new Path('rail', [[-160, 235], [0, 235], [160, 235], [420, 260], [650, 330], [770, 330], [800, 230], [800, 120], [800, 0], [800, -160], [775, -330], [690, -440], [600, -470], [500, -470], [380, -470], [150, -445], [-100, -440], [-350, -470], [-540, -440], [-640, -330], [-650, -190], [-650, -80], [-650, 30], [-640, 170], [-560, 260], [-400, 245]], { closed: true, w: 5, step: 3 });
// ski runs, from the top of the hill to the lodge
const easyWay = () => { // swings across the face one way, then back the other, so it never gets steep
  const o = [], P = (r, deg) => o.push([r * Math.cos(deg / 57.3), r * Math.sin(deg / 57.3)]); for (const t of [0, .2, .4, .6, .78, .93]) P(26 * Math.pow(5, t), 60 - 118 * t); for (const t of [.1, .24, .4, .56, .72, .87, 1]) P(130 * Math.pow(392 / 130, t), -58 + 60 * t); return o;
};
export const runs = [
  ['Easy Way', 'easy', 34, 0x2f9e6e, easyWay()],
  ['Blue Line', 'blue', 34, PAL.blue, [[22, -10], [90, -52], [165, -18], [240, -62], [320, -28], [392, 2]]],
  ['Snow Park', 'park', 26, 0xf28a3a, [[24, 26], [100, 62], [200, 70], [300, 68], [388, 60]]],
  ['North Drop', 'black', 24, 0x2a1e3d, [[22, 40], [85, 100], [165, 135], [245, 142], [325, 122], [396, 84]]]
].map(([name, id, w, col, uv]) => { const p = new Path(id, uv.map(q => skiAt(...q)), { w }); return Object.assign(p, { title: name, col }); });
// Thunder Run: from high on the big mountain to its foot, with two sweeping turns and a jump over the road
export const thunder = (() => {
  const p = new Path('thunder', [[101, 1], [103, 14], [107, 32], [114, 55], [122, 78], [131, 97], [146, 109], [168, 114], [188, 109], [204, 96], [215, 79], [230, 59], [248, 39], [266, 23], [290, 12], [318, 9], [341, 15], [358, 27], [374, 42], [394, 57], [420, 68]].map(([r, d]) => [MT.x + r * Math.cos(d / 57.3), MT.z + r * Math.sin(d / 57.3), BASE + mtH(r)]), { w: 32, elev: true });
  const L = p.P, n = L.length, S = L.map((_, i) => { let t = 0, w = 0; for (let k = -9; k <= 9; k++) { const q = L[clamp(i + k, 0, n - 1)], g = Math.exp(-k * k / 40); t += q.y * g; w += g; } return t / w; }); L.forEach((q, i) => { q.y = S[i]; });
  let c = 0, m = 1e9; L.forEach((q, i) => { const e = mountainRoad.nearest(q.x, q.z); if (e.d < m) { m = e.d; c = i; } }); const off = mountainRoad.at(mountainRoad.nearest(L[c].x, L[c].z).s).y - L[c].y; L.forEach((q, i) => { q.y += off * Math.exp(-((i - c) ** 2) / 50); }); p.road = c * p.step;
  L.forEach((q, i) => { q.y += 11 * clamp(1 - i * p.step / 170); }); for (let i = 1; i < n; i++) L[i].y = Math.min(L[i].y, L[i - 1].y - .02); return Object.assign(p, { title: 'Thunder Run', col: 0xf28a3a });
})();
export const promenade = new Path('promenade', [[-330, 1000], [-150, 1022], [0, 1026], [200, 1024], [400, 992]], { w: 9 });

/* ---------- heights ---------- */
{
  const W = new Float32Array(N * N), E = new Float32Array(N * N), idx = (x, z) => [Math.round((x + HALF) / CELL), Math.round((z + HALF) / CELL)];
  const carve = (path, half, blend) => {
    for (const p of path.P) {
      const [ci, cj] = idx(p.x, p.z), R = Math.ceil((half + blend) / CELL);
      for (let j = Math.max(0, cj - R); j <= Math.min(N - 1, cj + R); j++) for (let i = Math.max(0, ci - R); i <= Math.min(N - 1, ci + R); i++) {
        const x = i * CELL - HALF, z = j * CELL - HALF, d = Math.hypot(x - p.x, z - p.z), w = 1 - sstep(half, half + blend, d), k = j * N + i;
        if (w > W[k]) { W[k] = w; E[k] = path.elev ? p.y : roadE(x, z); }
      }
    }
  };
  roads.forEach(r => carve(r, r.w / 2 + 8, r.elev ? 22 : 34)); carve(rail, 11, 34); carve(promenade, 14, 30);
  for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) {
    const x = i * CELL - HALF, z = j * CELL - HALF, k = j * N + i, e = roadE(x, z), d = flatD(x, z), r = mtR(x, z), m = mtH(r);
    let h = e + Math.max((fbm(x / 240 + 40, z / 240) - .4) * 78, -3) * sstep(0, 230, d);
    h = lerp(h, e, clamp(m / 45)) + m + (r > 60 ? (fbm(x / 60, z / 60) - .5) * 34 * clamp(m / 90) * sstep(60, 130, r) : 0);
    const sr = skiR(x, z); if (sr < 475) h = lerp(h, e, clamp((475 - sr) / 60)) + skiH(x, z, sr);
    { const g = 1 - sstep(0, 45, boxD(x, z, COURSE.x0 + 15, COURSE.z0 + 15, COURSE.x1 - 15, COURSE.z1 - 15)); if (g > 0) h = lerp(h, e + (h - e) * .42, g); }
    h = lerp(h, -16, coast(x, z));
    if (h < -5) { const far = z + noise(x / 90, z / 90) * 70 - 35; h -= 44 * sstep(1240, 1470, far) * (1 - sstep(850, 1150, Math.abs(x))); h += (fbm(x / 55 + 3, z / 55) - .45) * 10 * clamp((-h - 5) / 9); } // shelf, drop-off and trench to the south
    h = lerp(h, E[k], W[k]); h = lerp(-4, h, sstep(13, 36, segD(x, z, RIV)));
    H[k] = h;
  }
}
export function heightAt(x, z) {
  const u = clamp((x + HALF) / CELL, 0, N - 1.001), v = clamp((z + HALF) / CELL, 0, N - 1.001), i = Math.floor(u), j = Math.floor(v), a = u - i, b = v - j, k = j * N + i;
  return a + b <= 1 ? H[k] + (H[k + 1] - H[k]) * a + (H[k + N] - H[k]) * b : H[k + N + 1] + (H[k + N] - H[k + N + 1]) * (1 - a) + (H[k + 1] - H[k + N + 1]) * (1 - b);
}

{ // the easy run is levelled from side to side, like a real beginners' piste
  const r = runs[0], ys = r.P.map(p => heightAt(p.x, p.z)), W = new Map();
  r.P.forEach((p, n) => { const y = (ys[Math.max(0, n - 3)] + ys[n] + ys[Math.min(ys.length - 1, n + 3)]) / 3, ci = Math.round((p.x + HALF) / CELL), cj = Math.round((p.z + HALF) / CELL); for (let j = cj - 5; j <= cj + 5; j++) for (let i = ci - 5; i <= ci + 5; i++) { const d = Math.hypot(i * CELL - HALF - p.x, j * CELL - HALF - p.z), k = j * N + i, w = .8 * (1 - sstep(10, 44, d)); if (w > 0 && d < (W.get(k)?.d ?? 1e9)) W.set(k, { d, w, y }); } });
  for (const [k, q] of W) H[k] = lerp(H[k], q.y, q.w);
  for (let pass = 0; pass < 3; pass++) { const S = H.slice(); for (let j = 1; j < N - 1; j++) for (let i = 1; i < N - 1; i++) { const x = i * CELL - HALF, z = j * CELL - HALF, d = skiR(x, z); if (d > 372 || d < 20 || z < SKI.z - 10) continue; const k = j * N + i; H[k] = S[k] * .4 + (S[k - 1] + S[k + 1] + S[k - N] + S[k + N]) * .15; } } // groomed smooth
}

{ // Thunder Run is cut into the mountainside as a wide, shallow trough
  const R = 58, done = new Map(); thunder.P.forEach((p, n) => { const ci = Math.round((p.x + HALF) / CELL), cj = Math.round((p.z + HALF) / CELL), k0 = Math.ceil(R / CELL); for (let j = cj - k0; j <= cj + k0; j++) for (let i = ci - k0; i <= ci + k0; i++) { const d = Math.hypot(i * CELL - HALF - p.x, j * CELL - HALF - p.z), k = j * N + i; if (d < R && d < (done.get(k)?.d ?? 1e9)) done.set(k, { d, n, x: i * CELL - HALF, z: j * CELL - HALF }); } });
  for (const [k, q] of done) { const rd = mountainRoad.nearest(q.x, q.z).d; H[k] = lerp(H[k], thunder.P[q.n].y + 4.2 * Math.pow(clamp(q.d / 26), 2.2) * sstep(16, 42, rd), (1 - sstep(25, R, q.d)) * sstep(15.5, 25, rd)); }
}

{ // greens and tees are levelled and gently tilted, ponds are dug out, and the mini putt gets a flat pad
  const near = (x, z, R, f) => { for (let j = Math.floor((z - R + HALF) / CELL); j <= Math.ceil((z + R + HALF) / CELL); j++) for (let i = Math.floor((x - R + HALF) / CELL); i <= Math.ceil((x + R + HALF) / CELL); i++) { const X = i * CELL - HALF, Z = j * CELL - HALF; f(j * N + i, X, Z, Math.hypot(X - x, Z - z)); } };
  for (let p = 0; p < 2; p++) { const S = H.slice(); for (let j = 1; j < N - 1; j++) for (let i = 1; i < N - 1; i++) { const x = i * CELL - HALF, z = j * CELL - HALF; if (boxD(x, z, COURSE.x0 + 8, COURSE.z0 + 8, COURSE.x1 - 8, COURSE.z1 - 8) > 0) continue; const k = j * N + i; H[k] = S[k] * .4 + (S[k - 1] + S[k + 1] + S[k - N] + S[k + N]) * .15; } }
  near(-253, -174, 210, (k, X, Z) => { const d = boxD(X, Z, PARK.x0 + 6, PARK.z0, PARK.x1, PARK.z1); H[k] = lerp(BASE, H[k], sstep(1, 12, d)); });
  const M = heightAt(MINI.x, MINI.z); MINI.y = Math.round(M * 10) / 10; near(MINI.x, MINI.z, 60, (k, X, Z) => { const d = boxD(X, Z, MINI.x - MINI.hx, MINI.z - MINI.hz, MINI.x + MINI.hx, MINI.z + MINI.hz); H[k] = lerp(MINI.y, H[k], sstep(4, 26, d)); });
  { const y = heightAt(CLUB.x, CLUB.z); near(CLUB.x, CLUB.z, 34, (k, X, Z, d) => { H[k] = lerp(y, H[k], sstep(18, 34, d)); }); CLUB.y = y; }
  for (const h of holes) { const [x, z, r] = h.g, y = heightAt(x, z) + .3; near(x, z, r + 24, (k, X, Z, d) => { H[k] = lerp(y + (X - x) * h.tilt[0] + (Z - z) * h.tilt[1], H[k], sstep(r + 6, r + 24, d)); }); const [tx, tz] = h.pts[0], ty = heightAt(tx, tz) + .4; near(tx, tz, 26, (k, X, Z, d) => { H[k] = lerp(ty, H[k], sstep(11, 26, d)); }); }
  for (const p of ponds) { let lo = 1e9; for (let a = 0; a < 16; a++) lo = Math.min(lo, heightAt(p.x + Math.sin(a * .3927) * (p.r + 5), p.z + Math.cos(a * .3927) * (p.r + 5))); p.y = lo - .35; near(p.x, p.z, p.r + 16, (k, X, Z, d) => { if (d < p.r) H[k] = p.y - 1.5 * (1 - (d / p.r) ** 2) - .25; else H[k] = Math.max(H[k], p.y + .3); }); }
}
export const pondAt = (x, z) => { for (const p of ponds) if (Math.hypot(x - p.x, z - p.z) < p.r + 9 && heightAt(x, z) < p.y - .04) return p; return null; };

/* ---------- surface map ---------- */
const kidx = v => clamp(Math.floor((v + HALF) / KS), 0, KN - 1);
function paint(x, z, r, k) { for (let j = kidx(z - r); j <= kidx(z + r); j++) for (let i = kidx(x - r); i <= kidx(x + r); i++) if ((i * KS + 1 - HALF - x) ** 2 + (j * KS + 1 - HALF - z) ** 2 < r * r) K[j * KN + i] = k; }
function paintRect(x0, z0, x1, z1, k) { for (let j = kidx(z0); j <= kidx(z1); j++) for (let i = kidx(x0); i <= kidx(x1); i++) K[j * KN + i] = k; }
export const kindAt = (x, z) => K[kidx(z) * KN + kidx(x)];
for (let j = 0; j < KN; j++) for (let i = 0; i < KN; i++) {
  const x = i * KS + 1 - HALF, z = j * KS + 1 - HALF, h = heightAt(x, z), dl = Math.hypot(x - LAKE.x, z - LAKE.z);
  K[j * KN + i] = dl < LAKE.r ? 3 : h < 4.6 && coast(x, z) > .02 ? 4 : h < 4 ? 7 : h > 175 + noise(x / 30, z / 30) * 50 || dl < 250 + noise(x / 25, z / 25) * 90 || skiR(x, z) < 395 + noise(x / 25, z / 25) * 50 ? 5 : 0;
}
paintRect(-162, -162, 162, 162, 2); paintRect(160, 30, 290, 150, 2); paintRect(-884, -120, -790, 140, 2);
for (const p of rail.P) paint(p.x, p.z, 3, 6);
for (const r of roads) for (const p of r.P) paint(p.x, p.z, r.w / 2 + .5, r.name === 'field' ? 7 : 1);
for (const p of thunder.P) paint(p.x, p.z, 17.5, 5);
for (const p of promenade.P) paint(p.x, p.z, 5.5, 2);
export const DIRT = { x0: -128, x1: 74, z: 302 }; paintRect(DIRT.x0, DIRT.z - 6, DIRT.x1, DIRT.z + 6, 7);
export const YARD = { x0: 12, z0: -240, x1: 122, z1: -168, x: 67, z: -204, y: 8 }; paintRect(YARD.x0, YARD.z0, YARD.x1, YARD.z1, 2);
paintRect(-916, -330, -884, 330, 1); paint(FIELD.x, FIELD.z, 1, 0);

for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) { // the banks rise to meet the bridge
  const x = i * CELL - HALF, z = j * CELL - HALF, d = Math.min(Math.hypot(x - GORGE.a + 14, z - GORGE.z), Math.hypot(x - GORGE.b - 14, z - GORGE.z)); if (d > 84) continue; const k = j * N + i; H[k] = Math.max(H[k], lerp(-4, lerp(GORGE.y - .06, H[k], sstep(18, 84, d)), sstep(13, 36, segD(x, z, RIV))));
}

for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) { const d = boxD(i * CELL - HALF, j * CELL - HALF, FUN.x0 - 6, FUN.z0 - 6, FUN.x1 + 6, FUN.z1 + 6); if (d < 30) { const k = j * N + i; H[k] = lerp(FUN.y, H[k], sstep(4, 30, d)); } }
paintRect(808, 107, 1020, 119, 2); paintRect(872, 88, 904, 107, 2); paint(905, 113, 17, 2); paintRect(872, 124, 948, 142, 2); paintRect(852, 138, 972, 152, 2); paint(862, 156, 13, 2); paint(958, 160, 14, 2); paintRect(926, 92, 962, 107, 2); // paths

/* ---------- solids ---------- */
const HC = 40, grid = new Map();
export const solids = [];
function insert(o, R) { solids.push(o); for (let i = Math.floor((o.x - R) / HC); i <= Math.floor((o.x + R) / HC); i++) for (let j = Math.floor((o.z - R) / HC); j <= Math.floor((o.z + R) / HC); j++) { const k = i * 1000 + j; (grid.get(k) ?? grid.set(k, []).get(k)).push(o); } return o; }
const none = []; const near = (x, z) => grid.get(Math.floor(x / HC) * 1000 + Math.floor(z / HC)) ?? none;
export const addBox = (x, z, hx, hz, y0, y1, yaw = 0) => insert({ t: 0, x, z, hx, hz, y0, y1, c: Math.cos(yaw), s: Math.sin(yaw) }, Math.hypot(hx, hz));
export const addCyl = (x, z, r, y0, y1) => insert({ t: 1, x, z, r, y0, y1 }, r);
// wedge that climbs along its own forward direction; pow>1 curves it like a quarter-pipe
export const addRamp = (x, z, yaw, len, wid, h, pow, y0) => insert({ t: 2, x, z, hx: wid / 2, hz: len / 2, y0, y1: y0 + h, h, pow, c: Math.cos(yaw), s: Math.sin(yaw) }, Math.hypot(len, wid) / 2);
export const surf = { k: 0, ramp: null };
const STEP = .8;
const rampH = (o, lz) => o.y0 + o.h * Math.pow(clamp((lz + o.hz) / (2 * o.hz)), o.pow);
export function groundAt(x, z, y = 1e9) {
  let h = heightAt(x, z), k = kindAt(x, z); surf.k = cover.value > .45 && (k === 0 || k === 4 || k === 7) ? 5 : k; surf.ramp = null; // deep enough to slide on
  for (const o of near(x, z)) {
    if (o.t === 1) { if ((x - o.x) ** 2 + (z - o.z) ** 2 < o.r * o.r && y >= o.y1 - STEP && o.y1 > h && o.r > .2) { h = o.y1; surf.k = 2; } continue; }
    const dx = x - o.x, dz = z - o.z, lx = dx * o.c - dz * o.s, lz = dx * o.s + dz * o.c;
    if (Math.abs(lx) > o.hx || Math.abs(lz) > o.hz) continue;
    const t = o.t === 2 ? rampH(o, lz) : o.y1;
    if (y >= t - STEP && t > h) { h = t; surf.k = o.k ?? 2; surf.ramp = o.t === 2 ? o : null; }
  }
  return h;
}
// pushes a circle out of anything solid; returns the outward normal of the last thing hit, or null
export const hit = { x: 0, z: 0, on: false, o: null };
export function collide(p, r, y, tall = 1.7) {
  hit.on = false;
  for (const o of near(p.x, p.z)) {
    if (o.y1 <= y + STEP * .85 || o.y0 >= y + tall) continue;
    if (o.t === 1) { const dx = p.x - o.x, dz = p.z - o.z, d = Math.hypot(dx, dz), m = r + o.r; if (d < m && d > 1e-4) { p.x = o.x + dx / d * m; p.z = o.z + dz / d * m; hit.x = dx / d; hit.z = dz / d; hit.on = true; hit.o = o; } continue; }
    const dx = p.x - o.x, dz = p.z - o.z, lx = dx * o.c - dz * o.s, lz = dx * o.s + dz * o.c;
    if (o.t === 2 && rampH(o, clamp(lz, -o.hz, o.hz)) <= y + STEP * .85) continue;
    const cx = clamp(lx, -o.hx, o.hx), cz = clamp(lz, -o.hz, o.hz); let ex = lx - cx, ez = lz - cz, d = Math.hypot(ex, ez);
    if (d >= r) continue;
    let nx, nz, push;
    if (d > 1e-4) { nx = ex / d; nz = ez / d; push = r - d; }
    else { const px = o.hx - Math.abs(lx), pz = o.hz - Math.abs(lz); if (px < pz) { nx = Math.sign(lx) || 1; nz = 0; push = px + r; } else { nx = 0; nz = Math.sign(lz) || 1; push = pz + r; } }
    const wx = nx * o.c + nz * o.s, wz = -nx * o.s + nz * o.c; p.x += wx * push; p.z += wz * push; hit.x = wx; hit.z = wz; hit.on = true; hit.o = o;
  }
  return hit.on ? hit : null;
}
// a solid wall whose span covers height y at this point (used to climb over ledges and onto the next wall)
export function wallAt(x, z, y, skip) { for (const o of near(x, z)) { if (o.t || o === skip || o.y0 > y || o.y1 < y) continue; const dx = x - o.x, dz = z - o.z; if (Math.abs(dx * o.c - dz * o.s) < o.hx + .3 && Math.abs(dx * o.s + dz * o.c) < o.hz + .3) return o; } return null; }
export function inside(x, y, z) { for (const o of near(x, z)) { if (o.t || y > o.y1 || y < o.y0) continue; const dx = x - o.x, dz = z - o.z; if (Math.abs(dx * o.c - dz * o.s) < o.hx + .3 && Math.abs(dx * o.s + dz * o.c) < o.hz + .3) return true; } return y < heightAt(x, z) + .3; }

/* ---------- build the scene ---------- */
export const world = new THREE.Group();
export const socks = [], cloudSpots = [], treeWind = { value: new THREE.Vector3() };
const add = (o, x, y, z, yaw) => { if (x !== undefined) o.position.set(x, y, z); if (yaw !== undefined) o.rotation.y = yaw; world.add(o); return o; };

export const seabed = []; // chunks nobody sees from above the water
function terrain() {
  const col = new Float32Array(N * N * 3), nor = new Float32Array(N * N * 3), c = new THREE.Color(), t = new THREE.Color(), v = new THREE.Vector3();
  const fields = [[430, 60, 90, 60], [560, 150, 70, 60], [-300, 520, 80, 110], [-560, 520, 60, 70], [430, -260, 110, 70], [-180, 700, 90, 60], [-230, -300, 60, 80], [620, -220, 60, 60]];
  for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) {
    const x = i * CELL - HALF, z = j * CELL - HALF, k = j * N + i, h = H[k];
    const hx = H[k + (i < N - 1 ? 1 : 0)] - H[k - (i > 0 ? 1 : 0)], hz = H[k + (j < N - 1 ? N : 0)] - H[k - (j > 0 ? N : 0)];
    v.set(-hx, 2 * CELL, -hz).normalize(); nor.set([v.x, v.y, v.z], k * 3);
    const n = noise(x / 70, z / 70), kd = kindAt(x, z), dl = Math.hypot(x - LAKE.x, z - LAKE.z);
    c.set(n > .55 ? PAL.grass2 : PAL.grass);
    if (kd !== 6 && kd !== 1) for (const f of fields) if (Math.abs(x - f[0]) < f[2] && Math.abs(z - f[1]) < f[3]) c.set(Math.floor((f[3] > f[2] ? z : x) / 20) % 2 ? PAL.field : PAL.field2);
    if (v.y < .82 && h > 12) c.set(Math.floor((h + noise(x / 45, z / 45) * 26) / 17) % 2 ? PAL.rock2 : noise(x / 22, z / 22) > .5 ? PAL.rock : 0xb9a59a);
    if (kd === 7 && h > 5 && x < 200) c.set(PAL.dirt); if (kd === 5 || dl < 230) { if (v.y > .72) c.set(PAL.snow); }
    if (h < 5 && kd !== 1 && kd !== 6) c.set(coast(x, z) > .02 ? PAL.sand : PAL.dirt); if (h < 1) { const q = noise(x / 34, z / 34); c.set(v.y < .8 ? 0x8c8796 : q > .62 ? 0x86b58a : q > .4 ? 0xe9d6a4 : 0xd4bf8d); }
    col.set([c.r, c.g, c.b], k * 3);
  }
  const Q = 32;
  for (let cj = 0; cj < N - 1; cj += Q) for (let ci = 0; ci < N - 1; ci += Q) {
    const P = [], NN = [], CC = [], I = []; let max = -99;
    for (let j = 0; j <= Q; j++) for (let i = 0; i <= Q; i++) { const a = ci + i, b = cj + j, k = b * N + a; max = Math.max(max, H[k]); P.push(a * CELL - HALF, H[k], b * CELL - HALF); NN.push(nor[k * 3], nor[k * 3 + 1], nor[k * 3 + 2]); CC.push(col[k * 3], col[k * 3 + 1], col[k * 3 + 2]); }
    if (max < -90) continue;
    for (let j = 0; j < Q; j++) for (let i = 0; i < Q; i++) { const a = j * (Q + 1) + i, b = a + 1, d = a + Q + 1; I.push(a, d, b, b, d, d + 1); }
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(NN, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(CC, 3)); g.setIndex(I);
    const m = new THREE.Mesh(g, matG); m.receiveShadow = true; add(m); if (max < -3) { m.visible = false; seabed.push(m); }
  }
}

function strips() {
  const L = [new Builder(), new Builder(), new Builder(), new Builder()], up = (x, z, o, br) => [x, (br ? roadE(x, z) : heightAt(x, z)) + o * lift + extra, z]; let lift = .4, extra = 0;
  const occupied = new Map(); roads.concat(rail).forEach((r, ri) => r.P.forEach(p => { const k = Math.round(p.x / 8) * 1000 + Math.round(p.z / 8); (occupied.get(k) ?? occupied.set(k, new Set()).get(k)).add(ri); }));
  const crossing = (p, ri) => { for (let a = -1; a <= 1; a++) for (let b = -1; b <= 1; b++) { const s = occupied.get((Math.round(p.x / 8) + a) * 1000 + Math.round(p.z / 8) + b); if (s) for (const q of s) if (q !== ri) return true; } return false; };
  const band = (B, p, q, a, b, o, col) => { // strip between lateral offsets a..b (left positive)
    const y1 = p.br, y2 = q.br, m = Math.max(1, Math.ceil(Math.abs(b - a) / 4));
    for (let i = 0; i < m; i++) { const u = lerp(a, b, i / m), v = lerp(a, b, (i + 1) / m); B.quad(up(p.x + p.tz * u, p.z - p.tx * u, o, y1), up(q.x + q.tz * u, q.z - q.tx * u, o, y2), up(q.x + q.tz * v, q.z - q.tx * v, o, y2), up(p.x + p.tz * v, p.z - p.tx * v, o, y1), col); }
  };
  const rect = (B, x0, z0, x1, z1, o, col) => { for (let x = x0; x < x1; x += 40) for (let z = z0; z < z1; z += 40) { const a = Math.min(x + 40, x1), b = Math.min(z + 40, z1); B.quad(up(x, z, o), up(x, b, o), up(a, b, o), up(a, z, o), col); } };
  rect(L[0], -168, -168, 168, 168, .05, PAL.pave); rect(L[0], 168, 30, 290, 150, .05, 0x8d8797); rect(L[0], -884, -120, -790, 140, .05, PAL.pave);
  roads.forEach((r, ri) => {
    const P = r.P, n = r.closed ? P.length : P.length - 1, hw = r.w / 2, dirt = r.name === 'field'; extra = r.elev ? .14 : 0;
    for (let i = 0; i < n; i++) {
      const p = P[i], q = P[(i + 1) % P.length]; band(L[1], p, q, -hw, hw, .09, dirt ? PAL.dirt : PAL.road);
      if (dirt || crossing(p, ri) || crossing(q, ri)) continue;
      if (i % 2) band(L[2], p, q, -.12, .12, .12, PAL.line);
      if (r.name !== 'town') { band(L[2], p, q, hw - .5, hw - .3, .12, PAL.line); band(L[2], p, q, -hw + .3, -hw + .5, .12, PAL.line); }
    }
  });
  extra = 0; promenade.P.forEach((p, i, P) => { if (i < P.length - 1) band(L[1], p, P[i + 1], -4.5, 4.5, .09, i % 2 ? 0xe7b58a : 0xdca377); });
  { // railway: sleepers and rails
    const P = rail.P, O = {}, O2 = {};
    P.forEach((p, i) => { const q = P[(i + 1) % P.length]; band(L[1], p, q, -2.5, 2.5, .08, 0x9c8d86); band(L[3], p, q, .66, .82, .17, 0xe9e6ee); band(L[3], p, q, -.82, -.66, .17, 0xe9e6ee); });
    for (let s = 0; s < rail.len; s += 1.5) band(L[2], rail.at(s, O), rail.at(s + .5, O2), -1.35, 1.35, .13, 0x6b4c43);
  }
  rect(L[1], -916, -330, -884, 330, .1, PAL.road);
  for (let z = -290; z < 290; z += 30) rect(L[2], -900.5, z, -899.5, z + 15, .14, PAL.line);
  for (const e of [-326, 306]) for (let i = 0; i < 8; i++) rect(L[2], -914 + i * 3.7, e, -912 + i * 3.7, e + 20, .14, PAL.line);
  L.forEach((b, i) => { const m = b.mesh(matLayer[i], false, true); m.frustumCulled = false; add(m); });
  const ice = new THREE.Mesh(new THREE.CircleGeometry(LAKE.r + 1, 48).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: PAL.ice })); add(ice, LAKE.x, BASE + .06, LAKE.z);
  const S = new Builder(); for (let i = 0; i < 26; i++) { const a = rand() * 6.3, r = rand() * 105, b = rand() * 3.1, l = 5 + rand() * 18, x = LAKE.x + Math.cos(a) * r, z = LAKE.z + Math.sin(a) * r; S.box(0xffffff, x, BASE + .1, z, l, .02, .25, 0, b, 0); } add(S.mesh(matLayer[1], false, false));
}

function paintCourse(x, P, flat) { // flat: simple colours for the map
  const way = h => { x.beginPath(); [...h.pts.slice(0, 1).map(p => { const q = h.pts[1] ?? h.g, L = Math.hypot(q[0] - p[0], q[1] - p[1]), k = Math.min(.45, 42 / L); return [lerp(p[0], q[0], k), lerp(p[1], q[1], k)]; }), ...h.pts.slice(1), [h.g[0], h.g[1]]].forEach((p, i) => i ? x.lineTo(...P(p[0], p[1])) : x.moveTo(...P(p[0], p[1]))); }, S = P(1, 0)[0] - P(0, 0)[0], el = (cx, cz, rx, rz, a) => { x.beginPath(); x.ellipse(...P(cx, cz), rx * S, rz * S, a, 0, 7); };
  x.lineCap = x.lineJoin = 'round'; const G = ['#7fb548', '#93cb55', '#84bf4b', '#b9e06f', '#a9d562', '#f3dda3'];
  for (const h of holes) { way(h); x.lineWidth = (h.w + 9) * S; x.strokeStyle = G[0]; x.stroke(); }
  for (const h of holes) { way(h); x.lineWidth = h.w * S; x.strokeStyle = G[1]; x.stroke(); }
  if (!flat) for (const h of holes) { x.save(); x.globalCompositeOperation = 'source-atop'; const pts = [...h.pts, h.g]; for (let i = 0; i < pts.length - 1; i++) { const [ax, az] = pts[i], [bx, bz] = pts[i + 1], L = Math.hypot(bx - ax, bz - az), n = Math.floor(L / 18), tx = (bx - ax) / L, tz = (bz - az) / L; for (let k = 0; k <= n; k++) { const c = 9 + k * 18; if (c > L) break; x.beginPath(); x.moveTo(...P(ax + tx * c - tz * h.w * .46, az + tz * c + tx * h.w * .46)); x.lineTo(...P(ax + tx * c + tz * h.w * .46, az + tz * c - tx * h.w * .46)); x.lineWidth = 9 * S; x.lineCap = 'butt'; x.strokeStyle = G[2]; x.stroke(); } } x.restore(); }
  for (const h of holes) {
    const [gx, gz, r] = h.g, [tx, tz] = h.pts[0], n = h.pts[1] ?? h.g, a = Math.atan2(n[1] - tz, n[0] - tx); el(gx, gz, r + 2.4, r + 1.6, .4); x.fillStyle = G[2]; x.fill(); el(gx, gz, r, r * .92, .4); x.fillStyle = G[3]; x.fill();
    if (!flat) { x.save(); x.clip(); x.strokeStyle = G[4]; x.lineWidth = 2 * S; x.lineCap = 'butt'; for (let q = -r; q < r; q += 4) { x.beginPath(); x.moveTo(...P(gx + q, gz - r - 2)); x.lineTo(...P(gx + q, gz + r + 2)); x.stroke(); } x.restore(); el(gx, gz, r, r * .92, .4); x.strokeStyle = '#5c8f3c'; x.lineWidth = .5 * S; x.stroke(); }
    x.save(); x.translate(...P(tx, tz)); x.rotate(a); x.fillStyle = G[3]; x.strokeStyle = '#5c8f3c'; x.lineWidth = .4 * S; x.fillRect(-6 * S, -4 * S, 12 * S, 8 * S); if (!flat) x.strokeRect(-6 * S, -4 * S, 12 * S, 8 * S); x.restore();
    for (const s of h.sand) { el(s[0], s[1], s[2], s[3], s[4]); x.fillStyle = G[5]; x.fill(); if (!flat) { x.strokeStyle = '#c9a868'; x.lineWidth = .7 * S; x.stroke(); el(s[0] - .6, s[1] - .6, s[2] * .6, s[3] * .55, s[4]); x.strokeStyle = '#e5c988'; x.lineWidth = .35 * S; x.stroke(); } }
  }
  if (!flat) { x.fillStyle = G[1]; x.fillRect(...P(RANGE.x - 7, RANGE.z - 14), 14 * S, 28 * S); for (const [d, c] of [[50, '#f2745a'], [100, '#f2b53b'], [150, '#36a398'], [200, '#3f7fd0']]) for (const [r, f] of [[9, c], [6, '#fffaf0'], [3, c]]) { el(RANGE.x + d, RANGE.z, r, r, 0); x.fillStyle = f; x.fill(); } }
}
function course() {
  const { x0, z0, x1, z1 } = COURSE, c = document.createElement('canvas'), S = 3.6; c.width = Math.round((x1 - x0) * S); c.height = Math.round((z1 - z0) * S); const x = c.getContext('2d'); paintCourse(x, (a, b) => [(a - x0) * S, (b - z0) * S]);
  const T = new THREE.CanvasTexture(c); T.anisotropy = 8; const i0 = Math.floor((x0 + HALF) / CELL), i1 = Math.ceil((x1 + HALF) / CELL), j0 = Math.floor((z0 + HALF) / CELL), j1 = Math.ceil((z1 + HALF) / CELL), w = i1 - i0 + 1, P = [], NN = [], U = [], I = [];
  for (let j = j0; j <= j1; j++) for (let i = i0; i <= i1; i++) { const X = i * CELL - HALF, Z = j * CELL - HALF, k = j * N + i, v = new THREE.Vector3(H[k - 1] - H[k + 1], 2 * CELL, H[k - N] - H[k + N]).normalize(); P.push(X, H[k], Z); NN.push(v.x, v.y, v.z); U.push((X - x0) / (x1 - x0), 1 - (Z - z0) / (z1 - z0)); if (i < i1 && j < j1) { const a = (j - j0) * w + i - i0; I.push(a, a + w, a + 1, a + 1, a + w, a + w + 1); } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(NN, 3)); g.setAttribute('uv', new THREE.Float32BufferAttribute(U, 2)); g.setIndex(I);
  const m = new THREE.Mesh(g, snowable(new THREE.MeshToonMaterial({ map: T, gradientMap: mat.gradientMap, alphaTest: .5, polygonOffset: true, polygonOffsetFactor: 0, polygonOffsetUnits: -12 }), .8)); m.receiveShadow = true; add(m);
  for (const p of ponds) { const d = new THREE.Mesh(new THREE.CircleGeometry(p.r + 8, 36).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0x3fb0c4 })); add(d, p.x, p.y, p.z); const B = new Builder(); for (let i = 0; i < 7; i++) { const a = i * 2.4 + p.x, r = p.r * .25 * (i % 3) + 1; B.box(0x9ae0e6, p.x + Math.sin(a) * r, p.y + .03, p.z + Math.cos(a) * r, 1.6 + i % 3, .02, .16, 0, .4, 0); } for (let i = 0; i < 9; i++) { const a = i * .7 + 1, r = p.r + .8 + i % 2, X = p.x + Math.sin(a) * r, Z = p.z + Math.cos(a) * r, y = heightAt(X, Z); for (let k = 0; k < 3; k++) B.rod(0x5c8f3c, X + k * .25, y - .2, Z, X + k * .25 + .1, y + 1 + k * .25, Z + .15, .035, 4); B.cyl(PAL.wood, X + .35, y + 1.35, Z + .15, .07, .35, 0, 0, 0, 6); } add(B.mesh()); }
}

function bridges() {
  const B = new Builder();
  for (const r of [...roads, rail]) r.P.forEach((p, i, P) => {
    if (!p.br) return; const q = P[(i + 1) % P.length], x = (p.x + q.x) / 2, z = (p.z + q.z) / 2, yaw = Math.atan2(p.tx, p.tz), hw = r.w / 2 + .6, hl = r.step / 2 + .1;
    addBox(x, z, hw, hl, p.y - .9, p.y, yaw); B.box(r === rail ? PAL.brick : PAL.cream, x, p.y - .58, z, hw * 2, .9, r.step + .1, 0, yaw, 0);
    for (const s of [-1, 1]) { const bx = x + p.tz * hw * s, bz = z - p.tx * hw * s; addBox(bx, bz, .15, hl, p.y, p.y + 1.1, yaw); B.box(r === rail ? PAL.brick : PAL.white, bx, p.y + .8, bz, .2, .25, r.step + .1, 0, yaw, 0); if (i % 2) B.box(PAL.dark, bx, p.y + .35, bz, .18, .9, .18, 0, yaw, 0); }
    if (i % 5 === 0) B.box(PAL.steel, x, p.y - 6, z, r.w * .7, 11, 1.6, 0, yaw, 0);
  });
  add(B.mesh());
}

const TINT = [PAL.coral, PAL.cream, PAL.teal, PAL.mustard, PAL.pale, PAL.brick, PAL.plum, PAL.white];
function building(B, x, z, w, d, h, col, y = BASE) {
  B.box(col, x, y + h / 2, z, w, h, d).box(PAL.dark, x, y + .6, z, w + .3, 1.2, d + .3).box(PAL.white, x, y + h + .25, z, w + .6, .7, d + .6); addBox(x, z, w / 2, d / 2, y - 2, y + h + .6);
  const lit = [0x41506f, 0x41506f, 0x52658a, 0xffdf9a];
  for (let f = 0; f < Math.floor((h - 3) / 3.6); f++) for (const [L, sx, sz] of [[w, 0, 1], [w, 0, -1], [d, 1, 0], [d, -1, 0]]) {
    const n = Math.max(1, Math.floor(L / 3.4)); for (let i = 0; i < n; i++) { const o = (i + .5 - n / 2) * L / n, c = lit[Math.floor(rand() * 4)]; B.box(c, x + (sx ? sx * w / 2 : o), y + 3.4 + f * 3.6, z + (sz ? sz * d / 2 : o), sx ? .14 : 1.7, 1.9, sz ? .14 : 1.7); }
  }
  if (rand() > .5) B.box(PAL.steel, x + w * .2, y + h + 1.4, z - d * .15, 3, 2, 2.4); else B.cyl(PAL.brick, x - w * .2, y + h + 2, z, 1.4, 3);
}
export const trees = [];
const plant = (x, z, k, s) => { if (thunder.nearest(x, z).d < 25) return; if (x > YARD.x0 - 5 && x < YARD.x1 + 5 && z > YARD.z0 - 5 && z < YARD.z1 + 5) return; if (Math.abs(z - GORGE.z) < 15 && x > GORGE.a - 40 && x < GORGE.b + 46) return; trees.push([x, z, k, s]); const h = heightAt(x, z), o = addCyl(x, z, .35 * s, h - 1, h + (k ? 7.1 : 5.9) * s); o.tree = k; o.s = s; o.base = h; };

export const rails = []; // [ax, ay, az, bx, by, bz] of anything you can grind
export function rail3(B, ax, ay, az, bx, by, bz, col = PAL.steel) {
  rails.push([ax, ay, az, bx, by, bz]); B.rod(col, ax, ay - .06, az, bx, by - .06, bz, .06); const L = Math.hypot(bx - ax, bz - az), n = Math.max(2, Math.round(L / 4) + 1);
  for (let i = 0; i < n; i++) { const t = .04 + .92 * i / (n - 1), x = lerp(ax, bx, t), z = lerp(az, bz, t), y = lerp(ay, by, t), g = heightAt(x, z); B.rod(PAL.dark, x, g - .3, z, x, y - .08, z, .045); }
}
export const TOWER = { x: -40, z: -40, top: BASE + 126, doorZ: -24 };
export const ramps = [];
export function ramp(B, x, z, yaw, len, wid, h, pow, col, y = BASE) {
  addRamp(x, z, yaw, len, wid, h, pow, y); ramps.push([x, z]);
  const n = pow > 1 ? 8 : 1, pts = [[len / 2, 0], [-len / 2, 0]]; for (let i = 1; i <= n; i++) pts.push([-len / 2 + len * i / n, h * Math.pow(i / n, pow)]);
  const b = new Builder().prism(col, pts, wid), g = b.build(); B.mgeo(g, col, new THREE.Matrix4().makeRotationY(yaw).setPosition(x, y, z));
}
function town() {
  const kindOf = { '1,1': 'tower', '2,1': 'park', '2,2': 'skate', '1,2': 'licence' };
  for (let bi = 0; bi < 4; bi++) for (let bj = 0; bj < 4; bj++) {
    const B = new Builder(), cx = -120 + bi * 80, cz = -120 + bj * 80, k = kindOf[bi + ',' + bj];
    if (!k) for (const [ox, oz] of [[-15, -15], [15, -15], [-15, 15], [15, 15]]) { const far = Math.max(Math.abs(cx), Math.abs(cz)) > 100; building(B, cx + ox, cz + oz, 19 + rand() * 7, 19 + rand() * 7, far ? 9 + rand() * 13 : 16 + rand() * 24, TINT[Math.floor(rand() * 8)]); }
    if (k === 'tower') {
      const T = TOWER, h = 126; B.box(PAL.pale, T.x, BASE + h / 2, T.z, 26, h, 26); addBox(T.x, T.z, 13, 13, BASE - 2, T.top);
      for (let i = 0; i < 30; i++) B.box(i % 5 === 4 ? PAL.coral : 0x3f5f86, T.x, BASE + 6 + i * 4, T.z, 26.3, i % 5 === 4 ? 1.2 : 2.2, 26.3);
      for (let y = BASE + 22; y < T.top - 8; y += 20) { B.box(PAL.white, T.x, y, T.z, 28.4, .5, 28.4); addBox(T.x, T.z, 14.2, 14.2, y - .25, y + .25); }
      B.box(PAL.white, T.x, BASE + 2.2, T.z, 27, 4.4, 27).box(PAL.dark, T.x, BASE + 1.6, T.z + 13.6, 6, 3.2, .3).box(PAL.mustard, T.x, T.top + 1.4, T.z - 8, 5, 2.8, 4); addBox(T.x, T.z - 8, 2.5, 2, T.top, T.top + 2.8);
      for (const [a, b, c, d] of [[-13, 0, .2, 26], [13, 0, .2, 26], [0, -13, 26, .2]]) B.box(PAL.white, T.x + a, T.top + .9, T.z + b, c, .15, d);
      B.box(PAL.wood, T.x, T.top - .1, T.z + 15, 2.4, .3, 6); addBox(T.x, T.z + 15, 1.2, 3, T.top - .4, T.top + .05); B.cyl(PAL.red, T.x + 9, T.top + 9, T.z - 9, .25, 18);
      const s = sign('SKYLINE', 9, 2.2, '#f2745a'); add(s, T.x, BASE + 5.6, T.z + 13.7);
    }
    if (k === 'park') {
      B.cyl(PAL.grass, cx, BASE + .1, cz, 30, .3, 0, 0, 0, 24).cyl(PAL.cream, cx, BASE + .4, cz - 10, 6, .8, 0, 0, 0, 16).cyl(PAL.sea, cx, BASE + .75, cz - 10, 5.4, .2, 0, 0, 0, 16).cyl(PAL.cream, cx, BASE + 1.4, cz - 10, .6, 2.6).ball(PAL.pale, cx, BASE + 3, cz - 10, 1.1, .7, 1.1); addCyl(cx, cz - 10, 6, BASE - 1, BASE + .85);
      for (let i = 0; i < 9; i++) { const a = i / 9 * 6.28; plant(cx + Math.cos(a) * 24, cz + Math.sin(a) * 24, 0, .9 + rand() * .3); }
    }
    if (k === 'skate') {
      ramp(B, cx, cz - 24, Math.PI, 7, 30, 2.4, 1.9, PAL.teal); ramp(B, cx, cz + 24, 0, 7, 30, 2.4, 1.9, PAL.teal);
      ramp(B, cx - 6, cz - 5, 0, 5, 8, 1.1, 1, PAL.mustard); B.box(PAL.mustard, cx - 6, BASE + .55, cz, 8, 1.1, 5); addBox(cx - 6, cz, 4, 2.5, BASE - 1, BASE + 1.1); ramp(B, cx - 6, cz + 5, Math.PI, 5, 8, 1.1, 1, PAL.mustard);
      ramp(B, cx + 11, cz, Math.PI / 2, 4.5, 5, 1.3, 1.2, PAL.coral); rail3(B, cx + 5, BASE + .62, cz + 10.5, cx + 5, BASE + .62, cz + 1); rail3(B, cx - 15, BASE + .5, cz - 9, cx - 15, BASE + .5, cz + 9); rail3(B, cx + 19, BASE + 1, cz - 6, cx + 19, BASE + .4, cz + 8);
    }
    if (k === 'licence') {
      building(B, cx, cz - 6, 40, 26, 11, PAL.mustard); B.box(PAL.dark, cx, BASE + 1.6, cz + 7.1, 5, 3.2, .3).box(PAL.white, cx, BASE + 3.6, cz + 9, 9, .4, 4); for (const s of [-4, 4]) B.cyl(PAL.white, cx + s, BASE + 1.8, cz + 10.6, .2, 3.6);
      const s = sign('LICENCE CENTRE', 22, 3.4, '#1f4fa3', '#fff'); add(s, cx, BASE + 8.6, cz + 7.25);
    }
    for (const s of [-1, 1]) for (const t of [-24, 0, 24]) if (k !== 'park' && !(k === 'licence' && s > 0 && !t)) { plant(cx + s * 31.5, cz + t, 0, .62); plant(cx + t, cz + s * 31.5, 0, .62); }
    add(B.mesh());
  }
  const Y = new Builder(); // licence test yard
  for (let i = 0; i < 5; i++) Y.box(PAL.line, 206 + i * 5, BASE + .09, 111, .2, .06, 11); Y.box(PAL.line, 216, BASE + .09, 105.5, 20, .06, .2);
  building(Y, 278, 138, 14, 12, 5, PAL.coral); add(Y.mesh());
}
export const BAY = { x: 213.5, z: 111.5 };

function sock(x, y, z, k = 1) { const b = new Builder(); [PAL.coral, PAL.white, PAL.coral, PAL.white, PAL.coral].forEach((c, i) => b.geo(new THREE.CylinderGeometry(.62 - i * .09, .71 - i * .09, .8, 8, 1, true), c, 0, 0, .4 + i * .8, 1, 1, 1, Math.PI / 2)); const o = b.mesh(matDS); o.rotation.order = 'YXZ'; o.scale.setScalar(k); add(o, x, y, z); socks.push({ o }); }
function airfield() {
  const B = new Builder(), y = BASE;
  for (const [z, c] of [[-85, PAL.coral], [-45, PAL.teal]]) { const pts = []; for (let i = 0; i <= 8; i++) { const a = Math.PI * i / 8; pts.push([-Math.cos(a) * 14, Math.sin(a) * 9 + 3]); } pts.push([14, 0], [-14, 0]); B.prism(c, pts, 26, -800, y, z); B.box(PAL.dark, -813.1, y + 4, z, .3, 8, 20); for (const [hz, a, b] of [[13.9, -1, 5], [12.2, 4.8, 8.4], [8.8, 8.2, 10.9], [4.4, 10.7, 12]]) addBox(-800, z, 13, hz, y + a, y + b); }
  B.box(PAL.cream, -806, y + 8, 105, 7, 16, 7).box(PAL.glass, -806, y + 18, 105, 10, 4, 10).box(PAL.coral, -806, y + 20.5, 105, 11, 1, 11); addBox(-806, 105, 4, 4, y - 1, y + 21);
  building(B, -800, 20, 16, 40, 7, PAL.white); B.rod(PAL.white, -878, y, 150, -878, y + 7, 150, .12); add(B.mesh());
  add(sign('AIRFIELD', 14, 3, '#36a398'), -808.2, y + 5, 20, -Math.PI / 2);
  sock(-878, y + 6.8, 150);
}

export const stations = [['Town Central', 0, 235], ['Meadow', 800, 120], ['Lakeside', 500, -470], ['Airfield Halt', -650, -80]].map(([name, x, z]) => ({ name, x, z, s: rail.nearest(x, z).s }));
function railStuff() {
  const B = new Builder();
  for (const st of stations) {
    const p = rail.at(st.s), yaw = Math.atan2(p.tx, p.tz), rx = -p.tz, rz = p.tx, o = 5.1, y = BASE; // platform on the right-hand side
    const at = (f, s) => [p.x + p.tx * f + rx * s, p.z + p.tz * f + rz * s], put = (c, f, s, h, w, t, l) => { const q = at(f, s); B.box(c, q[0], y + h, q[1], w, t, l, 0, yaw, 0); };
    let q = at(0, o); addBox(q[0], q[1], 3, 45, y - 1, y + 1, yaw); put(PAL.pave, 0, o, .5, 6, 1, 90); put(PAL.mustard, 0, o - 2.7, 1.01, .5, .05, 90);
    put(PAL.coral, 0, o + .8, 4.6, 5, .3, 34); for (const f of [-15, -5, 5, 15]) put(PAL.dark, f, o + 2.6, 2.7, .25, 3.6, .25); for (const f of [-10, 10]) put(PAL.wood, f, o + 1.8, 1.5, .6, .2, 5);
    const m = at(38, o - 1); B.rod(PAL.dark, m[0], y, m[1], m[0], y + 3.4, m[1], .08).box(PAL.white, m[0], y + 3.4, m[1], .9, .9, .12, 0, yaw, 0).box(PAL.red, m[0], y + 3.4, m[1], .6, .6, .16, 0, yaw, Math.PI / 4);
    q = at(0, o - 1.6); const s = sign(st.name.toUpperCase(), 9, 1.5, '#1f4fa3'); add(s, q[0], y + 3.6, q[1], yaw + Math.PI / 2); st.at = at; st.yaw = yaw; st.door = at(0, 3.6);
  }
  add(B.mesh());
}
export const crossings = [[0, 'x'], [160, 'x'], [800, 'z'], [-650, 'z']].map(([v, ax], i) => {
  const t = [[0, -441], [160, 235], [800, -80], [-650, 80]][i], n = rail.nearest(...t), g = [], along = ax === 'x' ? [0, 1] : [1, 0];
  for (const s of [-1, 1]) {
    const y = roadE(...t), base = new Builder().box(PAL.dark, 0, .7, 0, .5, 1.4, .5).rod(PAL.white, -.5, 0, 0, -.5, 3, 0, .08).box(PAL.red, -.5, 2.6, 0, .9, .35, .2).mesh();
    const arm = new Builder(); for (let k = 0; k < 6; k++) arm.box(k % 2 ? PAL.white : PAL.red, k + .5, 0, 0, 1, .22, .16); const a = arm.mesh(); a.position.y = 1.2; const G = new THREE.Group(); G.add(base, a);
    // stand on the right-hand edge for traffic heading toward the line
    const dir = [-s * along[0], -s * along[1]], r = [-dir[1], dir[0]]; add(G, t[0] + along[0] * s * 6 + r[0] * 5.8, y, t[1] + along[1] * s * 6 + r[1] * 5.8, Math.atan2(-dir[0], -dir[1]) + Math.PI);
    g.push(a);
  }
  return { x: t[0], z: t[1], s: n.s, arms: g, k: 0 };
});

function countryside() {
  const B = new Builder(), y = BASE;
  // summit
  B.box(PAL.wood, MT.x, SUMMIT + .25, MT.z + 40, 17, .3, 24); for (const x of [-8, -2.7, 2.7, 8]) B.box(PAL.dark, MT.x + x, SUMMIT - 2.5, MT.z + 50, .3, 5.4, .3); addBox(MT.x, MT.z + 40, 8.5, 12, SUMMIT - 3, SUMMIT + .4);
  B.box(PAL.brick, MT.x - 22, SUMMIT + 2, MT.z - 12, 10, 4, 8).prism(PAL.snow, [[-5, 0], [0, 3.4], [5, 0]], 11.5, MT.x - 22, SUMMIT + 4, MT.z - 12); addBox(MT.x - 22, MT.z - 12, 5, 4, SUMMIT - 3, SUMMIT + 5);
  B.rod(PAL.white, MT.x + 14, SUMMIT, MT.z + 24, MT.x + 14, SUMMIT + 6, MT.z + 24, .1); sock(MT.x + 14, SUMMIT + 5.8, MT.z + 24);
  sock(TOWER.x + 9, TOWER.top + 17, TOWER.z - 9, 1.4); { const x = FIELD.x + 30, z = FIELD.z - 50, h = heightAt(x, z); B.rod(PAL.white, x, h, z, x, h + 7, z, .1); sock(x, h + 6.8, z); }
  // dirt jumps: four tabletops in a row, then a berm to turn on
  for (let i = 0; i < 4; i++) {
    const x = -88 + i * 40, z = DIRT.z, k = 1.35 + i * .18, g = Math.min(heightAt(x - 4, z), heightAt(x + 6, z)), top = 5 + i * .7; ramp(B, x - 2.6, z, Math.PI / 2, 5.2, 7, k, 1.45, PAL.dirt, g);
    B.box(PAL.dirt, x + top / 2, g + k / 2 - .3, z, top, k + .6, 7); const o = addBox(x + top / 2, z, top / 2, 3.5, g - 1, g + k); ramp(B, x + top + 3.4, z, -Math.PI / 2, 6.8, 7, k, 1, PAL.dirt, g); o.k = 7;
    for (const s of [-1, 1]) B.rod(PAL.white, x, g, z + s * 4.2, x, g + k + 1.2, z + s * 4.2, .06).box([PAL.coral, PAL.mustard, PAL.teal, PAL.plum][i], x + .5, g + k + .9, z + s * 4.2, .9, .5, .05);
  }
  // jumps by the ring road
  ramp(B, 300, 905, 0, 9, 7, 2.2, 1.3, PAL.coral, heightAt(300, 905) - .4); ramp(B, 560, 20, Math.PI / 2, 10, 8, 2.6, 1.3, PAL.coral, heightAt(560, 20) - .6); ramp(B, -900, 372, 0, 9, 9, 2.2, 1.3, PAL.coral);
  // lake hut, benches and a pier of flags
  B.box(PAL.coral, LAKE.x + 18, y + 2, LAKE.z + 148, 12, 4, 7).prism(PAL.snow, [[-4.4, 0], [0, 3], [4.4, 0]], 13, LAKE.x + 18, y + 4, LAKE.z + 148); addBox(LAKE.x + 18, LAKE.z + 148, 6, 3.5, y - 1, y + 5);
  for (let i = 0; i < 16; i++) { const a = i / 16 * 6.283, x = LAKE.x + Math.cos(a) * 133, z = LAKE.z + Math.sin(a) * 133; if (Math.abs(x - 757) < 9 && z > LAKE.z) continue; B.rod(PAL.dark, x, y, z, x, y + 2.4, z, .07).box([PAL.coral, PAL.mustard, PAL.teal][i % 3], x, y + 2, z, .1, .7, 1, 0, -a, 0); }
  // cottages along the ring road
  for (let i = 0; i < 46; i++) {
    const p = ring.P[Math.floor(rand() * ring.P.length)], s = rand() > .5 ? 1 : -1, o = 17 + rand() * 12, x = p.x + p.tz * o * s, z = p.z - p.tx * o * s, h = heightAt(x, z), yaw = Math.atan2(-p.tz * s, p.tx * s);
    if (h < 6 || kindAt(x, z) === 6 || x < -735 || Math.hypot(x - 757, z + 590) < 40 || Math.hypot(x - 1000, z - 330) < 45 || Math.abs(x - 170) < 20 || Math.abs(z + 80) < 16 || segD(x, z, RIV) < 40 || rail.nearest(x, z).d < 16 || roads.some(r => r !== ring && r.nearest(x, z).d < 16) || skiR(x, z) < 425 || boxD(x, z, COURSE.x0, COURSE.z0, COURSE.x1, COURSE.z1) < 6 || solids.some(q => q.t === 0 && Math.hypot(q.x - x, q.z - z) < 15)) continue;
    const c = TINT[i % 8], m = new THREE.Matrix4().makeRotationY(yaw).setPosition(x, h, z), b = new Builder();
    b.box(c, 0, 1.6, 0, 9, 4.4, 7).prism(i % 3 ? PAL.brick : PAL.plum, [[-4.2, 0], [0, 3.2], [4.2, 0]], 10, 0, 3.7, 0).box(PAL.dark, 0, 1.1, 3.55, 1.3, 2.4, .15).box(PAL.glass, -2.8, 1.9, 3.55, 1.6, 1.4, .15).box(PAL.glass, 2.8, 1.9, 3.55, 1.6, 1.4, .15).box(PAL.white, 2.8, 5.6, -1, 1, 3.6, 1);
    b.P.forEach((_, k) => { if (k % 3) return; const v = new THREE.Vector3(b.P[k], b.P[k + 1], b.P[k + 2]).applyMatrix4(m), n = new THREE.Vector3(b.N[k], b.N[k + 1], b.N[k + 2]).transformDirection(m); B.P.push(v.x, v.y, v.z); B.N.push(n.x, n.y, n.z); B.C.push(b.C[k], b.C[k + 1], b.C[k + 2]); });
    addBox(x, z, 4.5, 3.5, h - 1, h + 5.5, yaw);
  }
  // beach umbrellas
  for (let i = 0; i < 22; i++) { const x = -330 + rand() * 740, z = 1045 + rand() * 22, h = heightAt(x, z); if (h < 2.6 || Math.abs(x + 440) < 60 || Math.abs(x - 306) < 24) continue; B.rod(PAL.white, x, h, z, x, h + 2.4, z, .06).cone([PAL.coral, PAL.teal, PAL.mustard][i % 3], x, h + 2.5, z, 1.7, .8, 8).box(PAL.white, x + 1.6, h + .3, z, .8, .15, 2); }
  add(B.mesh());
  add(sign('FROZEN LAKE', 8, 1.8, '#3f7fd0'), LAKE.x + 18, y + 3, LAKE.z + 151.7); add(sign('DIRT JUMPS', 7, 1.6, '#a8703f'), DIRT.x0 + 8, heightAt(DIRT.x0 + 8, DIRT.z - 7) + 2.6, DIRT.z - 7.5, .5); add(sign('SUMMIT', 6, 1.6, '#7c4c7d'), MT.x - 22, SUMMIT + 3, MT.z - 7.8);
  // woods
  let n = 0;
  for (let i = 0; i < 9000 && n < 1500; i++) {
    const x = (rand() * 2 - 1) * 1300, z = (rand() * 2 - 1) * 1300, h = heightAt(x, z), k = kindAt(x, z), mt = mtR(x, z) < 430;
    if (h < 6 || h > 215 || (k !== 0 && k !== 5) || fbm(x / 130, z / 130) < (mt ? .4 : .53) || Math.hypot(x - FIELD.x, z - FIELD.z) < 115 || Math.hypot(x, z) < 240 || (Math.abs(x + 890) < 125 && Math.abs(z) < 460) || Math.hypot(x - 235, z - 90) < 100 || (x > DIRT.x0 - 14 && x < DIRT.x1 + 14 && Math.abs(z - DIRT.z) < 16)) continue;
    if (boxD(x, z, PARK.x0, PARK.z0, PARK.x1, PARK.z1) < 4 && !(x > -240 && z < -165 && Math.abs(Math.sin(x * 7.3 + z * 3.1)) > .9)) continue;
    if (boxD(x, z, COURSE.x0, COURSE.z0, COURSE.x1, COURSE.z1) === 0 && (holes.some(q => holeD(x, z, q) < q.w / 2 + 5 || Math.hypot(x - q.g[0], z - q.g[1]) < q.g[2] + 11 || q.sand.some(s => Math.hypot(x - s[0], z - s[1]) < 13)) || ponds.some(q => Math.hypot(x - q.x, z - q.z) < q.r + 7) || Math.hypot(x - CLUB.x, z - CLUB.z) < 34 || (z < 445 && x < 560) || boxD(x, z, MINI.x - MINI.hx, MINI.z - MINI.hz, MINI.x + MINI.hx, MINI.z + MINI.hz) < 10 || mt)) continue;
    if (k === 5 && Math.hypot(x - LAKE.x, z - LAKE.z) < 150 || skiR(x, z) < 420) continue;
    let clear = true; for (const [a, b] of [[9, 0], [-9, 0], [0, 9], [0, -9], [6, 6], [-6, 6], [6, -6], [-6, -6]]) { const q = kindAt(x + a, z + b); if (q === 1 || q === 2 || q === 6 || q === 3) clear = false; }
    if (!clear || (Math.abs(x - MT.x) < 40 && z > MT.z && z < -800) || near(x, z).some(o => o.t === 0 && Math.hypot(o.x - x, o.z - z) < 11)) continue;
    plant(x, z, mt || k === 5 || rand() < .3 ? 1 : 0, .8 + rand() * .8); n++;
  }
}

function skiTrees() { // woods between the runs, thick enough to feel like glades
  const R = rng(555); let n = 0;
  for (let i = 0; i < 6000 && n < 330; i++) {
    const a = R() * 6.283, r = 30 + Math.sqrt(R()) * 385, x = SKI.x + Math.sin(a) * r, z = SKI.z + Math.cos(a) * r, h = heightAt(x, z), dx = x - SKI.x, dz = z - SKI.z, u = dx * su + dz * sw, v = -dx * sw + dz * su, s = Math.hypot(heightAt(x + 4, z) - heightAt(x - 4, z), heightAt(x, z + 4) - heightAt(x, z - 4)) / 8;
    if (h < 6 || s > .9 || kindAt(x, z) !== 5 || fbm(x / 60 + 7, z / 60) < .42 || u > 352 && Math.abs(v) < 150 || Math.abs(v - 24) < 11 && u > -10 || ring.nearest(x, z).d < 14 || runs.some(q => q.nearest(x, z).d < q.w / 2 + 3.5) || trees.some(t => Math.hypot(t[0] - x, t[1] - z) < 4.5)) continue;
    plant(x, z, 1, .85 + R() * .85); n++;
  }
}

function boulders() { // loose rock on steep ground, so cliffs read as something to climb
  const g = new THREE.IcosahedronGeometry(1, 0), n = 1500, I = new THREE.InstancedMesh(g, snowable(new THREE.MeshToonMaterial({ gradientMap: mat.gradientMap })), n), m = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), c = new THREE.Color(); let i = 0;
  for (let t = 0; t < 60000 && i < n; t++) { const x = MT.x + (rand() * 2 - 1) * 460, z = MT.z - 290 + rand() * 730, h = heightAt(x, z); if (h < 6 || kindAt(x, z) === 1 || thunder.nearest(x, z).d < 24) continue; const s = Math.hypot(heightAt(x + 3, z) - heightAt(x - 3, z), heightAt(x, z + 3) - heightAt(x, z - 3)) / 6; if (s < .75) continue; const r = .4 + rand() * rand() * 2.4; m.compose(new THREE.Vector3(x, h, z), q.setFromEuler(e.set(rand() * 6, rand() * 6, rand() * 6)), new THREE.Vector3(r * 1.3, r * .8, r)); I.setMatrixAt(i, m); I.setColorAt(i, c.set([0xb9a59a, 0x9c8c8d, 0xcbbab0][Math.floor(rand() * 3)])); i++; }
  I.count = i; I.receiveShadow = true; I.computeBoundingSphere(); add(I);
}
const sway = `#include <project_vertex>
  #ifdef USE_INSTANCING
  float tk=max(transformed.y-1.2,0.);tk=tk*tk*.0032;float tp=instanceMatrix[3].x*.05+instanceMatrix[3].z*.037;
  vec2 td=uWind.xy*tk*(.55+.45*sin(uWind.z*1.9+tp)+.18*sin(uWind.z*4.7+tp*3.));
  mvPosition.xyz+=mat3(viewMatrix)*vec3(td.x,0.,td.y);gl_Position=projectionMatrix*mvPosition;
  #endif`;
export const leafy = mat.clone(); // tree tops lean and sway with the wind
leafy.onBeforeCompile = s => { s.uniforms.uWind = treeWind; s.vertexShader = 'uniform vec3 uWind;\n' + s.vertexShader.replace('#include <project_vertex>', sway); }; snowable(leafy, 1, .3);
// broadleaf trees blossom in spring, turn one by one in fall and stand bare in winter
const HASH = 'fract(sin(dot(instanceMatrix[3].xz,vec2(12.9898,78.233)))*43758.5453)', DROP = `#include <begin_vertex>
  #ifdef USE_INSTANCING
  { float lh=${HASH},lf=step(color.r*1.2,color.g),b=smoothstep(lh*.5+.3,lh*.5+.5,uYr.z);transformed=mix(transformed,vec3(.2,3.9,.1),lf*b); }
  #endif`;
export const leafyR = mat.clone(); leafyR.onBeforeCompile = s => { s.uniforms.uWind = treeWind; s.uniforms.uYr = season; s.vertexShader = 'uniform vec3 uWind;uniform vec4 uYr;varying vec2 vLf;\n' + s.vertexShader.replace('#include <begin_vertex>', DROP).replace('#include <project_vertex>', sway + `
  vLf=vec2(0.);
  #ifdef USE_INSTANCING
  vLf=vec2(${HASH},step(color.r*1.2,color.g));
  #endif`); s.fragmentShader = 'varying vec2 vLf;\n' + s.fragmentShader.replace('#include <color_fragment>', `#include <color_fragment>
  if(vLf.y>.5){ vec3 c=diffuseColor.rgb;float l=c.g*1.9,h=vLf.x;vec3 b=h<.24?vec3(.90,.42,.58):h<.4?vec3(.95,.84,.87):c*vec3(1.05,1.16,.85);if(h<.4)b*=.55+.5*l;
    vec3 f=(h<.34?vec3(.72,.13,.03):h<.68?vec3(.86,.31,.03):vec3(.85,.55,.05))*(.45+.62*l);c=mix(c,b,uYr.x);c=mix(c,f,smoothstep(h*.55+.05,h*.55+.35,uYr.y));diffuseColor.rgb=mix(c,vec3(.36,.2,.09),uYr.z*.7); }`); }; snowable(leafyR, 1, .3);
const shade = new THREE.MeshDepthMaterial({ depthPacking: THREE.RGBADepthPacking }); shade.onBeforeCompile = s => { s.uniforms.uYr = season; s.vertexShader = 'attribute vec3 color;uniform vec4 uYr;\n' + s.vertexShader.replace('#include <begin_vertex>', DROP); };
function forest() {
  { const r = rng(77); for (let i = 0; i < 150; i++) { const a = r() * 6.283, d = Math.sqrt(r()) * 158, x = WILD.x + Math.cos(a) * d, z = WILD.z + Math.sin(a) * d, k = r() < .55 ? 1 : 0, s = .8 + r() * .5; if (x < -352 || Math.hypot(x - WILD.lodge[0], z - WILD.lodge[1]) < 78 && z < 560 && x > -240 || Math.abs(heightAt(x + 2, z) - heightAt(x - 2, z)) + Math.abs(heightAt(x, z + 2) - heightAt(x, z - 2)) > 2.6) continue; plant(x, z, k, s); } } // extra cover in the hunting grounds
  const bare = new Builder().cyl(PAL.wood, 0, 1.4, 0, .26, 3, 0, 0, 0, 6); for (const [x, y, z, r] of [[0, 5.5, .1, .11], [1.25, 4.9, .3, .09], [-1.2, 5, -.2, .09], [.3, 4.7, 1.2, .08], [-.2, 4.8, -1.25, .08], [.8, 5.4, -.7, .06], [-.8, 5.5, .7, .06]]) { bare.rod(PAL.wood, 0, 2.5 + r * 6, 0, x * .55, 3.9, z * .55, r * 1.25, 5).rod(PAL.wood, x * .55, 3.9, z * .55, x, y, z, r * .8, 4); }
  const round = bare.ball(PAL.leaf2, 0, 4.3, 0, 2.1, 1.9, 2.1).ball(PAL.leaf, .9, 3.6, .5, 1.4).build();
  const pine = new Builder().cyl(PAL.wood, 0, .8, 0, .26, 1.8, 0, 0, 0, 6).cone(PAL.pine, 0, 3, 0, 2, 3.4, 7).cone(PAL.pine, 0, 5, 0, 1.45, 2.8, 7).cone(PAL.leaf, 0, 6.7, 0, .9, 2.1, 7).build();
  const cells = new Map(); trees.forEach(t => { const k = Math.floor(t[0] / 400) + ',' + Math.floor(t[1] / 400) + ',' + t[2]; (cells.get(k) ?? cells.set(k, []).get(k)).push(t); });
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), c = new THREE.Color(), up = new THREE.Vector3(0, 1, 0);
  for (const [k, L] of cells) {
    const I = new THREE.InstancedMesh(k.endsWith('1') ? pine : round, k.endsWith('1') ? leafy : leafyR, L.length); I.castShadow = true; if (k.endsWith('0')) I.customDepthMaterial = shade;
    L.forEach(([x, z, , s], i) => { const h = heightAt(x, z); m.compose(new THREE.Vector3(x, h - .1, z), q.setFromAxisAngle(up, x * 7), new THREE.Vector3(s, s * (.9 + (x * 13 % 1 + 1) % 1 * .3), s)); I.setMatrixAt(i, m); const snow = kindAt(x, z) === 5; const v = .88 + ((z * 3.7 % 1) + 1) % 1 * .2; I.setColorAt(i, snow ? c.setRGB(1.5, 1.35, 1.5) : c.setRGB(v, v, v * .95)); });
    I.computeBoundingSphere(); add(I);
  }
}

export let sky, sea, clouds; export const grey = { value: 0 }; // how far the sky has clouded over
const skyM = new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.BackSide, fog: false, depthWrite: false }); skyM.onBeforeCompile = s => { s.uniforms.uGrey = grey; s.uniforms.uDark = dark; s.uniforms.uDusk = dusk; s.fragmentShader = 'uniform float uGrey,uDark,uDusk;\n' + s.fragmentShader.replace('#include <color_fragment>', '#include <color_fragment>\ndiffuseColor.rgb=mix(diffuseColor.rgb,vec3(.86,.89,.94),uGrey);\ndiffuseColor.rgb=mix(diffuseColor.rgb,diffuseColor.rgb*vec3(1.02,.66,.52)+vec3(.10,.02,.02),uDusk*.8);\ndiffuseColor.rgb=mix(diffuseColor.rgb,diffuseColor.rgb*vec3(.10,.115,.24)+vec3(.012,.016,.05),uDark);'); };
function atmosphere() {
  const g = new THREE.SphereGeometry(3000, 24, 16), p = g.attributes.position, c = [], a = new THREE.Color(PAL.haze), b = new THREE.Color(0x8fd0ea), d = new THREE.Color(PAL.sky), t = new THREE.Color();
  for (let i = 0; i < p.count; i++) { const h = p.getY(i) / 3000; t.copy(a).lerp(b, sstep(.0, .16, h)).lerp(d, sstep(.12, .6, h)); c.push(t.r, t.g, t.b); }
  g.setAttribute('color', new THREE.Float32BufferAttribute(c, 3)); sky = new THREE.Mesh(g, skyM); sky.renderOrder = -1; sky.frustumCulled = false; add(sky);
  const cv = document.createElement('canvas'); cv.width = cv.height = 256; const x = cv.getContext('2d'); x.fillStyle = '#2b9bb0'; x.fillRect(0, 0, 256, 256); x.strokeStyle = '#6cc7d0'; x.lineWidth = 3; x.lineCap = 'round';
  for (let i = 0; i < 16; i++) { const px = rand() * 210 + 10, py = rand() * 240 + 8, l = 14 + rand() * 26; x.beginPath(); x.moveTo(px, py); x.quadraticCurveTo(px + l / 2, py - 7, px + l, py); x.stroke(); }
  const T = new THREE.CanvasTexture(cv); T.wrapS = T.wrapT = THREE.RepeatWrapping; T.repeat.set(110, 110); T.anisotropy = 8;
  sea = new THREE.Mesh(new THREE.PlaneGeometry(8000, 8000).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ map: T, side: THREE.DoubleSide })); add(sea, 0, SEA, 0);
  const cb = new Builder().ball(0xffffff, 0, 0, 0, 20, 9, 14).ball(0xffffff, 17, -2, 4, 14, 6, 10).ball(0xffffff, -18, -2, -2, 15, 6, 11).ball(0xffffff, 4, 5, -5, 11, 7, 9).build();
  clouds = new THREE.InstancedMesh(cb, new THREE.MeshToonMaterial({ vertexColors: true, color: 0xb8b4c4, emissive: 0x58554f, gradientMap: matDS.gradientMap, fog: false }), 46); clouds.frustumCulled = false; const m = new THREE.Matrix4(), q = new THREE.Quaternion();
  for (let i = 0; i < 46; i++) { const th = thermals[i], s = 1 + rand() * 1.3; cloudSpots.push({ th: !!th, x: th ? th.x : (rand() * 2 - 1) * 1900, y: th ? 470 : 390 + rand() * 190, z: th ? th.z : (rand() * 2 - 1) * 1900, r: rand() * 6, s }); } add(clouds);
}
// rising air for the glider: each sits under a cloud
export const thermals = [[120, -560], [-250, -120], [330, 60], [-560, 180], [600, -330], [60, 560], [-880, -480], [820, 620]].map(([x, z]) => ({ x, z, r: 62 }));
function thermalMarks() {
  const g = new THREE.TorusGeometry(1, .012, 4, 32).rotateX(Math.PI / 2); const I = new THREE.InstancedMesh(g, new THREE.MeshBasicMaterial({ color: 0xfff6d8, transparent: true, opacity: .75, depthWrite: false }), thermals.length * 7); I.frustumCulled = false; add(I); return I;
}
export let thermalMesh;

// landing targets for parachutes
export const targets = [[40, -28, 14, 'Town park'], [235, 60, 14, 'Test yard'], [FIELD.x - 40, FIELD.z + 30, 18, 'Balloon Meadow'], [-840, 180, 18, 'Airfield'], [100, 1060, 16, 'Beach'], [LAKE.x, LAKE.z, 20, 'Frozen Lake']].map(([x, z, r, name]) => ({ x, z, r, name }));
function bulls() { const B = new Builder(); for (const t of targets) { const y = t.name === 'Town park' ? BASE + .27 : heightAt(t.x, t.z) + .14; [[1, PAL.white], [.72, PAL.red], [.45, PAL.white], [.2, PAL.red]].forEach(([k, c], i) => B.cyl(c, t.x, y + i * .03, t.z, t.r * k, .04, 0, 0, 0, 28)); } add(B.mesh(matLayer[2], false, true)); }

terrain(); strips(); bridges(); town(); airfield(); railStuff(); countryside(); course(); skiTrees(); forest(); boulders(); atmosphere(); thermalMesh = thermalMarks(); bulls();
world.traverse(o => { if (o.isMesh && !o.isInstancedMesh) { o.updateMatrixWorld(); o.matrixAutoUpdate = false; } });
for (const s of socks) s.o.matrixAutoUpdate = true; for (const c of crossings) for (const a of c.arms) a.matrixAutoUpdate = true; sky.matrixAutoUpdate = true;

/* ---------- map picture ---------- */
export function drawMap(size = 640) {
  const c = document.createElement('canvas'); c.width = c.height = size; const x = c.getContext('2d'), I = x.createImageData(size, size), t = new THREE.Color();
  const C = [PAL.grass, PAL.road, PAL.pave, PAL.ice, PAL.sand, PAL.snow, 0x7d3f4f, PAL.dirt];
  for (let j = 0; j < size; j++) for (let i = 0; i < size; i++) {
    const wx = (i + .5) / size * 2 * HALF - HALF, wz = (j + .5) / size * 2 * HALF - HALF, h = heightAt(wx, wz), k = kindAt(wx, wz); let s = 1;
    if (h < SEA && !(k === 1 || k === 6)) t.set(h < -3 ? 0x2b9bb0 : 0x55b7c2); else { t.set(C[k]); if (k === 0 || k === 5) { const e = heightAt(wx + 8, wz + 8) - h; s = clamp(1 - e * .045, .7, 1.15); if (k === 0 && h > 45) t.lerp(new THREE.Color(PAL.rock), clamp((h - 45) / 90)); } }
    const o = (j * size + i) * 4; I.data[o] = t.r * 255 * s; I.data[o + 1] = t.g * 255 * s; I.data[o + 2] = t.b * 255 * s; I.data[o + 3] = 255;
  }
  x.putImageData(I, 0, 0); const P = v => (v + HALF) / (2 * HALF) * size;
  const line = (r, col, w) => { x.strokeStyle = col; x.lineWidth = w; x.beginPath(); r.P.forEach((p, i) => i ? x.lineTo(P(p.x), P(p.z)) : x.moveTo(P(p.x), P(p.z))); if (r.closed) x.closePath(); x.stroke(); };
  roads.forEach(r => line(r, '#5b566b', 4.5)); roads.forEach(r => line(r, '#fff3d2', 2.4)); line(rail, '#2a1e3d', 2.6); x.setLineDash([4, 4]); line(rail, '#fff', 1.4); x.setLineDash([]); paintCourse(x, (a, b) => [P(a), P(b)], true); for (const p of ponds) { x.fillStyle = '#55b7c2'; x.beginPath(); x.arc(P(p.x), P(p.z), p.r / (2 * HALF) * size, 0, 7); x.fill(); } x.fillStyle = '#3fa66a'; x.fillRect(P(MINI.x - MINI.hx), P(MINI.z - MINI.hz), MINI.hx / HALF * size, MINI.hz / HALF * size); { const R = (a, b, w, h, c) => { x.fillStyle = c; x.fillRect(P(a - w / 2), P(b - h / 2), w / 2 / HALF * size, h / 2 / HALF * size); }; R(...PARK.soccer, 66, 44, '#4fae57'); R(...PARK.field, 74, 38, '#4fae57'); R(...PARK.hoops, 28, 15, '#d98246'); x.fillStyle = '#c98f5a'; x.beginPath(); x.moveTo(P(PARK.ball[0]), P(PARK.ball[1])); x.arc(P(PARK.ball[0]), P(PARK.ball[1]), 74 / 2 / HALF * size, -.785, .785); x.fill(); } x.lineCap = 'butt'; for (const r of runs) line(r, '#' + r.col.toString(16).padStart(6, '0'), 3); x.strokeStyle = '#2a1e3d'; x.lineWidth = 1.6; x.setLineDash([2, 3]); x.beginPath(); { const a = skiAt(384, 26), b = skiAt(10, 22); x.moveTo(P(a[0]), P(a[1])); x.lineTo(P(b[0]), P(b[1])); } x.stroke(); x.setLineDash([]);
  x.strokeStyle = '#7a5233'; x.lineWidth = 3.4; x.beginPath(); x.moveTo(P(300), P(1062)); x.lineTo(P(300), P(1198)); x.moveTo(P(286), P(1196)); x.lineTo(P(314), P(1196)); x.stroke();
  x.fillStyle = '#c4503f'; for (const s of solids) if (s.t === 0 && s.y1 - s.y0 > 6 && Math.abs(s.x) < 170) x.fillRect(P(s.x - s.hx), P(s.z - s.hz), s.hx / HALF * size, s.hz / HALF * size);
  return c;
}
