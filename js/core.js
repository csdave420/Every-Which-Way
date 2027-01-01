// Shared maths, the adjustable cel-shading material, and a small mesh builder.
import * as THREE from 'three';
THREE.ColorManagement.enabled = false;
export { THREE };

/* the screen as the game sees it: always wider than tall on a phone, even when the phone is held upright */
const upright = matchMedia('(orientation:portrait) and (pointer:coarse)');
export const view = { turn: false, w: 1, h: 1, read() { this.turn = upright.matches; this.w = this.turn ? innerHeight : innerWidth; this.h = this.turn ? innerWidth : innerHeight; }, at(e) { return this.turn ? { x: e.clientY, y: innerWidth - e.clientX } : { x: e.clientX, y: e.clientY }; } }; view.read();

export const clamp = (v, a = 0, b = 1) => v < a ? a : v > b ? b : v;
export const lerp = (a, b, t) => a + (b - a) * t;
export const sstep = (a, b, v) => { const t = clamp((v - a) / (b - a)); return t * t * (3 - 2 * t); };
export const damp = (a, b, k, dt) => a + (b - a) * (1 - Math.exp(-k * dt));
export const wrap = a => { a = (a + Math.PI) % (2 * Math.PI); return a < 0 ? a + Math.PI : a - Math.PI; };
export const dampAngle = (a, b, k, dt) => a + wrap(b - a) * (1 - Math.exp(-k * dt));
export function rng(s) {
  return () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
}

export const PAL = {
  ink: 0x2a1e3d, sky: 0x4aa3dc, haze: 0xfde6c8, sea: 0x2b9bb0, grass: 0x9ccb52, grass2: 0x74ab47, field: 0xebc650, field2: 0xc9d65a,
  sand: 0xf3dda3, rock: 0xa3908c, rock2: 0x857683, snow: 0xf6f8ff, ice: 0xbfe6f2, road: 0x5b566b, pave: 0xdccfbf, line: 0xfff3d2, dirt: 0xc99f6e,
  coral: 0xf2745a, cream: 0xf8e6c6, teal: 0x36a398, brick: 0xc4503f, blue: 0x3f7fd0, pale: 0x9accE0, mustard: 0xf2b53b, plum: 0x7c4c7d, white: 0xfffaf0,
  dark: 0x3a3350, steel: 0xb9b6c4, wood: 0xa8703f, leaf: 0x5c9e4a, leaf2: 0x86b944, pine: 0x3b7d5c, red: 0xe2483d, glass: 0x6fb4cf, skin: 0xe0a378
};

