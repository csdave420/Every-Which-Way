// Everything that moves: the rider, skates, bike, car, truck, motorcycle, train, plane, glider, balloon, parachute.
// All models face +z with the ground at y = 0.
import { THREE, Builder, PAL, mat, matDS, lerp, damp } from './core.js';
const clamp01 = v => v < 0 ? 0 : v > 1 ? 1 : v;
const grp = (...c) => { const g = new THREE.Group(); c.forEach(o => g.add(o)); return g; };
const at = (o, x, y, z) => { o.position.set(x, y, z); return o; };
const wheelGeo = (r, w, hub = PAL.steel) => new Builder().cyl(PAL.ink, 0, 0, 0, r, w, 0, 0, Math.PI / 2, 14).cyl(hub, 0, 0, 0, r * .58, w * 1.06, 0, 0, Math.PI / 2, 8).box(PAL.white, 0, 0, r * .3, w * 1.1, r * .16, r * .5).build();
const M = g => { const m = new THREE.Mesh(g, mat); m.castShadow = true; m.receiveShadow = true; return m; };

/* ---------- rider ---------- */
export function makeFigure({ top = PAL.coral, legs = 0x35507e, hair = 0x4a2c2a, skin = PAL.skin } = {}) {
  const f = { g: new THREE.Group() }, J = (p, x, y, z, b) => { const j = new THREE.Group(); j.position.set(x, y, z); if (b) j.add(b.mesh()); p.add(j); return j; };
  f.hip = J(f.g, 0, .92, 0);
  f.body = J(f.hip, 0, 0, 0, new Builder().box(legs, 0, .03, 0, .36, .2, .24).box(top, 0, .33, 0, .42, .46, .26).box(PAL.white, 0, .33, .135, .2, .14, .01));
  f.pack = new Builder().box(PAL.mustard, 0, .36, -.21, .34, .42, .18).box(PAL.dark, 0, .36, -.31, .2, .2, .03).mesh(); f.body.add(f.pack); f.belly = new Builder().ball(top, 0, .22, .03, .225, .2, .19, 3).mesh(); f.chest = new Builder().box(top, 0, .46, 0, .46, .2, .28).mesh(); f.belly.visible = f.chest.visible = false; f.body.add(f.belly, f.chest);
  f.head = J(f.body, 0, .62, 0, new Builder().cyl(skin, 0, 0, 0, .07, .12).ball(skin, 0, .17, 0, .155, .175, .16, 2).ball(hair, 0, .21, -.03, .17, .16, .165, 2).box(PAL.ink, -.055, .17, .145, .025, .045, .02).box(PAL.ink, .055, .17, .145, .025, .045, .02));
  f.helmet = new Builder().ball(PAL.mustard, 0, .23, -.01, .205, .17, .215, 2).box(PAL.mustard, 0, .22, .16, .26, .03, .14).box(PAL.white, 0, .36, -.01, .06, .06, .3).mesh(); f.head.add(f.helmet);
  f.arm = [1, -1].map(s => { const a = J(f.body, .26 * s, .5, 0, new Builder().cyl(top, 0, -.13, 0, .065, .28, 0, 0, 0, 8)); a.e = J(a, 0, -.27, 0, new Builder().cyl(skin, 0, -.11, 0, .05, .24, 0, 0, 0, 8).ball(skin, 0, -.25, 0, .065)); return a; });
  f.leg = [1, -1].map(s => {
    const l = J(f.hip, .1 * s, -.02, 0, new Builder().cyl(legs, 0, -.2, 0, .085, .44, 0, 0, 0, 8)); l.k = J(l, 0, -.42, 0, new Builder().cyl(legs, 0, -.18, 0, .07, .4, 0, 0, 0, 8));
    l.f = J(l.k, 0, -.42, 0, new Builder().box(PAL.white, 0, -.01, .05, .13, .11, .28).box(PAL.red, 0, -.055, .05, .135, .03, .285)); l.gear = {};
    const add = (k, b) => { const m = b.mesh(); m.visible = false; l.f.add(m); l.gear[k] = m; };
    const quad = new Builder().box(PAL.coral, 0, 0, .04, .15, .16, .3).box(PAL.dark, 0, -.09, .05, .1, .03, .3); for (const x of [-.06, .06]) for (const z of [-.05, .15]) quad.cyl(PAL.mustard, x, -.13, z, .045, .05, 0, 0, Math.PI / 2, 8); quad.cyl(PAL.red, 0, -.1, .22, .03, .05); add('quad', quad);
    const inl = new Builder().box(PAL.teal, 0, .02, .02, .15, .22, .28).box(PAL.white, 0, -.09, .05, .04, .06, .34); for (let i = 0; i < 4; i++) inl.cyl(PAL.ink, 0, -.13, -.08 + i * .088, .042, .035, 0, 0, Math.PI / 2, 10); add('inline', inl);
    const boot = c => new Builder().box(c, 0, .03, .03, .15, .24, .29).box(PAL.white, 0, .02, .17, .1, .05, .03);
    add('ski', boot(PAL.plum).box(PAL.red, 0, -.1, .12, .1, .03, 1.62).box(PAL.cream, 0, -.083, .12, .05, .012, 1.4).box(PAL.red, 0, -.055, 1.01, .1, .025, .24, -.42, 0, 0)); add('board', boot(PAL.dark)); add('sled', boot(PAL.dark));
    add('ice', new Builder().box(PAL.white, 0, .03, .02, .15, .24, .28).box(PAL.blue, 0, -.03, .02, .155, .04, .285).box(PAL.steel, 0, -.12, .05, .018, .09, .36)); return l;
  });
  f.poles = f.arm.map(a => { const m = new Builder().rod(PAL.dark, 0, -.25, .03, 0, .4, -.96, .014).cyl(PAL.mustard, 0, .34, -.87, .06, .02, -1, 0, 0).mesh(); m.visible = false; a.e.add(m); return m; });
  f.t = 0; f.p = {}; f.kind = '';
  const set = (o, x = 0, y = 0, z = 0, k = 14, dt = .016) => { o.rotation.x = damp(o.rotation.x, x, k, dt); o.rotation.y = damp(o.rotation.y, y, k, dt); o.rotation.z = damp(o.rotation.z, z, k, dt); };
  f.gear = k => { f.leg.forEach(l => { for (const n in l.gear) l.gear[n].visible = n === k; }); f.poles.forEach(p => { p.visible = k === 'ski'; }); f.g.rotation.y = 0; f.lift = { quad: .1, inline: .1, ice: .1, skate: .14, board: .075, ski: .045 }[k] ?? 0; };
  // pose name, how fast the cycle runs, and small extras; joints ease toward each pose
  f.pose = (name, dt, o = {}) => {
    f.t += dt * (o.rate ?? 1); const s = Math.sin(f.t), c = Math.cos(f.t), A = f.arm, L = f.leg, k = o.k ?? 14; let y = .92, bz = 0, by = 0, k2 = 8;
    const arm = (i, x, z, e) => { set(A[i], x, 0, z, k, dt); set(A[i].e, e, 0, 0, k, dt); }, leg = (i, x, z, kn, ft = 0, ry = 0) => { set(L[i], x, ry, z, k, dt); set(L[i].k, kn, 0, 0, k, dt); set(L[i].f, ft, 0, 0, k, dt); };
    let bx = 0, hx = 0, hy = 0, gx = 0;
    if (name === 'walk') { const a = o.amp ?? 0; leg(0, -s * a, 0, Math.max(0, c) * a * 1.3); leg(1, s * a, 0, Math.max(0, -c) * a * 1.3); arm(0, s * a * .9, .08, -.2 - a * .7); arm(1, -s * a * .9, -.08, -.2 - a * .7); y -= Math.abs(s) * a * .05; bx = a * .14; }
    else if (name === 'jump') { leg(0, -.7, .05, 1.1); leg(1, -.2, -.05, .7); arm(0, -.6, .9, -.4); arm(1, -.6, -.9, -.4); bx = .1; }
    else if (name === 'skate') { const a = o.amp ?? 0, st = o.stop ? 1 : 0; leg(0, -.35 - Math.max(0, s) * -.3 * a, Math.max(0, s) * .55 * a + st * .12, .6, -.25); leg(1, -.35 - Math.max(0, -s) * -.3 * a, -Math.max(0, -s) * .55 * a - st * .12, .6, -.25); arm(0, -.2 + s * a, .35, -.6); arm(1, -.2 - s * a, -.35, -.6); y = .85; bx = .3 + .15 * a; hx = -.25; }
    else if (name === 'tilt') { const d = o.dir; leg(0, -.3 - d * .1, .1, .45, d * .45); leg(1, -.3 - d * .1, -.1, .45, d * .45); arm(0, -.3, 1.25 + (o.wob ?? 0), -.2); arm(1, -.3, -1.25 + (o.wob ?? 0), -.2); y = .87; bx = .2 + d * .12; }
    else if (name === 'bike') { const p = f.t; for (const i of [0, 1]) { const q = p + i * Math.PI, fy = Math.sin(q) * .17, fz = Math.cos(q) * .17; leg(i, -1.0 - fy * 2 - fz * .8, .0, 1.25 + fy * 2.6, -.2); } arm(0, -1.25, .06, -.25); arm(1, -1.25, -.06, -.25); y = .98; bz = -.22; bx = .5; hx = -.35; if (o.stand) { y += .14 * o.stand; bz += .1 * o.stand; } }
    else if (name === 'moto') { leg(0, -1.25, .28, 1.35, 0); leg(1, -1.25, -.28, 1.35, 0); arm(0, -1.15, .2, -.35); arm(1, -1.15, -.2, -.35); y = .86; bz = -.18; bx = .4 + (o.tuck ?? 0); hx = -.3; }
    else if (name === 'sit') { leg(0, -1.5, .1, 1.4); leg(1, -1.5, -.1, 1.4); arm(0, -1.1, 0, -.4); arm(1, -1.1, 0, -.4); y = .5; }
    else if (name === 'fall') { gx = Math.PI / 2 - .15; leg(0, .25 + s * .06, .35, .7); leg(1, .25 - s * .06, -.35, .7); arm(0, -.3, 1.75 + s * .06, -.8); arm(1, -.3, -1.75 + s * .06, -.8); hx = -.7; }
    else if (name === 'prone') { gx = Math.PI / 2 - .12; leg(0, .06 + s * .02, .05, .12, .9); leg(1, .06 - s * .02, -.05, .12, .9); arm(0, -.95, .18, -.75); arm(1, -.95, -.18, -.75); hx = -.75; }
    else if (name === 'chute') { const u = o.flare ? -1.3 : -2.75; leg(0, -.25 + s * .07, .06, .35); leg(1, -.25 - s * .07, -.06, .35); arm(0, u - (o.x > 0 ? 0 : (o.x ?? 0) * -.7), .22, -.35); arm(1, u + (o.x > 0 ? o.x * .7 : 0), -.22, -.35); }
    else if (name === 'climb') { const a = o.amp ?? 0; arm(0, -2.75 + s * .45 * a, .22, -.35 + s * .5 * a); arm(1, -2.75 - s * .45 * a, -.22, -.35 - s * .5 * a); leg(0, -.95 - s * .5 * a, .3, 1.35 + s * .45 * a, .3); leg(1, -.95 + s * .5 * a, -.3, 1.35 - s * .45 * a, .3); y = .86; bx = .06; hx = -.45; bz = -.06; }
    else if (name === 'stand') { // sideways on a board: left foot leads, head turned the way you're going
      const c = o.crouch ?? 0, w = o.wob ?? 0, p = o.push ?? 0, sw = o.ph === undefined ? s : Math.sin(o.ph); leg(0, lerp(-.5, -.95, c), .34, lerp(.8, 1.62, c), lerp(-.3, -.67, c)); leg(1, lerp(-.5, -.95, c) + p * sw * .75, -.34 * (1 - p * .5), lerp(.8, 1.62, c) - p * .35, lerp(-.3, -.67, c)); y = lerp(.8, .62, c) - p * .03; bx = lerp(.2, .55, c); hx = -bx * .4; hy = 1.05;
      if (o.grab) { const g = o.grab; arm(g.hand, g.x, g.z, g.e ?? -.1); arm(1 - g.hand, -.3, g.hand ? 1.7 : -1.7, -.3); bx = .85; y -= .04; } else { arm(0, -.25, 1.05 + w, -.35); arm(1, -.25, -1.05 + w, -.35); }
    }
    else if (name === 'ski') {
      const u = o.tuck ?? 0, p = o.stop ?? 0, l = o.steer ?? 0, r = o.push ?? 0; for (const i of [0, 1]) { const q = i ? -1 : 1, b = clamp01(-l * q) * .3; leg(i, lerp(-.55, -1.1, u) - b * .6, q * (.06 + p * .2), lerp(1, 1.75, u) + b * 1.2, lerp(-.45, -.65, u) - b * .6, -q * p * .24); }
      const d = r * s * .55; arm(0, lerp(-.75, -1.3, u) + d, .3 - u * .2, lerp(-.75, -.85, u)); arm(1, lerp(-.75, -1.3, u) + d, -.3 + u * .2, lerp(-.75, -.85, u)); if (o.grab) { const g = o.grab; arm(g.hand, g.x, g.z, g.e ?? -.1); arm(1 - g.hand, -.4, g.hand ? 1.5 : -1.5, -.3); for (const i of [0, 1]) leg(i, -1.15, (i ? -1 : 1) * .08, 1.9, -.7, (i ? -1 : 1) * (g.cross ?? 0)); }
      y = lerp(.845, .635, u) - p * .03; bx = lerp(.45, 1.05, u) + r * .1; hx = -bx * .75; bz = lerp(-.05, -.16, u);
    }
    else if (name === 'sled') { leg(0, -1.42, .16, .28, .1); leg(1, -1.42, -.16, .28, .1); arm(0, -.95, .16, -.2); arm(1, -.95, -.16, -.2); y = .36; bz = -.28; bx = -.12 + (o.lean ?? 0); hx = .05; }
    else if (name === 'belly') { gx = Math.PI / 2; leg(0, .04, .07, .1, .8); leg(1, .04, -.07, .1, .8); arm(0, -2.5, .1, -.3); arm(1, -2.5, -.1, -.3); y = -.12; bz = -.36; hx = -.75; k2 = 9; }
    else if (name === 'nohand') { leg(0, -.95, .06, 1.35, -.3); leg(1, -.95, -.06, 1.35, -.3); arm(0, -.4, 2.1, -.1); arm(1, -.4, -2.1, -.1); y = 1.04; bz = -.2; bx = .05; hx = -.1; }
    else if (name === 'superman') { leg(0, .95, .1, .1, .7); leg(1, .95, -.1, .1, .7); arm(0, -1.9, .1, -.1); arm(1, -1.9, -.1, -.1); y = 1.3; bz = -.45; bx = .85; hx = -.7; }
    else if (name === 'nofoot') { leg(0, -.35, 1.15, .15); leg(1, -.35, -1.15, .15); arm(0, -1.1, .1, -.25); arm(1, -1.1, -.1, -.25); y = 1.1; bz = -.24; bx = .4; hx = -.3; }
    else if (name === 'swim') { // o.st: which stroke; o.ph: where in the stroke
      const p = o.ph, sp = Math.sin(p), cp = Math.cos(p), spin = (i, a, z, e) => { const t = Math.atan2(Math.sin(a), Math.cos(a)), r = A[i].rotation; r.x += Math.atan2(Math.sin(t - r.x), Math.cos(t - r.x)) * Math.min(1, dt * 18); r.z = damp(r.z, z, k, dt); set(A[i].e, e, 0, 0, k, dt); }, kick = (n, a) => { const q = Math.sin(p * n); leg(0, .05 + q * a, .04, .12 + Math.max(0, -q) * a * 1.4, .9); leg(1, .05 - q * a, -.04, .12 + Math.max(0, q) * a * 1.4, .9); };
      if (o.st === 'crawl') { gx = 1.5; spin(0, p, .12, -.15 - .9 * Math.max(0, Math.sin(p))); spin(1, p + Math.PI, -.12, -.15 - .9 * Math.max(0, -Math.sin(p))); kick(3, .26); o.twist = sp * .42; hx = -.25; hy = .75 * Math.max(0, sp); }
      else if (o.st === 'fly') { gx = 1.48 + sp * .14; const e = -.1 - .3 * Math.max(0, sp), z = .25 + .5 * Math.max(0, sp); spin(0, p, z, e); spin(1, p, -z, e); const q = Math.sin(p * 2); leg(0, .05 + q * .3, .03, .15 + Math.max(0, -q) * .5, .9); leg(1, .05 + q * .3, -.03, .15 + Math.max(0, -q) * .5, .9); hx = -.2 - .5 * Math.max(0, sp); bx = sp * .12; }
      else if (o.st === 'breast' || o.st === 'glide') { gx = 1.46; const u = (p / 6.283) % 1, w = u < .4 ? Math.sin(u / .4 * Math.PI) : 0, f = u > .3 && u < .75 ? Math.sin((u - .3) / .45 * Math.PI) : 0; arm(0, -3 + w * 1.25, .06 + w * .95, -.08 - f * 1.1); arm(1, -3 + w * 1.25, -.06 - w * .95, -.08 - f * 1.1); leg(0, .04 - f * .75, .05 + f * .6, .08 + f * 1.55, .7 - f * .6); leg(1, .04 - f * .75, -.05 - f * .6, .08 + f * 1.55, .7 - f * .6); hx = o.st === 'glide' ? -.35 : -.45 - w * .35; }
      else if (o.st === 'dog') { gx = 1.12; arm(0, -2.05 + sp * .55, .12, -.75 + cp * .4); arm(1, -2.05 - sp * .55, -.12, -.75 - cp * .4); kick(1.3, .42); hx = -.95; }
      else if (o.st === 'back') { gx = -1.44; arm(0, -.35 + sp * .1, 1.15, -.15); arm(1, -.35 + sp * .1, -1.15, -.15); leg(0, -.08 + sp * .07, .12, .12, .5); leg(1, -.08 - sp * .07, -.12, .12, .5); hx = .2; }
      else { gx = .12; arm(0, -.75, .75 + sp * .4, -.5); arm(1, -.75, -.75 - sp * .4, -.5); leg(0, -.55 + sp * .3, .22, .85 - cp * .35); leg(1, -.55 - sp * .3, -.22, .85 + cp * .35); hx = -.12; }
      k2 = 5; }
    else if (name === 'golf') { const a = o.s ?? 0, q = Math.abs(a); leg(0, -.2, .17, .32, -.12); leg(1, -.2, -.17, .32, -.12); arm(0, lerp(-.56, -1.95, q), -.3 + a * .25, lerp(-.05, a < 0 ? -.1 : -.7, q)); arm(1, lerp(-.56, -1.95, q), .3 + a * .25, lerp(-.05, a < 0 ? -.7 : -.1, q)); o.twist = a * 1.25; y = .885; bx = o.putt ? .5 : .4 - q * .15; hx = .1; hy = -a * (a > 0 ? .1 : 1); }
    else if (name === 'tumble') { leg(0, -1.4, .2, 1.8); leg(1, -1.2, -.2, 1.7); arm(0, -1.2, .6, -1); arm(1, -1.2, -.6, -1); bx = .5; hx = .3; y = .6; }
    f.hip.position.y = damp(f.hip.position.y, y + (f.lift ?? 0), k, dt); f.hip.position.z = damp(f.hip.position.z, bz, k, dt); set(f.body, bx, o.twist ?? 0, 0, k, dt); set(f.head, hx, hy, 0, k, dt); f.g.rotation.x = damp(f.g.rotation.x, gx, k2, dt);
  };
  f.raw = j => { // joint numbers from sport.js, already smoothed
    const A = f.arm, L = f.leg; f.g.rotation.set(j[6], 0, j[7]); f.g.position.set(0, 0, 0); f.hip.position.set(0, j[0], j[1]); f.body.rotation.set(j[2], j[3], 0); f.head.rotation.set(j[4], j[5], 0); for (const i of [0, 1]) { const q = 8 + i * 3, l = 14 + i * 4; A[i].rotation.set(j[q], 0, j[q + 1]); A[i].e.rotation.set(j[q + 2], 0, 0); L[i].rotation.set(j[l], 0, j[l + 1]); L[i].k.rotation.set(j[l + 2], 0, 0); L[i].f.rotation.set(j[l + 3], 0, 0); }
  };
  f.gear(''); return f;
}

