// Swimming: strokes you learn one by one, stamina, holding your breath, climbing out, and a 100 m race at the beach.
import { THREE, Builder, PAL, matS, sign, clamp, lerp, damp, dampAngle } from './core.js';
import * as W from './world.js';
import { gain, has, k as K } from './skills.js';
import { swell, bubble, pick } from './water.js';
import { G, scene, rider, fig, puff, spots, MODES, save, teleport } from './play.js';
const { heightAt, groundAt, collide, addBox, pondAt, SEA } = W, sin = Math.sin, cos = Math.cos, P = G.p, I = G.inp, FOAM = 0xd8f4f5;
export const swimMax = () => Math.round((100 + 50 * (has('swim', 'sta1') + has('swim', 'sta2'))) * (G.lungs ?? 1)), breathMax = () => 18 * K('swim', 'lungs', 1.6);
export const S = { lvl: SEA, sta: 100, br: 18, under: false, depth: 0, out: false, lay: 0, st: 'tread', ledge: null, idle: 0, bt: 0, ph: 0, in: false };
export const STROKE = { tread: 'Treading water', back: 'Floating', dog: 'Dog paddle', breast: 'Breaststroke', crawl: 'Front crawl', fly: 'Butterfly', glide: 'Underwater' };
//             speed, stamina a second, animation rate
const PACE = { dog: [1.9, 2.1, 6.2], breast: [2.5, .9, 4], crawl: [3.3, 2, 5.6], fly: [4.9, 12, 7] };
G.waterAt = (x, z) => pondAt(x, z)?.y ?? SEA;
function rescue() { // you can't swim yet, so someone gets you out
  G.onHurt?.(6); G.sfx('splash'); puff(P.x, SEA, P.z, 14, 3, .3, FOAM); const x = P.x, z = P.z; for (let r = 3; r < 700; r += 4) for (let a = 0; a < 24; a++) { const X = x + Math.sin(a * .2618) * r, Z = z + Math.cos(a * .2618) * r, h = W.heightAt(X, Z); if (h > SEA + .7 && h < SEA + 14 && !G.waterDeep(X, Z) && !W.inside(X, h + 1, Z)) { teleport(X, Z, Math.atan2(X - x, Z - z)); return G.say('A lifeguard pulled you out. Swimming lessons are in the shop.'); } }
}
G.waterDeep = (x, z) => G.waterAt(x, z) - W.heightAt(x, z) > .3;
G.toSwim = lvl => { // called by walking when the ground drops away
  if (G.locked?.('swim')) return rescue();
  const vy = G.vel.y; Object.assign(S, { lvl, under: false, st: 'tread', idle: 0, ledge: null, lay: 0, in: true }); G.mode = 'swim'; G.ground = false; fig.pack.visible = false; fig.helmet.visible = false; G.vel.y = Math.max(vy * .4, -6); S.sink = vy < -3 ? .5 : 0;
  if (vy < -3) { puff(P.x, lvl, P.z, 8 + Math.min(-vy, 16), 1.6 - vy * .16, .3, FOAM); G.sfx('splash'); G.shake = Math.min(.2, -vy * .01); } if (!S.told) { S.told = 1; G.say('Swimming. Stop moving to float and get your breath back.'); }
};
function done(y) { S.in = false; S.under = false; S.depth = 0; G.under = false; G.mode = 'foot'; G.ground = true; P.y = y; G.vel.y = 0; fig.pack.visible = true; rider.rotation.set(0, G.yaw, 0); }
function ledge() { // a dock, boat ramp or steep bank just ahead that you could pull yourself onto
  if (groundAt(P.x, P.z, S.lvl + 2.2) > S.lvl - .3) return null; const fx = sin(G.yaw), fz = cos(G.yaw); for (const d of [.6, 1, 1.4]) { const x = P.x + fx * d, z = P.z + fz * d, t = groundAt(x, z, S.lvl + 1.7); if (t > S.lvl + .1 && t < S.lvl + 2.3) return { x: P.x + fx * (d + .45), z: P.z + fz * (d + .45), y: t }; } return null;
}
MODES.swim = dt => {
  const lvl = S.lvl = G.waterAt(P.x, P.z), sea = lvl === SEA, wave = sea ? swell(P.x, P.z) : 0, top = lvl - 1.05 + wave, fx = sin(G.cam.yaw), fz = cos(G.cam.yaw), m = Math.min(1, Math.hypot(I.x, I.y)), wq = 1 / Math.max(1, Math.hypot(I.x, I.y)), wx = (fx * I.y - fz * I.x) * wq, wz = (fz * I.y + fx * I.x) * wq, bed = groundAt(P.x, P.z, P.y); if (!S.in) { S.in = true; fig.pack.visible = false; }
  if (lvl - bed < 1.05) return done(bed); if (I.hit.quit && R.on) quitRace('Race stopped.');
  S.sink = Math.max(0, (S.sink ?? 0) - dt); const near = P.y > top - .4, moving = m > .12, max = swimMax();
  // going under
  if (I.hit.down && !S.under) { if (!has('swim', 'under')) { I.hit.down = I.b.down = false; if (G.onLocked('swim')) return; } else if (lvl - bed < 2.3) G.say('Too shallow to dive here.'); else if (S.br > 4) { S.under = true; G.vel.y = -2.4; G.sfx('splash'); puff(P.x, lvl, P.z, 6, 1.6, .16, FOAM); } }
  const spr = I.b.sprint && moving && !S.out && S.sta > 0, st = S.under ? 'glide' : !moving ? S.idle > 1.6 && has('swim', 'float') ? 'back' : 'tread' : spr && has('swim', 'fly') ? 'fly' : m > .75 && has('swim', 'crawl') ? 'crawl' : has('swim', 'breast') ? 'breast' : 'dog'; S.idle = moving || S.under ? 0 : S.idle + dt; S.st = st; S.spr = spr;
  const p = PACE[st], sp = S.under ? 2.2 * K('swim', 'dolphin', 1.5) * m : p ? p[0] * (spr && st !== 'fly' ? 1.4 : 1) * (S.out ? .45 : 1) * (.45 + .55 * m) : 0, h = S.under ? 2.6 : 2.1;
  G.vel.x = damp(G.vel.x, moving ? wx / m * sp : 0, h, dt); G.vel.z = damp(G.vel.z, moving ? wz / m * sp : 0, h, dt); if (moving) G.yaw = dampAngle(G.yaw, Math.atan2(wx, wz), S.under ? 5 : 4, dt); const x0 = P.x, z0 = P.z; P.x += G.vel.x * dt; P.z += G.vel.z * dt; collide(P, .42, P.y, 1.3);
  // up and down
  if (S.under) { const ud = (I.b.up ? 1 : 0) - (I.b.down ? 1 : 0); G.vel.y = damp(G.vel.y, S.br <= 0 ? 4.5 : ud ? ud * 2.3 * K('swim', 'dolphin', 1.25) : .35, 3, dt); } else if (S.sink <= 0) G.vel.y = damp(G.vel.y, clamp((top - P.y) * 5, -2, 3.2), 8, dt);
  P.y += G.vel.y * dt; const lo = groundAt(P.x, P.z, P.y) + .35; if (P.y < lo) { P.y = lo; G.vel.y = Math.max(0, G.vel.y); } if (P.y > top && (S.under || G.vel.y > 0)) { P.y = top; G.vel.y = 0; }
  S.depth = Math.max(0, lvl - 1 - P.y); G.under = sea && S.depth > .7;
  if (S.under) {
    S.br -= dt * (m > .1 ? 1 : .75); if (S.depth > .6) S.deep = true; if (S.br < 5 && (S.warn = (S.warn ?? 0) - dt) < 0 && S.br > 0) { S.warn = 1.2; G.sfx('tick2'); } if (S.br <= 0 && !S.gasp) { S.gasp = true; G.onHurt?.(12); G.say('Out of breath. Heading up.'); G.sfx('bad'); }
    if ((S.bt -= dt) < 0) { S.bt = 1.1; bubble(P.x + sin(G.yaw) * .9, P.y + .6, P.z + cos(G.yaw) * .9, S.br < 5 ? 5 : 2); } gain('swim', dt * (.45 + S.depth * .03)); pick(1.9, 'swim');
    if (S.deep && P.y > top - .25 && (!I.b.down || S.br <= 0)) { S.under = S.deep = false; if (S.gasp) { S.gasp = false; S.sta = 0; S.out = true; } G.sfx('splash'); puff(P.x, lvl, P.z, 7, 1.8, .18, FOAM); } else if (!S.deep && !I.b.down && G.vel.y > 0) S.under = false;
  } else {
    S.br = Math.min(breathMax(), S.br + 7 * dt); const cost = spr ? 12 * (st === 'fly' ? .9 : 1) : p ? p[1] * m : -(st === 'back' ? 16 : 8); S.sta = clamp(S.sta - cost * dt, 0, max); if (S.sta <= 0 && !S.out) { S.out = true; G.say('Worn out. Stop and float until you get your breath back.'); G.sfx('bad'); } if (S.out && S.sta > 28) S.out = false;
    if (moving) gain('swim', dt * Math.hypot(G.vel.x, G.vel.z) * .25);
  }
  // how it looks: arms, splashes and how flat you lie
  const v = Math.hypot(P.x - x0, P.z - z0) / Math.max(dt, .001), rate = S.under ? 3 + v * 1.2 : p ? p[2] * (S.out ? .6 : spr && st !== 'fly' ? 1.35 : 1) * (.5 + .5 * m) : 2.6, was = S.ph; S.ph += rate * dt; const turn = Math.PI * (st === 'crawl' || st === 'dog' ? 1 : 2);
  if (p && near && Math.floor(S.ph / turn) !== Math.floor(was / turn) && v > .8) { const s = Math.floor(S.ph / Math.PI) % 2 ? 1 : -1, w = st === 'crawl' ? .35 * s : 0, a = G.yaw; puff(P.x + sin(a) * .9 + cos(a) * w, lvl + .05, P.z + cos(a) * .9 - sin(a) * w, st === 'fly' ? 9 : st === 'crawl' ? 4 : 2, st === 'fly' ? 1.9 : 1.1, .1, FOAM); G.sfx('stroke'); }
  fig.pose('swim', dt, { st, ph: S.ph, k: 12 }); S.lay = damp(S.lay, st === 'tread' ? 0 : st === 'back' ? -1 : st === 'dog' ? .8 : 1, 4.5, dt); const L = S.lay, q = Math.abs(L), nr = clamp(1 - S.depth / .8); rider.position.set(P.x - sin(G.yaw) * .85 * L, P.y + lerp(-.24, lerp(.5, .85, nr), q) + sin(G.t * 1.9) * .03 * nr, P.z - cos(G.yaw) * .85 * L); rider.rotation.set(S.under ? clamp(-G.vel.y * .22, -.7, .7) : 0, G.yaw, st === 'crawl' ? 0 : sin(G.t * 1.2) * .04);
  S.ledge = S.under ? null : ledge(); if (I.hit.out && S.ledge) { const l = S.ledge; P.x = l.x; P.z = l.z; G.vel.set(0, 0, 0); done(l.y); puff(l.x, l.y, l.z, 7, 1, .12, FOAM); G.sfx('land'); }
};
const tele = G.onTeleport; G.onTeleport = () => { tele(); if (S.in) { S.in = false; fig.pack.visible = true; } Object.assign(S, { under: false, depth: 0, sta: swimMax(), br: breathMax(), out: false, gasp: false }); if (R.on && !R.go) quitRace(); };