/* ---- cel shading: one gradient ramp shared by every material ---- */
export const look = { bands: 3, soft: .06, depth: .55, line: 1.4, sat: 1.05 };
export const LOOKS = {
  Comic: { bands: 3, soft: .06, depth: .55, line: 1.4, sat: 1.05 },
  Poster: { bands: 2, soft: 0, depth: .7, line: 2.4, sat: 1.3 },
  Soft: { bands: 5, soft: .5, depth: .45, line: .7, sat: .95 },
  Flat: { bands: 1, soft: 0, depth: .35, line: 1.8, sat: 1.1 },
  Off: { bands: 9, soft: 1, depth: .6, line: 0, sat: 1 }
};
const gd = new Uint8Array(256);
export const grad = new THREE.DataTexture(gd, 256, 1, THREE.RedFormat);
grad.minFilter = grad.magFilter = THREE.LinearFilter;
export const sunBase = new THREE.Color(1, 1, 1), sun = new THREE.DirectionalLight(0xffffff, 1), amb = new THREE.AmbientLight(0xffffff, 1);
export function applyLook() {
  const n = look.bands;
  for (let i = 0; i < 256; i++) {
    const t = clamp((i / 255 - .44) / .44);
    let v = t;
    if (n <= 1) v = 1;
    else if (n < 9) { const x = Math.min(t * n, n - 1e-4), f = Math.floor(x), r = x - f; v = (f + (f < n - 1 ? sstep(1 - look.soft - .02, 1, r) : 0)) / (n - 1); }
    gd[i] = Math.round(v * 255);
  }
  grad.needsUpdate = true;
  const a = 1 - look.depth * .75;
  amb.color.setRGB(a * .93, a * .92, a * 1.04); amb.intensity = Math.PI; ambBase.copy(amb.color);
  sun.color.setRGB((1 - a) * 1.08, (1 - a) * 1.03, (1 - a) * .92); sun.intensity = Math.PI; sunBase.copy(sun.color);
}
export const dark = { value: 0 }, dusk = { value: 0 }, ambBase = new THREE.Color(1, 1, 1); // how far night has fallen
// after dark, windows light up: they are found by their colour, so nothing else has to know about it
const windows = s => {
  s.uniforms.uDark = dark; s.vertexShader = 'varying vec3 vWn;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
      { vec4 wn=vec4(transformed,1.);
      #ifdef USE_INSTANCING
        wn=instanceMatrix*wn;
      #endif
      vWn=(modelMatrix*wn).xyz; }`);
  s.fragmentShader = 'varying vec3 vWn;uniform float uDark;\n' + s.fragmentShader.replace('#include <emissivemap_fragment>', `#include <emissivemap_fragment>
      if(uDark>.01){ vec3 k=vColor.rgb; float a=step(distance(k,vec3(.2549,.3137,.4353)),.004),b=step(distance(k,vec3(.3216,.3961,.5412)),.004)+step(distance(k,vec3(.4353,.7059,.8118)),.004),c=step(distance(k,vec3(1.,.8745,.6039)),.004),h=fract(sin(dot(floor(vWn/vec3(3.4,3.6,3.4)),vec3(12.98,78.23,37.72)))*4375.85);
      totalEmissiveRadiance+=uDark*(c+b*step(.3,h)+a*step(.72,h))*mix(vec3(.95,.72,.36),vec3(.62,.78,.95),step(.9,fract(h*7.3)))*.86; }`);
};
const M = (o = {}) => { const m = new THREE.MeshToonMaterial({ vertexColors: true, gradientMap: grad, ...o }); m.onBeforeCompile = windows; return m; };
export const mat = M(), matDS = M({ side: THREE.DoubleSide });
/* settled snow: the upward faces of anything outdoors turn white, in patches at first, as it builds up */
export const cover = { value: 0 }, season = { value: new THREE.Vector4(1, 0, 0, 0) }; // how much of the year is spring, fall and winter
export function snowable(m, max = 1, lo = .52, land = false, grass = land) { // land: also give snow on the ground soft drifts and shaded slopes, so you can read the hill
  const was = m.onBeforeCompile, key = 'snow' + land + grass + was.toString(); m.customProgramCacheKey = () => key;
  m.onBeforeCompile = (s, r) => {
    was.call(m, s, r); s.uniforms.uSnow = cover; s.uniforms.uYr = season; s.uniforms.uSn = { value: new THREE.Vector2(max, lo) };
    s.vertexShader = 'varying vec4 vSn;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
      { vec3 sn=objectNormal; vec4 sp=vec4(transformed,1.);
      #ifdef USE_INSTANCING
        sn=mat3(instanceMatrix)*sn; sp=instanceMatrix*sp;
      #endif
      vSn=vec4(normalize(mat3(modelMatrix)*sn).y,(modelMatrix*sp).xyz); }`);
    s.fragmentShader = 'varying vec4 vSn;uniform float uSnow;uniform vec2 uSn;uniform vec4 uYr;\n' + s.fragmentShader.replace('#include <color_fragment>', `#include <color_fragment>
      ${grass ? `{ vec3 c=diffuseColor.rgb;float gr=smoothstep(.02,.13,c.g-max(c.r*1.04,c.b)),l=c.g*1.7,n=.5+.5*sin(vSn.y*.043+sin(vSn.w*.031)*1.8)*sin(vSn.w*.037+sin(vSn.y*.021)*2.1);
      vec3 f=mix(vec3(.62,.40,.075),vec3(.42,.36,.085),n)*l,w=mix(vec3(.45,.44,.22),vec3(.36,.40,.19),n)*l;c=mix(c,c*vec3(.86,1.02,.8),uYr.x*gr);c=mix(c,f,uYr.y*gr*.8);c=mix(c,w,uYr.z*gr*.85);diffuseColor.rgb=c; }` : ''}
      { float q=.5+.25*sin(vSn.y*.31+sin(vSn.w*.23)*2.)+.25*sin(vSn.w*.37+sin(vSn.y*.19)*2.);
      float k=smoothstep(q*.7,q*.7+.3,uSnow*uSn.x)*smoothstep(uSn.y,uSn.y+.1,vSn.x)*step(2.3,vSn.z)*step(.001,uSnow);
      diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.965,.973,1.),k);
      ${land ? `float w=smoothstep(.86,.95,min(diffuseColor.r,min(diffuseColor.g,diffuseColor.b)));
      float u=sin(vSn.y*.21+vSn.z*.5+sin(vSn.w*.13)*2.2)*sin(vSn.w*.26-vSn.z*.35+sin(vSn.y*.09)*2.6),d=smoothstep(.52,.6,u)*.5+smoothstep(.985,.955,vSn.x)*.26+smoothstep(.945,.915,vSn.x)*.3+smoothstep(.9,.86,vSn.x)*.4;
      diffuseColor.rgb*=mix(vec3(1.),mix(vec3(1.),vec3(.8,.865,.965),clamp(d,0.,1.)),w);` : ''} }`);
  }; return m;
}
export const matG = snowable(M(), 1, .52, true), matS = snowable(M()), matSDS = snowable(M({ side: THREE.DoubleSide })), matBush = snowable(M(), 1, .52, false, true);
export const matLayer = [1, 2, 3, 4].map(i => snowable(M({ polygonOffset: true, polygonOffsetFactor: 0, polygonOffsetUnits: -i * 14 }), [.62, .36, .2, 0][i - 1]));