/* ---------- bicycle ---------- */
export function makeBike() {
  const rim = c => { const b = new Builder().geo(new THREE.TorusGeometry(.33, .028, 6, 20).rotateY(Math.PI / 2), PAL.ink).cyl(PAL.steel, 0, 0, 0, .04, .1, 0, 0, Math.PI / 2, 8); for (let i = 0; i < 4; i++) { const a = i * Math.PI / 4; b.rod(c, 0, Math.sin(a) * .32, Math.cos(a) * .32, 0, -Math.sin(a) * .32, -Math.cos(a) * .32, .006, 4); } return b.mesh(); };
  const c = PAL.teal, B = new Builder().rod(c, 0, .36, -.52, 0, .42, -.02, .02).rod(c, 0, .36, -.52, 0, .82, -.2, .016).rod(c, 0, .42, -.02, 0, .9, -.24, .024).rod(c, 0, .78, -.18, 0, .84, .36, .026).rod(c, 0, .42, -.02, 0, .76, .37, .028).box(PAL.ink, 0, .93, -.26, .15, .06, .28).cyl(PAL.dark, .05, .42, -.02, .1, .02, 0, 0, Math.PI / 2, 12);
  const back = at(rim(PAL.steel), 0, .36, -.52), fork = at(grp(new Builder().rod(PAL.white, .05, -.42, .12, .05, .05, 0, .016).rod(PAL.white, -.05, -.42, .12, -.05, .05, 0, .016).rod(PAL.dark, 0, .02, 0, 0, .22, -.04, .02).rod(PAL.dark, -.28, .24, -.03, .28, .24, -.03, .017).box(PAL.red, .27, .24, -.05, .12, .045, .045).box(PAL.red, -.27, .24, -.05, .12, .045, .045).mesh()), 0, .8, .39);
  const front = at(rim(PAL.steel), 0, -.44, .12); fork.add(front); const g = grp(B.mesh(), back, fork); return { g, wheels: [back, front], fork, r: .36 };
}