/* ---------- the 100 m race: out to the far float and back ---------- */
export const LANE = { x0: -7, x1: -57, z: 1137.5, dock: -4.4 }, MEDAL = [[28, 'Gold', 100], [38, 'Silver', 60], [56, 'Bronze', 30]]; const TOP = SEA + .9;
export const R = { on: false, t: 0, cd: 0, leg: 0, last: 9 };
export function quitRace(why) { if (!R.on) return; R.on = false; G.target = null; if (why) G.say(why); }
{
  const B = new Builder(), z0 = 1110, z1 = 1146, x = LANE.dock, n = Math.round((z1 - z0) / 1.2); addBox(x, (z0 + z1) / 2, 2.4, (z1 - z0) / 2, SEA - 1.2, TOP); for (let i = 0; i < n; i++) B.box(i % 2 ? 0xb98050 : 0xc99160, x, TOP - .08, z0 + .6 + i * 1.2, 4.8, .16, 1.14); B.box(PAL.wood, x, TOP - .3, (z0 + z1) / 2, 4.4, .3, z1 - z0 - .4); for (let z = z0 + 3; z <= z1; z += 8) for (const s of [-1, 1]) B.cyl(PAL.wood, x + s * 2.2, TOP - 3, z, .17, 7.2, 0, 0, 0, 8).cyl(PAL.white, x + s * 2.2, TOP + .62, z, .19, .1, 0, 0, 0, 8);
  addBox(LANE.x1 - 1.2, 1137, 1, 8, SEA - 1.2, SEA + .35); B.box(PAL.white, LANE.x1 - 1.2, SEA + .15, 1137, 2, .4, 16).box(PAL.coral, LANE.x1 - 1.2, SEA + .37, 1137, 1.6, .05, 15.6); for (let k = 0; k <= 5; k++) { const z = 1130 + k * 3; for (let i = 0; i <= 32; i++) { const X = lerp(LANE.dock - 2.6, LANE.x1 - .1, i / 32); B.ball(i % 4 < 2 ? PAL.coral : PAL.white, X, SEA + .06, z, .13, .13, .13); } }
  for (let k = 0; k < 5; k++) B.box([PAL.blue, PAL.teal, PAL.mustard, PAL.blue, PAL.plum][k], x - 1.9, TOP + .2, 1131.5 + k * 3, .7, .4, .7); // starting blocks
  B.rod(PAL.white, x + 1.2, TOP, 1146, x + 1.2, TOP + 2.8, 1146, .06).rod(PAL.white, x - 1.2, TOP, 1146, x - 1.2, TOP + 2.8, 1146, .06); const s = sign('100 M SWIM', 4, 1, '#1f6fa3'); s.position.set(x, TOP + 2.3, 1145.9); s.rotation.y = Math.PI; scene.add(s); scene.add(B.mesh(matS));
  spots.push({ x, z: LANE.z, y: TOP, r: 5.5, label: 'Race: 100 m swim', on: () => G.mode === 'foot' && !R.on, go() { Object.assign(R, { on: true, go: true, t: 0, cd: 2.6, leg: 0, last: 9 }); teleport(x - 1.9, LANE.z, -Math.PI / 2, TOP + .4); R.go = false; } });
}
export function swimTick(dt) {
  if (S.in && G.mode !== 'swim') { S.in = false; if (G.mode !== 'dive') G.under = false; if (!['hang', 'dive', 'golf', 'putt'].includes(G.mode)) fig.pack.visible = true; } if (G.mode !== 'swim' && S.sta < swimMax()) { S.sta = Math.min(swimMax(), S.sta + 22 * dt); S.br = breathMax(); S.out = false; }
  if (!R.on) return;
  if (R.cd > 0) { R.cd -= dt; const n = Math.ceil(R.cd / .85); P.set(LANE.dock - 1.9, TOP + .4, LANE.z); G.vel.set(0, 0, 0); G.ground = true; G.yaw = -Math.PI / 2; if (n !== R.last) { R.last = n; G.big(n > 0 ? String(n) : 'Go', n > 0 ? 'Swim to the red float, touch it, and come back' : 'Hold Sprint for a burst'); G.sfx(n > 0 ? 'tick2' : 'win'); } if (R.cd <= 0) { P.x = LANE.x0 - 1.2; P.y = SEA - .7; G.vel.set(-6, -3.4, 0); G.toSwim(SEA); G.vel.x = -6; } return; }
  if (G.mode !== 'swim' || Math.abs(P.z - LANE.z) > 40) return quitRace('Race stopped.'); R.t += dt; const out = R.leg === 0; G.target = { x: out ? LANE.x1 : LANE.x0, z: LANE.z, y: SEA };
  if (out && P.x < LANE.x1 + .75) { R.leg = 1; G.vel.x = 4.5; G.sfx('chime'); G.say(`Halfway: ${R.t.toFixed(1)} s. Now back to the dock.`); }
  else if (!out && P.x > LANE.x0 - .75) { G.scored?.('swimT', +R.t.toFixed(1)); const t = +R.t.toFixed(1), was = save.best.swimT, i = MEDAL.findIndex(q => t <= q[0]), won = i < 0 ? 9 : i, had = 3 - (save.best.swimM ?? 0); let prize = 0; quitRace(); if (!was || t < was) save.best.swimT = t; if (won < had) { for (let j = had - 1; j >= won; j--) prize += MEDAL[j][2]; save.best.swimM = 3 - won; G.pay(prize); } gain('swim', 16 + (i < 0 ? 0 : (3 - i) * 6)); G.dirty = true; const nx = MEDAL[i < 0 ? 2 : i - 1]; G.big(`${t.toFixed(1)} seconds${i < 0 ? '' : `: ${MEDAL[i][1].toLowerCase()}`}`, prize ? `You win $${prize}.` : was && t < was ? 'That’s your best.' : nx ? `${nx[1]} needs ${nx[0]} s.` : 'Beautifully swum.'); G.sfx('win'); }
  else if (R.t > 240) quitRace('Race stopped.');
}