/* ---- outline pass: finds creases and silhouettes in the depth buffer ---- */
export function makePost(renderer) {
  const scene = new THREE.Scene(), cam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const m = new THREE.ShaderMaterial({
    depthTest: false, depthWrite: false,
    uniforms: { tC: { value: null }, tD: { value: null }, px: { value: new THREE.Vector2() }, thick: { value: 1 }, sat: { value: 1 }, near: { value: .4 }, far: { value: 4000 }, fd: { value: new THREE.Vector2(90, 520) }, ink: { value: new THREE.Color(PAL.ink) } },
    vertexShader: 'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}',
    fragmentShader: `precision highp float;varying vec2 u;uniform sampler2D tC;uniform highp sampler2D tD;uniform vec2 px;uniform float thick,sat,near,far;uniform vec2 fd;uniform vec3 ink;
    float w(vec2 o){float d=texture2D(tD,u+o*px).r;return (far-d*(far-near))/(near*far);}
    void main(){vec3 c=texture2D(tC,u).rgb;
      if(thick>.01){float t=max(thick,.75),a=w(vec2(0.)),e=max(abs(w(vec2(t,0.))+w(vec2(-t,0.))-2.*a),abs(w(vec2(0.,t))+w(vec2(0.,-t))-2.*a));
        e=max(e,.7*max(abs(w(vec2(t,t))+w(vec2(-t,-t))-2.*a),abs(w(vec2(-t,t))+w(vec2(t,-t))-2.*a)));
        float z=1./a,r=e*min(z,900.);float k=smoothstep(.012,.05,r)*(1.-smoothstep(fd.x,fd.y,z)*.94)*min(thick,1.);
        c=mix(c,ink,k*.92);}
      float g=dot(c,vec3(.3,.59,.11));c=mix(vec3(g),c,sat);gl_FragColor=vec4(c,1.);}`
  });
  scene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), m));
  let rt = null;
  return {
    fade(a, b) { m.uniforms.fd.value.set(a, b); },
    size(w, h, samples) {
      rt?.dispose(); rt?.depthTexture?.dispose();
      const d = new THREE.DepthTexture(w, h, THREE.UnsignedIntType);
      rt = new THREE.WebGLRenderTarget(w, h, { depthTexture: d, samples });
      m.uniforms.tC.value = rt.texture; m.uniforms.tD.value = d; m.uniforms.px.value.set(1 / w, 1 / h);
    },
    render(sc, c, ratio) {
      m.uniforms.thick.value = look.line * ratio; m.uniforms.sat.value = look.sat; m.uniforms.near.value = c.near; m.uniforms.far.value = c.far;
      renderer.setRenderTarget(rt); renderer.render(sc, c); renderer.setRenderTarget(null); renderer.render(scene, cam);
    }
  };
}