/* ---------- BMX, skateboard, snowboard and sled ---------- */
export function makeBMX() {
  const rim = () => { const b = new Builder().geo(new THREE.TorusGeometry(.235, .042, 6, 18).rotateY(Math.PI / 2), PAL.ink).cyl(PAL.steel, 0, 0, 0, .04, .34, 0, 0, Math.PI / 2, 8); for (let i = 0; i < 4; i++) { const a = i * Math.PI / 4; b.rod(PAL.mustard, 0, Math.sin(a) * .22, Math.cos(a) * .22, 0, -Math.sin(a) * .22, -Math.cos(a) * .22, .008, 4); } return b.mesh(); };
  const c = PAL.coral, B = new Builder().rod(c, 0, .28, -.45, 0, .36, -.04, .02).rod(c, 0, .28, -.45, 0, .6, -.2, .017).rod(c, 0, .36, -.04, 0, .64, -.21, .025).rod(c, 0, .6, -.18, 0, .72, .3, .027).rod(c, 0, .36, -.04, 0, .62, .32, .03).box(PAL.ink, 0, .67, -.23, .13, .05, .24).cyl(PAL.steel, .05, .36, -.04, .08, .02, 0, 0, Math.PI / 2, 12);
  const back = at(rim(), 0, .28, -.45), front = at(rim(), 0, -.4, .1), fork = at(grp(new Builder().rod(PAL.white, .06, -.4, .1, .05, .05, 0, .018).rod(PAL.white, -.06, -.4, .1, -.05, .05, 0, .018).rod(PAL.dark, 0, .02, 0, 0, .1, -.03, .022).rod(PAL.dark, 0, .1, -.03, .2, .36, 0, .016).rod(PAL.dark, 0, .1, -.03, -.2, .36, 0, .016).rod(PAL.dark, -.12, .25, -.02, .12, .25, -.02, .013).rod(PAL.dark, -.32, .37, -.04, .32, .37, -.04, .017).box(PAL.mustard, .29, .37, -.05, .12, .05, .05).box(PAL.mustard, -.29, .37, -.05, .12, .05, .05).mesh(), front), 0, .68, .32);
  return { g: grp(B.mesh(), back, fork), wheels: [back, front], fork, r: .28 };
}
export function makeSkate() {
  const b = new Builder().box(PAL.dark, 0, .125, 0, .21, .022, .56).box(PAL.dark, 0, .15, .345, .2, .022, .17, -.32, 0, 0).box(PAL.dark, 0, .15, -.345, .2, .022, .17, .32, 0, 0).box(PAL.coral, 0, .11, 0, .205, .014, .56).box(PAL.coral, 0, .135, .345, .195, .014, .17, -.32, 0, 0).box(PAL.coral, 0, .135, -.345, .195, .014, .17, .32, 0, 0);
  for (const z of [-.2, .2]) { b.box(PAL.steel, 0, .085, z, .14, .04, .05); for (const x of [-.09, .09]) b.cyl(PAL.mustard, x, .045, z, .045, .04, 0, 0, Math.PI / 2, 10); } const m = b.mesh(); m.position.y = -.12; return at(grp(m), 0, .12, 0);
}
export function makeSnowboard() {
  const c = PAL.teal, b = new Builder().box(c, 0, .035, 0, .27, .03, 1.1).cyl(c, 0, .05, .6, .135, .03, -.2, 0, 0, 14).cyl(c, 0, .05, -.6, .135, .03, .2, 0, 0, 14).box(PAL.mustard, 0, .053, 0, .1, .01, 1.05).box(PAL.dark, 0, .06, .28, .24, .04, .13, 0, .3, 0).box(PAL.dark, 0, .06, -.28, .24, .04, .13, 0, -.3, 0); const m = b.mesh(); m.position.y = -.05; return at(grp(m), 0, .05, 0);
}
export function makeSled() {
  const b = new Builder(); for (const x of [-.22, .22]) { b.box(PAL.red, x, .03, -.05, .04, .035, 1.15).rod(PAL.red, x, .03, .52, x, .12, .68, .02).rod(PAL.red, x, .12, .68, x, .26, .66, .02).rod(PAL.red, x, .26, .66, x, .26, .5, .02); for (const z of [-.42, 0, .4]) b.rod(PAL.red, x, .03, z, x, .22, z, .018); }
  for (let i = 0; i < 5; i++) b.box(i % 2 ? 0xc08a55 : PAL.wood, -.2 + i * .1, .24, -.02, .085, .03, 1.15); b.box(PAL.wood, 0, .215, .4, .5, .03, .07).box(PAL.wood, 0, .215, -.42, .5, .03, .07).rod(PAL.cream, -.2, .27, .55, 0, .3, .2, .012).rod(PAL.cream, .2, .27, .55, 0, .3, .2, .012); return grp(b.mesh());
}
export const skierGeo = () => { const b = new Builder(); for (const x of [-.12, .12]) b.box(PAL.ink, x, .02, .1, .1, .04, 1.6).cyl(PAL.dark, x, .38, 0, .08, .72); b.box(0xffffff, 0, .98, .1, .42, .56, .3, .35, 0, 0).ball(PAL.skin, 0, 1.42, .24, .15).ball(PAL.mustard, 0, 1.48, .22, .17, .14, .17).rod(0xffffff, .24, 1.12, .2, .34, .85, .5, .06).rod(0xffffff, -.24, 1.12, .2, -.34, .85, .5, .06).rod(PAL.dark, .34, .9, .5, .42, .15, -.35, .015).rod(PAL.dark, -.34, .9, .5, -.42, .15, -.35, .015); return b.build(); };

