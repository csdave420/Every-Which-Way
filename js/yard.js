// The Yard: a big skate park north of town, with quarter pipes, a spine, a funbox, stairs, ledges, rails, a gap and walls to ride.
import { THREE, Builder, PAL, matS, sign } from './core.js';
import * as W from './world.js';
import { scene, people } from './play.js';
import { extra } from './sky.js';
const { YARD: Y, addBox, ramp, rails, rail3 } = W, { PI } = Math, B = new Builder(), y0 = Y.y, at = (u, v) => [Y.x + u, Y.z + v];
const R = (u, v, yaw, len, wid, h, pow, col) => { const [x, z] = at(u, v); ramp(B, x, z, yaw, len, wid, h, pow, col, y0); };
const box = (c, u, v, w, h, d, lift = 0) => { const [x, z] = at(u, v); B.box(c, x, y0 + lift + h / 2, z, w, h, d); addBox(x, z, w / 2, d / 2, y0 - 1, y0 + lift + h); };
const edge = (u0, v0, u1, v1, h) => { const [a, b] = at(u0, v0), [c, d] = at(u1, v1); rails.push([a, y0 + h, b, c, y0 + h, d]); B.rod(PAL.steel, a, y0 + h - .03, b, c, y0 + h - .03, d, .05); }, bar = (u0, v0, h0, u1, v1, h1) => { const [a, b] = at(u0, v0), [c, d] = at(u1, v1); rail3(B, a, y0 + h0, b, c, y0 + h1, d); };
// the slab, with paint on it
B.box(0xd9c6b6, Y.x, y0 - .07, Y.z, 110, .2, 72); for (const [u, v, w, d, c, a] of [[-14, 15, 19, 5, 0xe8a49a, 0], [20, 17, 19, 5, 0x9fd0cc, 0], [4, 0, 15, 22, 0xe6cf94, 0], [-27, -8.1, 20, 15, 0xc4b2cf, 0], [38, 4, 4, 26, 0xe8a49a, 0], [-6, 22, 20, 3.4, 0x9fd0cc, 0]]) { const [x, z] = at(u, v); B.box(c, x, y0 - .055, z, w, .2, d, 0, a, 0); }
// round the outside: quarter pipes on every side, with ways in at the corners
R(0, -31.5, PI, 8, 62, 3.5, 2, PAL.teal); R(0, 31.5, 0, 8, 62, 3.5, 2, PAL.teal); R(-50, 0, -PI / 2, 8, 36, 3.1, 2, PAL.coral); R(50, 0, PI / 2, 8, 36, 3.1, 2, PAL.coral);
for (const s of [-1, 1]) { { const [x, z] = at(0, s * 36.9); B.box(PAL.pale, x, y0 + 1.73, z, 62, 3.46, 2.8); addBox(x, z + s * .4, 31, 1, y0 - 1, y0 + 3.46); } { const [x, z] = at(s * 55.4, 0); B.box(PAL.pale, x, y0 + 1.53, z, 2.8, 3.06, 36); addBox(x + s * .4, z, 1, 18, y0 - 1, y0 + 3.06); } } // the decks stand a little back from the lip, so you never clip them on the way up
// the spine: two quarters back to back
R(-27, -10.6, 0, 5, 16, 2.4, 1.9, PAL.mustard); R(-27, -5.6, PI, 5, 16, 2.4, 1.9, PAL.mustard);
// the funbox, with a ledge down each side and a rail over the top
R(4, -6.8, 0, 5.4, 9, 1.35, 1, PAL.plum); box(PAL.plum, 4, 0, 9, 1.35, 8.2); R(4, 6.8, PI, 5.4, 9, 1.35, 1, PAL.plum); edge(-.4, -4, -.4, 4, 1.4); edge(8.4, -4, 8.4, 4, 1.4); bar(4, -3.6, 1.95, 4, 3.6, 1.95);
// ten stairs, two hubbas and a handrail
R(19, -15, PI / 2, 9, 11, 2.1, 1, PAL.pale); box(PAL.pale, 27, -15, 7, 2.1, 11); for (let i = 0; i < 6; i++) box(i % 2 ? PAL.cream : PAL.pale, 30.8 + i * .62, -15, .62, 2.1 - (i + 1) * .35 + .02, 11); bar(29.6, -15, 2.75, 36.4, -15, .75); for (const s of [-1, 1]) { const [x, z] = at(32.6, -15 + s * 4.6); B.mgeo(new Builder().prism(PAL.steel, [[-2.6, 0], [2.6, 0], [2.6, .75], [-2.6, 2.75]], .7).build(), PAL.steel, new THREE.Matrix4().makeRotationY(-PI / 2).setPosition(x, y0, z)); const [a, b] = at(29.9, -15 + s * 4.6), [c, d] = at(35.3, -15 + s * 4.6); rails.push([a, y0 + 2.62, b, c, y0 + .78, d]); }
// low ledges, flat bars and a long kinked rail
box(PAL.cream, -14, 15, 15, .55, 1.3); edge(-21.4, 14.4, -6.6, 14.4, .58); edge(-21.4, 15.6, -6.6, 15.6, .58); box(PAL.cream, 20, 17, 15, .75, 1.3); edge(12.6, 16.4, 27.4, 16.4, .78); edge(12.6, 17.6, 27.4, 17.6, .78);
bar(-40, 10, .5, -30, 16, .5); bar(-14, 22, .55, 2, 22, .55); bar(38, 14, 1.1, 38, 4, .55); bar(38, 4, .55, 38, -6, .55);
// the delivery gap: kicker, van, landing
R(-20, -23.4, PI / 2, 4.4, 5, 1.7, 1.25, PAL.coral); R(-6.4, -23.4, -PI / 2, 5.4, 5, 1.5, 1, PAL.coral); { const [x, z] = at(-14.2, -23.4); B.box(PAL.blue, x, y0 + 1, z, 2.1, 1.5, 4).box(PAL.glass, x, y0 + 1.35, z + 1.65, 1.8, .6, .75).box(PAL.white, x, y0 + .95, z - .4, 2.14, .3, 2.6); for (const s of [-1, 1]) for (const e of [-1.25, 1.25]) B.cyl(PAL.ink, x + s * .95, y0 + .34, z + e, .34, .22, 0, 0, PI / 2, 12); addBox(x, z, 1.05, 2, y0 - 1, y0 + 1.75); }
// walls to ride, painted
box(PAL.pale, 18, 4, .6, 4.6, 10); box(PAL.pale, -38, -20, 12, 4.4, .6);
const art = (t, u, v, yaw, w, h, bg, lift) => { const s = sign(t, w, h, bg), [x, z] = at(u, v); s.position.set(x, y0 + lift, z); s.rotation.y = yaw; scene.add(s); return s; }, signs = [art('THE YARD', 18.32, 4, PI / 2, 8, 2.4, '#7c4c7d', 2.6), art('THE YARD', 17.68, 4, -PI / 2, 8, 2.4, '#2a7f86', 2.6), art('SEND IT', -38, -19.68, 0, 9, 2.3, '#f2745a', 2.4), art('THE YARD', -46.94, 26.94, PI * .75, 6, 1.6, '#1f4fa3', 4), art('THE YARD', -47.06, 27.06, -PI * .25, 6, 1.6, '#1f4fa3', 4)];
{ const [x, z] = at(-47, 27); for (const s of [-1, 1]) B.rod(PAL.dark, x + s * 2, y0, z + s * 2, x + s * 2, y0 + 4.6, z + s * 2, .09); }
const mesh = B.mesh(matS); mesh.castShadow = mesh.receiveShadow = true; scene.add(mesh); for (const [u, v, yaw] of [[-44, 24, 2.2], [-46, 22, 1.2], [44, -25, -1]]) { const [x, z] = at(u, v); people.push({ st: -1, x, z, y: y0, yaw, show: 1 }); }
extra.push((dt, eye) => { mesh.visible = Math.hypot(eye.x - Y.x, eye.z - Y.z) < 620; for (const s of signs) s.visible = mesh.visible; });
export const spot = (u, v, h = 0) => { const [x, z] = at(u, v); return [x, y0 + h, z]; };