/* ---- mesh builder: many coloured primitives merged into one geometry ---- */
const G = {}, unit = (k, f) => G[k] ??= (g => g.index ? g.toNonIndexed() : g)(f());
const _m = new THREE.Matrix4(), _n = new THREE.Matrix3(), _e = new THREE.Euler(), _q = new THREE.Quaternion(), _p = new THREE.Vector3(), _s = new THREE.Vector3(), _v = new THREE.Vector3(), _c = new THREE.Color();
export class Builder {
  constructor() { this.P = []; this.N = []; this.C = []; }
  geo(g, col, x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1, rx = 0, ry = 0, rz = 0) {
    if (g.index) g = g.toNonIndexed();
    _m.compose(_p.set(x, y, z), _q.setFromEuler(_e.set(rx, ry, rz, 'YXZ')), _s.set(sx, sy, sz)); return this.mgeo(g, col, _m);
  }
  mgeo(g, col, m) {
    _n.getNormalMatrix(m); _c.set(col); const p = g.attributes.position, n = g.attributes.normal;
    for (let i = 0; i < p.count; i++) {
      _v.fromBufferAttribute(p, i).applyMatrix4(m); this.P.push(_v.x, _v.y, _v.z);
      _v.fromBufferAttribute(n, i).applyMatrix3(_n).normalize(); this.N.push(_v.x, _v.y, _v.z); this.C.push(_c.r, _c.g, _c.b);
    }
    return this;
  }
  box(col, x, y, z, w, h, d, rx, ry, rz) { return this.geo(unit('b', () => new THREE.BoxGeometry(1, 1, 1)), col, x, y, z, w, h, d, rx, ry, rz); }
  cyl(col, x, y, z, r, h, rx, ry, rz, seg = 10, top = 1) { return this.geo(unit('c' + seg + '_' + top, () => new THREE.CylinderGeometry(top, 1, 1, seg)), col, x, y, z, r, h, r, rx, ry, rz); }
  cone(col, x, y, z, r, h, seg = 8, rx, ry, rz) { return this.geo(unit('k' + seg, () => new THREE.ConeGeometry(1, 1, seg)), col, x, y, z, r, h, r, rx, ry, rz); }
  ball(col, x, y, z, rx, ry = rx, rz = rx, det = 1) { return this.geo(unit('s' + det, () => { const g = new THREE.IcosahedronGeometry(1, det); g.setAttribute('normal', g.attributes.position.clone()); return g; }), col, x, y, z, rx, ry, rz); }
  rod(col, ax, ay, az, bx, by, bz, r, seg = 6) {
    const d = new THREE.Vector3(bx - ax, by - ay, bz - az), L = d.length(); d.divideScalar(L);
    _m.compose(_p.set((ax + bx) / 2, (ay + by) / 2, (az + bz) / 2), _q.setFromUnitVectors(_s.set(0, 1, 0), d), new THREE.Vector3(r, L, r));
    return this.mgeo(unit('c' + seg + '_1', () => new THREE.CylinderGeometry(1, 1, 1, seg)), col, _m);
  }
  tri(a, b, c, col) {
    _p.set(b[0] - a[0], b[1] - a[1], b[2] - a[2]); _s.set(c[0] - a[0], c[1] - a[1], c[2] - a[2]); _p.cross(_s).normalize(); _c.set(col);
    for (const v of [a, b, c]) { this.P.push(...v); this.N.push(_p.x, _p.y, _p.z); this.C.push(_c.r, _c.g, _c.b); }
    return this;
  }
  quad(a, b, c, d, col) { return this.tri(a, b, c, col).tri(a, c, d, col); }
  // side silhouette [z,y,widthFactor] extruded across x (points run clockwise seen from +x)
  prism(col, pts, w, ox = 0, oy = 0, oz = 0) {
    const L = pts.map(p => [ox + w / 2 * (p[2] ?? 1), oy + p[1], oz + p[0]]), R = pts.map(p => [ox - w / 2 * (p[2] ?? 1), oy + p[1], oz + p[0]]), n = pts.length;
    let ar = 0; for (let i = 0; i < n; i++) { const a = pts[i], b = pts[(i + 1) % n]; ar += a[0] * b[1] - b[0] * a[1]; }
    const f = ar < 0;
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; f ? this.quad(L[i], R[i], R[j], L[j], col) : this.quad(L[j], R[j], R[i], L[i], col); }
    for (const [a, b, c] of THREE.ShapeUtils.triangulateShape(pts.map(p => new THREE.Vector2(p[0], p[1])), [])) {
      const area = (pts[b][0] - pts[a][0]) * (pts[c][1] - pts[a][1]) - (pts[c][0] - pts[a][0]) * (pts[b][1] - pts[a][1]);
      area < 0 ? (this.tri(L[a], L[b], L[c], col), this.tri(R[a], R[c], R[b], col)) : (this.tri(L[a], L[c], L[b], col), this.tri(R[a], R[b], R[c], col));
    }
    return this;
  }
  // body of rounded cross-sections: [z, halfWidth, halfHeight, centreY, colour?]
  loft(col, S, seg = 12) {
    const ring = s => Array.from({ length: seg }, (_, i) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * s[1], s[3] + Math.sin(a) * s[2], s[0]]; });
    const nrm = s => Array.from({ length: seg }, (_, i) => { const a = i / seg * Math.PI * 2; const v = new THREE.Vector3(Math.cos(a) * s[2], Math.sin(a) * s[1], 0).normalize(); return [v.x, v.y, v.z]; });
    for (let k = 0; k < S.length - 1; k++) {
      const a = ring(S[k]), b = ring(S[k + 1]), na = nrm(S[k]), nb = nrm(S[k + 1]); _c.set(S[k][4] ?? col);
      for (let i = 0; i < seg; i++) {
        const j = (i + 1) % seg;
        for (const [p, n] of [[a[i], na[i]], [a[j], na[j]], [b[i], nb[i]], [b[i], nb[i]], [a[j], na[j]], [b[j], nb[j]]]) { this.P.push(...p); this.N.push(...n); this.C.push(_c.r, _c.g, _c.b); }
      }
    }
    for (const [s, f] of [[S[0], 1], [S[S.length - 1], 0]]) { const r = ring(s), c = [0, s[3], s[0]], q = s[4] ?? col; for (let i = 0; i < seg; i++) { const j = (i + 1) % seg; f ? this.tri(c, r[j], r[i], q) : this.tri(c, r[i], r[j], q); } }
    return this;
  }
  build() {
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(this.P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(this.N, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(this.C, 3));
    g.computeBoundingSphere(); return g;
  }
  mesh(m = mat, cast = true, recv = true) { const o = new THREE.Mesh(this.build(), m); o.castShadow = cast; o.receiveShadow = recv; return o; }
}

export function sign(text, w, h, bg = '#1f4fa3', fg = '#fff', sub = '') {
  const c = document.createElement('canvas'), k = 512 / w; c.width = 512; c.height = Math.round(h * k); const x = c.getContext('2d');
  x.fillStyle = bg; x.fillRect(0, 0, c.width, c.height); x.strokeStyle = fg; x.lineWidth = 8; x.strokeRect(12, 12, c.width - 24, c.height - 24);
  x.fillStyle = fg; x.textAlign = 'center'; x.textBaseline = 'middle';
  let s = c.height * (sub ? .42 : .56); const F = z => `800 ${z}px Overpass, "Arial Narrow", Arial, sans-serif`; x.font = F(s);
  while (x.measureText(text).width > c.width - 70) { s *= .94; x.font = F(s); }
  x.fillText(text, 256, c.height * (sub ? .4 : .54)); if (sub) { x.font = F(c.height * .2); x.fillText(sub, 256, c.height * .74); }
  const t = new THREE.CanvasTexture(c); t.anisotropy = 4;
  return new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: t }));
}