/* ---------- road vehicles ---------- */
const CAR = (c) => new Builder().prism(c, [[-2.05, .34], [-2.12, .62], [-2.05, .95], [.95, .98], [1.95, .8], [2.1, .6], [2.05, .34]], 1.78).prism(PAL.dark, [[-1.75, .93], [-1.3, 1.42, .84], [.15, 1.42, .84], [.98, .95]], 1.64).box(c, 0, 1.45, -.57, 1.4, .08, 1.5)
  .box(PAL.line, .62, .72, 2.04, .34, .16, .1).box(PAL.line, -.62, .72, 2.04, .34, .16, .1).box(PAL.red, .65, .78, -2.08, .34, .14, .08).box(PAL.red, -.65, .78, -2.08, .34, .14, .08).box(PAL.steel, 0, .42, 2.08, 1.5, .14, .12).box(PAL.steel, 0, .42, -2.1, 1.5, .14, .12).box(PAL.white, 0, .6, -2.12, .5, .14, .06);
export function makeCar(color = PAL.coral) {
  const g = grp(CAR(color).mesh()), w = wheelGeo(.34, .24), W = [[.78, 1.28], [-.78, 1.28], [.78, -1.3], [-.78, -1.3]].map(([x, z], i) => { const p = at(new THREE.Group(), x, .34, z), m = M(w); p.add(m); p.m = m; p.front = i < 2; g.add(p); return p; });
  return { g, W, r: .34 };
}
export const carGeo = () => { const b = CAR(0xffffff); for (const [x, z] of [[.78, 1.28], [-.78, 1.28], [.78, -1.3], [-.78, -1.3]]) b.cyl(PAL.ink, x, .34, z, .34, .24, 0, 0, Math.PI / 2, 12); return b.build(); };
export function makeTruck() {
  const c = PAL.blue, cab = new Builder().prism(c, [[-.1, .75], [-.1, 3.1], [1.75, 3.1, .94], [2.15, 1.9], [2.2, .55], [.6, .55]], 2.35, 0, 0, .7).prism(PAL.dark, [[1.82, 2.92, .92], [2.2, 1.98, .96], [2.12, 1.95, .96], [1.7, 2.9, .92]], 2.3, 0, 0, .73).box(PAL.dark, 0, .75, -.9, 1.1, .3, 5).box(PAL.steel, 0, .6, 2.92, 2.3, .4, .2).box(PAL.line, .85, .95, 2.93, .4, .22, .08).box(PAL.line, -.85, .95, 2.93, .4, .22, .08).box(PAL.white, 0, 1.4, 2.9, 1.5, .5, .06).box(PAL.dark, 1.19, 2.35, 1.55, .04, .8, .9).box(PAL.dark, -1.19, 2.35, 1.55, .04, .8, .9).cyl(PAL.steel, 1, 2, .35, .1, 3).cyl(PAL.dark, 0, .98, -1.9, .6, .14).box(c, 0, 3.3, 1.2, 1.9, .4, 1);
  const g = grp(cab.mesh()), w = wheelGeo(.5, .34, PAL.white), W = [[1, 2.1], [-1, 2.1], [1, -1.4], [-1, -1.4], [1, -2.5], [-1, -2.5]].map(([x, z], i) => { const p = at(new THREE.Group(), x, .5, z), m = M(w); p.add(m); p.m = m; p.front = i < 2; g.add(p); return p; });
  const t = new Builder().box(PAL.cream, 0, 2.65, -4.4, 2.5, 2.9, 11).box(PAL.coral, 0, 2.3, -4.4, 2.54, .7, 11.02).box(PAL.dark, 0, 1.05, -4.4, 1.2, .3, 10.6).box(PAL.red, .9, 1.35, -9.92, .4, .2, .06).box(PAL.red, -.9, 1.35, -9.92, .4, .2, .06).box(PAL.steel, 0, 2.7, -9.93, .06, 2.6, .06).box(PAL.steel, .7, .55, -1.6, .15, 1, .15).box(PAL.steel, -.7, .55, -1.6, .15, 1, .15);
  const trailer = grp(t.mesh()); trailer.W = [[1, -7.4], [-1, -7.4], [1, -8.6], [-1, -8.6]].map(([x, z]) => { const m = at(M(w), x, .5, z); trailer.add(m); return m; });
  return { g, W, r: .5, trailer };
}
export function makeMoto(color = PAL.mustard) {
  const b = new Builder().prism(color, [[-.35, .72], [-.3, .92, .7], [.15, 1.02, .8], [.45, .9, .7], [.4, .7]], .36).box(PAL.ink, 0, .84, -.5, .28, .1, .6).prism(color, [[-.95, .86], [-.95, .94, .6], [-.6, .9], [-.6, .78]], .24).box(PAL.dark, 0, .52, .02, .34, .36, .5).cyl(PAL.steel, .2, .42, -.4, .055, .85, Math.PI / 2 - .15, 0, 0).rod(PAL.dark, .1, .34, -.7, .1, .5, -.05, .035).rod(PAL.dark, -.1, .34, -.7, -.1, .5, -.05, .035).box(PAL.red, 0, .9, -.97, .16, .07, .04);
  const w = wheelGeo(.33, .15, PAL.steel), back = at(M(w), 0, .33, -.72), fork = at(grp(new Builder().rod(PAL.steel, .1, -.62, .22, .08, .1, -.02, .028).rod(PAL.steel, -.1, -.62, .22, -.08, .1, -.02, .028).rod(PAL.dark, -.36, .16, -.1, .36, .16, -.1, .02).box(PAL.ink, .34, .16, -.12, .14, .05, .05).box(PAL.ink, -.34, .16, -.12, .14, .05, .05).box(color, 0, -.22, .24, .17, .04, .5).cyl(PAL.line, 0, .02, .12, .11, .1, Math.PI / 2, 0, 0).mesh()), 0, .95, .5), front = at(M(w), 0, -.62, .22); fork.add(front);
  return { g: grp(b.mesh(), back, fork), wheels: [back, front], fork, r: .33 };
}

