// The six stores around the island: buildings you can walk up to, with what they sell on show outside.
import { THREE, Builder, PAL, matS, sign } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { G, scene, people, spots, teleport, wear } from './play.js';
import { extra } from './sky.js';
import { SP } from './sport.js';
import { ABLE } from './own.js';
import { HP } from './food.js';
const { addBox } = W, { sin, cos, PI } = Math;
export const STORE = {
  wheels: { name: 'Wheel House', what: 'Bikes, boards and skates', col: PAL.teal, bg: '#2a7f86', x: 51.9, z: 56.7, yaw: -PI / 2 }, motor: { name: 'Motor Yard', what: 'Cars, trucks and motorcycles', col: PAL.coral, bg: '#d93a30', x: 196, z: 96, yaw: PI }, alpine: { name: 'Alpine Supply', what: 'Snow gear and climbing', col: PAL.blue, bg: '#1f4fa3', x: -585.5, z: -593.7, yaw: PI },
  marine: { name: 'Harbour Marine', what: 'Boats, diving, fishing and swimming', col: PAL.blue, bg: '#1f4fa3', x: 273, z: 1032.2, yaw: 0 }, hangar: { name: 'Flight Shop', what: 'Planes, gliders, balloons and parachutes', col: PAL.mustard, bg: '#7c4c7d', x: -868, z: 300, yaw: -PI / 2 }, sports: { name: 'Sports Locker', what: 'Everything for the sports park', col: PAL.red, bg: '#d93a30', x: -190, z: -58, yaw: PI }
};
for (const id in STORE) STORE[id].items = Object.keys(ABLE).filter(k => ABLE[k][2] === id);
const shell = c => { // front faces +z, 9 wide and 6 deep
  const b = new Builder(); b.box(PAL.cream, 0, 2.1, -.6, 9, 4.2, 5.6).box(c, 0, 4.35, -.6, 9.4, .35, 6).box(c, 0, .25, -.6, 9.1, .5, 5.7).box(PAL.white, 0, 1.75, 2.22, 8.2, 2.6, .08).box(PAL.glass, -2.55, 1.8, 2.27, 2.7, 2.2, .08).box(PAL.glass, 2.55, 1.8, 2.27, 2.7, 2.2, .08).box(PAL.dark, 0, 1.45, 2.28, 1.5, 2.5, .08).box(PAL.glass, 0, 1.75, 2.33, 1.1, 1.6, .05).box(PAL.mustard, .52, 1.3, 2.37, .07, .3, .06);
  for (let i = 0; i < 12; i++) b.box(i % 2 ? PAL.cream : c, -4.18 + i * .76, 3.42, 2.85, .76, .07, 1.5, .34, 0, 0); for (const x of [-4.4, 4.4]) b.box(c, x, 2.1, 2.2, .24, 4.2, .24); return b.box(PAL.steel, 2.6, 4.85, -1.6, 1.3, .7, 1.1).box(PAL.stone ?? 0xb9b1c2, 0, .06, 3.9, 9, .12, 3.4);
};
const plinth = (b, x, z, r = 1) => b.cyl(PAL.white, x, .2, z, r, .3, 0, 0, 0, 18).cyl(PAL.mustard, x, .36, z, r * .94, .04, 0, 0, 0, 18);
const SHOW = {
  wheels(b, m) { plinth(b, -3, 4.1); plinth(b, 3, 4.1, .8); const k = MD.makeBike().g; k.position.set(-3, .38, 4.1); k.rotation.y = 1.1; const s = MD.makeSkate(); s.position.set(3, .5, 4.1); s.rotation.set(0, 1.9, -.5); s.visible = true; m.add(k, s); },
  motor(b, m) { plinth(b, -3.4, 4.7, .1); const c = MD.makeCar(PAL.red).g; c.position.set(-6.8, 0, 1.2); c.rotation.y = .5; const k = MD.makeMoto(PAL.mustard).g; k.position.set(3.4, .38, 4.3); k.rotation.y = -.9; plinth(b, 3.4, 4.3, 1.1); m.add(c, k); },
  alpine(b) { for (let i = 0; i < 5; i++) { const x = -3.9 + i * .42, c = [PAL.red, PAL.teal, PAL.mustard, PAL.plum, PAL.blue][i]; b.box(c, x, 1.05, 3.6, .13, 1.9, .03, -.12, 0, 0).box(c, x, 2.02, 3.46, .13, .18, .03, -.7, 0, 0); } b.rod(PAL.wood, -4.2, .8, 3.7, -1.9, .8, 3.7, .04).rod(PAL.wood, -4.2, 0, 3.7, -4.2, .85, 3.7, .04).rod(PAL.wood, -1.9, 0, 3.7, -1.9, .85, 3.7, .04); b.box(PAL.teal, 3, .95, 3.7, .32, 1.6, .05, -.15, 0, 0).box(PAL.wood, 3.7, .3, 4, .5, .08, 1.3).box(PAL.red, 3.52, .16, 4, .05, .12, 1.4).box(PAL.red, 3.88, .16, 4, .05, .12, 1.4); },
  marine(b) { b.rod(PAL.steel, -3, .3, 4, -3, 2.3, 4, .09).rod(PAL.steel, -3.5, 1.95, 4, -2.5, 1.95, 4, .07).ball(PAL.steel, -3, 2.45, 4, .17).rod(PAL.steel, -3, .3, 4, -3.75, .85, 4, .09).rod(PAL.steel, -3, .3, 4, -2.25, .85, 4, .09); for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283; b.ball(i % 3 ? PAL.white : PAL.red, 3 + cos(a) * .55, 1.15 + sin(a) * .55, 3.5, .17); } b.rod(PAL.wood, 3, 0, 3.5, 3, .5, 3.5, .06); },
  hangar(b) { plinth(b, -3.1, 4, .7); b.rod(PAL.steel, -3.1, .35, 4, -3.1, 2, 4, .07); for (const a of [.4, 2.49, 4.59]) b.box(PAL.red, -3.1 + cos(a) * .62, 2 + sin(a) * .62, 4.06, 1.2, .2, .05, 0, 0, a); b.ball(PAL.mustard, -3.1, 2, 4.1, .17); b.rod(PAL.white, 3.4, 0, 4, 3.4, 3.1, 4, .05).cone(PAL.coral, 3.95, 3, 4, .24, 1.1, 8, 0, 0, -PI / 2); },
  sports(b) { plinth(b, -3, 4, .8); b.ball(PAL.white, -3, 1, 4, .62, .62, .62, 2); for (const [a, e] of [[0, 0], [1.3, .2], [2.6, -.2], [3.9, .3], [5.2, -.1], [.6, .9], [3.2, -.9]]) b.ball(PAL.ink, -3 + sin(a) * cos(e) * .5, 1 + sin(e) * .5, 4 + cos(a) * cos(e) * .5, .17); plinth(b, 3, 4, .8); b.ball(0xe07a35, 3, .95, 4, .56, .56, .56, 2).box(PAL.ink, 3, .95, 4, 1.13, .035, 1.13, 0, .4, 0); }
};
const put = (o, x, z) => { const c = cos(o.yaw), s = sin(o.yaw); return [o.x + x * c + z * s, o.z - x * s + z * c]; };
for (const id in STORE) {
  const o = STORE[id]; o.id = id; o.y = W.groundAt(o.x, o.z); const b = shell(o.col), m = o.m = new THREE.Group(); SHOW[id](b, m); const body = b.mesh(matS), sg = sign(o.name.toUpperCase(), 5.6, 1.05, o.bg); body.castShadow = body.receiveShadow = true; sg.position.set(0, 4.95, 2.5); m.add(body, sg); m.position.set(o.x, o.y, o.z); m.rotation.y = o.yaw; scene.add(m);
  const turn = Math.abs(sin(o.yaw)) > .5, [X, Z] = put(o, 0, -.6); addBox(X, Z, turn ? 2.85 : 4.6, turn ? 4.6 : 2.85, o.y - 1, o.y + 4.5); if (id === 'motor') { const [cx, cz] = put(o, -6.8, 1.2); addBox(cx, cz, 1.4, 1.9, o.y - 1, o.y + 1.3); }
  const [mx, mz] = put(o, 1.5, 3.2); o.man = { st: -1, x: mx, z: mz, y: o.y + .1, yaw: o.yaw, show: 1 }; people.push(o.man); [o.fx, o.fz] = put(o, 0, 5.2); spots.push({ x: put(o, 0, 3.7)[0], z: put(o, 0, 3.7)[1], y: o.y, r: 3, label: o.name, on: () => !G.testing && !SP.on && !HP.out, go: () => G.onStore?.(id) });
}
export const goStore = id => { const o = STORE[id]; if (G.mode === 'roll') wear(null); teleport(...put(o, 0, 4.4), o.yaw + PI, o.y); };
extra.push((dt, eye) => { for (const id in STORE) { const o = STORE[id]; o.m.visible = Math.hypot(o.x - eye.x, o.z - eye.z) < 420; } });
