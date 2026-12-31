// The year: spring, summer, fall and winter take turns, and change the ground, the trees, the light, the wind and the snow.
import { THREE, season, sun, sunBase, clamp, sstep, damp } from './core.js';
import * as W from './world.js';
import { save } from './skills.js';
import { G, scene } from './play.js';
import { air, windAt } from './wind.js';
export const NAMES = ['Spring', 'Summer', 'Fall', 'Winter'], LONG = 720; // each one lasts twelve minutes
const SAY = ['Spring is here, and the trees are in blossom.', 'It’s summer. Warm air makes for better gliding.', 'It’s fall. The leaves are turning and the wind is picking up.', 'It’s winter. Snow is on its way, so get the skis out.'];
// wind, rising warm air, sunlight, haze
const LOOK = [[1.05, 1, 0xfffdf8, 0xfde9d4], [.88, 1.15, 0xffffff, 0xfde6c8], [1.25, .9, 0xfff4e4, 0xfbdcb4], [1.1, .7, 0xf3f7ff, 0xe9eef5]].map(([w, h, s, z]) => ({ w, h, s: new THREE.Color(s), z: new THREE.Color(z) }));
export const YR = { k: 0, w: [1, 0, 0, 0], haze: new THREE.Color(0xfde6c8), first: true }; const V = season.value, light = new THREE.Color(1, 1, 1);
export const setting = () => ['Changing', ...NAMES].includes(save.opt.season) ? save.opt.season : 'Changing', clock = () => ((+save.opt.year || 0) % (LONG * 4) + LONG * 4) % (LONG * 4), left = () => LONG - clock() % LONG;
const now = () => setting() === 'Changing' ? Math.floor(clock() / LONG) : NAMES.indexOf(setting());
export const winter = () => YR.k === 3;
G.toSeason = n => { const i = NAMES.findIndex(q => q.toLowerCase() === n); if (i < 0 || i === now()) return; if (setting() === 'Changing') save.opt.year = i * LONG + 1; else save.opt.season = NAMES[i]; G.dirty = true; }; // the hunting lodge uses this
G.seasonSync = t => { if (setting() === 'Changing' && Math.abs(t - clock()) > 4) save.opt.year = t; }; // friends playing together share one year
export function seasonTick(dt) {
  if (G.mode !== 'title' && setting() === 'Changing') save.opt.year = clock() + dt; const k = now(); if (k !== YR.k || YR.first) { YR.k = k; if (!YR.first && G.mode !== 'title') { G.say(SAY[k]); G.sfx('chime'); G.dirty = true; } }
  const fast = YR.first ? 1 : 1 - Math.exp(-dt / 7); YR.first = false; for (let i = 0; i < 4; i++) YR.w[i] += ((i === k) - YR.w[i]) * fast; V.set(YR.w[0], YR.w[2], YR.w[3], 0); let w = 0, h = 0; light.setRGB(0, 0, 0); YR.haze.setRGB(0, 0, 0); LOOK.forEach((L, i) => { const q = YR.w[i]; w += L.w * q; h += L.h * q; light.r += L.s.r * q; light.g += L.s.g * q; light.b += L.s.b * q; YR.haze.r += L.z.r * q; YR.haze.g += L.z.g * q; YR.haze.b += L.z.b * q; }); sun.color.copy(sunBase).multiply(light); air.season = G.calm ? 1 : w; air.heat = G.calm ? 1 : h;
}

/* ---------- petals in spring, leaves in fall ---------- */
const N = 420, g = new THREE.BufferGeometry(), seed = new Float32Array(N * 4); for (let i = 0; i < N * 4; i++) seed[i] = Math.random(); g.setAttribute('position', new THREE.BufferAttribute(new Float32Array(N * 3), 3)); g.setAttribute('s', new THREE.BufferAttribute(seed, 4)); g.setAttribute('q', new THREE.BufferAttribute(Float32Array.from({ length: N }, (_, i) => i / N), 1));
const drift = new THREE.Vector3(), m = new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, uniforms: { uC: { value: new THREE.Vector3() }, uD: { value: drift }, uT: { value: 0 }, uN: { value: 0 }, uS: { value: 800 }, uF: { value: 0 } },
  vertexShader: `attribute vec4 s;attribute float q;uniform vec3 uC,uD;uniform float uT,uN,uS;varying float a,h,r;
    void main(){vec3 B=vec3(44.,20.,44.),p=s.xyz*B+uD*(.7+.6*s.w);p.x+=sin(uT*1.1+s.w*40.)*1.3;p.z+=cos(uT*.9+s.y*40.)*1.3;p=mod(p-uC,B)-B*.5+uC;h=fract(s.x*17.3+s.w*5.1);r=uT*(1.2+2.*s.z)+s.w*30.;
      vec4 m=viewMatrix*vec4(p,1.);float d=-m.z;gl_Position=q<uN&&d>.9?projectionMatrix*m:vec4(2.,2.,2.,1.);gl_PointSize=clamp(uS*(.3+.2*s.y)/max(d,.1),4.,46.);a=smoothstep(.9,3.,d)*(1.-smoothstep(16.,22.,d));}`,
  fragmentShader: `uniform float uF;varying float a,h,r;void main(){vec2 c=gl_PointCoord-.5;float x=c.x*cos(r)-c.y*sin(r),y=c.x*sin(r)+c.y*cos(r),w=.24*(.35+.65*abs(cos(r*.7+h*9.)));float e=length(vec2(x/max(w,.07),y/.46));if(e>1.)discard;
      vec3 F=h<.34?vec3(.89,.32,.17):h<.7?vec3(.94,.55,.16):vec3(.95,.75,.25),S=h<.6?vec3(.98,.76,.85):vec3(1.,.93,.95);vec3 k=mix(S,F,uF);gl_FragColor=vec4(mix(k,k*.45,smoothstep(.72,.95,e)),a);}`
}), P = new THREE.Points(g, m), w0 = {}; P.frustumCulled = false; P.renderOrder = 6; scene.add(P); let dens = 0;
export const leaves = P;
export function seasonDraw(dt, cam, px) {
  const p = cam.position, up = p.y - Math.max(W.heightAt(p.x, p.z), W.SEA), here = (1 - sstep(25, 60, up)) * (p.y < W.SEA ? 0 : 1) * sstep(400, 480, W.skiR(p.x, p.z)) * (1 - sstep(110, 170, p.y)) * (Math.hypot(p.x - W.LAKE.x, p.z - W.LAKE.z) < 260 ? 0 : 1); dens = damp(dens, clamp(YR.w[2] * .85 + YR.w[0] * .3) * here * (W.heightAt(p.x, p.z) < 3.5 ? .15 : 1), 1.4, dt); P.visible = dens > .02; if (!P.visible) return; windAt(p.x, p.y, p.z, w0); drift.x += w0.x * .55 * dt; drift.z += w0.z * .55 * dt; drift.y -= 1.25 * dt; const u = m.uniforms; u.uC.value.copy(p); u.uT.value = G.t; u.uN.value = dens; u.uS.value = px; u.uF.value = sstep(.3, .7, YR.w[2] / (YR.w[0] + YR.w[2] + .001));
}