/* ---------- train: four cars, each centred on its own middle ---------- */
export function makeTrain() {
  const bog = (b, z) => { b.box(PAL.dark, 0, .62, z, 1.7, .4, 3); for (const x of [-.74, .74]) for (const d of [-1, 1]) b.cyl(PAL.steel, x, .5, z + d, .42, .16, 0, 0, Math.PI / 2, 12); };
  const loco = () => { const b = new Builder(); b.prism(PAL.coral, [[-8, .9], [-8, 3.7, .92], [-7.6, 4, .84], [4.8, 4, .84], [6.6, 3.2, .8], [7.9, 2, .82], [8.1, 1, .86]], 2.9).box(PAL.cream, 0, 1.65, -.8, 2.95, .55, 14.3).prism(PAL.dark, [[5.05, 3.92, .8], [6.68, 3.2, .77], [6.9, 2.95, .77], [6.6, 2.9, .77], [5, 3.7, .8]], 2.98).box(PAL.line, .85, 1.45, 8, .35, .3, .12).box(PAL.line, -.85, 1.45, 8, .35, .3, .12).box(PAL.steel, 0, .8, 7.8, 2.4, .35, .8).box(PAL.dark, 0, 4.15, -2, 1.5, .4, 5); for (const x of [-1.42, 1.42]) { b.box(PAL.dark, x, 3.05, 4.2, .08, .8, 1.1); for (let i = 0; i < 5; i++) b.box(PAL.plum, x, 2.9, -6 + i * 1.8, .08, .7, 1.1); } bog(b, -5); bog(b, 5); return b.mesh(); };
  const coach = c => { const b = new Builder(); b.prism(PAL.cream, [[-8, .9], [-8, 3.6, .94], [-7.8, 3.95, .84], [7.8, 3.95, .84], [8, 3.6, .94], [8, .9]], 2.9).box(c, 0, 1.35, 0, 2.95, .8, 15.9).box(PAL.dark, 0, 1.8, 0, .9, 2, 16.6); for (const x of [-1.42, 1.42]) { for (let i = 0; i < 6; i++) b.box(PAL.glass, x, 2.7, -5.9 + i * 2.36, .1, .95, 1.6); } const m = grp(b.mesh()); bog(b, 0); const B = new Builder(); bog(B, -5); bog(B, 5); m.add(B.mesh()); m.doors = [-7.1, 7.1].map(z => { const d = new Builder().box(c, 0, 0, 0, .12, 2.1, 1.1).box(PAL.glass, 0, .45, 0, .14, .8, .6).mesh(); d.position.set(-1.45, 2.05, z); d.z0 = z; m.add(d); return d; }); return m; };
  return [loco(), coach(PAL.teal), coach(PAL.coral), coach(PAL.teal)];
}

/* ---------- aircraft ---------- */
export function makePlane(color = PAL.coral) {
  const b = new Builder().loft(PAL.white, [[-4.2, .1, .16, 1.75], [-2.6, .26, .34, 1.62], [-.8, .52, .62, 1.55], [.9, .56, .66, 1.5], [2, .5, .52, 1.42], [2.9, .4, .42, 1.4], [3.15, .16, .16, 1.4]])
    .loft(color, [[2.02, .515, .535, 1.42], [2.9, .415, .435, 1.4], [3.1, .2, .2, 1.4]]).prism(PAL.dark, [[-1, 1.95, .8], [-.7, 2.32, .85], [.75, 2.32, .85], [1.45, 1.85, .8]], 1.02).box(color, 0, 2.4, .2, 10.6, .13, 1.45).box(PAL.white, 4.7, 2.41, .2, 1.3, .15, 1.47).box(PAL.white, -4.7, 2.41, .2, 1.3, .15, 1.47).rod(PAL.steel, .5, 1.25, .3, 2.7, 2.34, .3, .05).rod(PAL.steel, -.5, 1.25, .3, -2.7, 2.34, .3, .05)
    .box(color, 0, 1.85, -3.85, 3.5, .1, .85).prism(color, [[-4.5, 1.7], [-4.5, 3.2], [-3.9, 3.2], [-3, 1.85]], .12).box(color, 0, 1.5, -1.6, .8, .12, 2.6).rod(PAL.steel, .4, 1.1, .1, 1.15, .4, .1, .06).rod(PAL.steel, -.4, 1.1, .1, -1.15, .4, .1, .06).rod(PAL.steel, 0, 1.1, 2.3, 0, .35, 2.4, .06);
  for (const [x, z] of [[1.2, .1], [-1.2, .1], [0, 2.4]]) b.cyl(PAL.ink, x, .3, z, .3, .18, 0, 0, Math.PI / 2, 12);
  const prop = at(new Builder().box(PAL.dark, 0, 0, 0, 2.1, .16, .06).cone(color, 0, 0, .14, .17, .34, 8, Math.PI / 2, 0, 0).mesh(), 0, 1.4, 3.2);
  const disc = at(new THREE.Mesh(new THREE.CircleGeometry(1.05, 24), new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: .28, side: THREE.DoubleSide, depthWrite: false })), 0, 1.4, 3.24);
  return { g: grp(b.mesh(), prop, disc), prop, disc };
}
export function makeGlider(color = PAL.mustard) {
  const b = new Builder().loft(PAL.white, [[-4.4, .07, .09, 1.05], [-2, .15, .18, .95], [-.2, .3, .4, .82], [1.3, .36, .46, .78], [2.4, .27, .34, .7], [3.1, .06, .08, .66]]).prism(PAL.dark, [[.1, 1.1, .7], [.6, 1.42, .6], [1.5, 1.32, .6], [2.3, .92, .6]], .56).box(color, 0, 1.12, 0, 5, .09, .95);
  for (const s of [1, -1]) b.box(PAL.white, s * 4.6, 1.2, .02, 4.4, .08, .78, 0, 0, s * .035).box(color, s * 7.3, 1.31, .04, 1.3, .07, .55, 0, 0, s * .05);
  b.prism(color, [[-4.6, .95], [-4.75, 2.1], [-4.25, 2.1], [-3.7, 1.05]], .09).box(PAL.white, 0, 2.1, -4.45, 2.6, .07, .55).cyl(PAL.ink, 0, .22, .5, .22, .12, 0, 0, Math.PI / 2, 10);
  return { g: grp(b.mesh()) };
}
export function makeBalloon(a = PAL.coral, b = PAL.cream, c = PAL.mustard) {
  const pts = []; for (let i = 0; i <= 16; i++) { const t = i / 16, an = lerp(-1.18, Math.PI / 2, t); pts.push(new THREE.Vector2(Math.max(.01, Math.cos(an) * 7.6 * (an < 0 ? lerp(.62, 1, (an + 1.18) / 1.18) : 1)), Math.sin(an) * (an < 0 ? 9.2 : 7.4))); }
  const L = new THREE.LatheGeometry(pts, 24).toNonIndexed(), P = L.attributes.position, C = [], t = new THREE.Color();
  for (let i = 0; i < P.count; i += 3) { const x = (P.getX(i) + P.getX(i + 1) + P.getX(i + 2)) / 3, y = (P.getY(i) + P.getY(i + 1) + P.getY(i + 2)) / 3, z = (P.getZ(i) + P.getZ(i + 1) + P.getZ(i + 2)) / 3, k = Math.floor((Math.atan2(z, x) + Math.PI) / (Math.PI / 6)) % 2; t.set(y > 0 && y < 2.4 ? c : k ? a : b); for (let j = 0; j < 3; j++) C.push(t.r, t.g, t.b); }
  L.setAttribute('color', new THREE.Float32BufferAttribute(C, 3)); const env = at(new THREE.Mesh(L, matDS), 0, 13.4, 0); env.castShadow = true;
  const B = new Builder(); for (const [x, z, w, d] of [[0, .85, 1.8, .1], [0, -.85, 1.8, .1], [.85, 0, .1, 1.8], [-.85, 0, .1, 1.8]]) B.box(PAL.wood, x, .62, z, w, 1.1, d).box(PAL.dark, x, 1.2, z, w + .06, .12, d + .06); B.box(PAL.wood, 0, .1, 0, 1.75, .16, 1.75).box(PAL.steel, 0, 3.05, 0, .5, .3, .5);
  for (const x of [-.82, .82]) for (const z of [-.82, .82]) B.rod(PAL.dark, x, 1.2, z, x * .3, 3, z * .3, .025).rod(PAL.dark, x, 1.2, z, x * 2.1, 5.1, z * 2.1, .015);
  const flame = at(new Builder().cone(PAL.mustard, 0, .9, 0, .3, 1.9, 8).cone(PAL.white, 0, .6, 0, .15, 1.1, 8).mesh(new THREE.MeshBasicMaterial({ vertexColors: true }), false, false), 0, 3.2, 0); flame.visible = false;
  return { g: grp(env, B.mesh(), flame), flame, env };
}
export function makeChute() {
  const b = new Builder(), n = 8, col = [PAL.coral, PAL.white, PAL.mustard, PAL.white];
  const P = i => { const a = lerp(-.95, .95, i / n); return [Math.sin(a) * 4.6, Math.cos(a) * 4.6 + 1.3]; };
  for (let i = 0; i < n; i++) { const [x, y] = P(i), [u, v] = P(i + 1), c = col[i % 4], nx = (x + u) / 9.2 * .28, ny = .28; b.quad([x, y, 1.2], [u, v, 1.2], [u, v, -1.3], [x, y, -1.3], c); b.quad([x + nx, y + ny, .9], [u + nx, v + ny, .9], [u, v, -1.3], [x, y, -1.3], c); b.quad([x, y, 1.2], [u, v, 1.2], [u + nx, v + ny, .9], [x + nx, y + ny, .9], PAL.plum); }
  for (let i = 0; i <= n; i += 2) { const [x, y] = P(i); for (const z of [1, -1]) b.rod(PAL.dark, x, y, z, Math.sign(x || 1) * .22, 1.55, 0, .012, 4); }
  return b.mesh(matDS);
}

/* ---------- townspeople ---------- */
export const pedGeo = () => new Builder().box(0x4a5273, .09, .4, 0, .14, .8, .16).box(0x4a5273, -.09, .4, 0, .14, .8, .16).box(0xffffff, 0, 1.08, 0, .42, .58, .25).box(0xffffff, .26, 1.05, 0, .1, .55, .13).box(0xffffff, -.26, 1.05, 0, .1, .55, .13).ball(PAL.skin, 0, 1.58, 0, .16, .18, .16).ball(PAL.plum, 0, 1.64, -.03, .17, .15, .17).build();
