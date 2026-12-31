// Health, food and first aid: getting hurt, passing out, eating, and the carts, trucks and huts that sell food.
import { THREE, Builder, PAL, matS, mat, sign, clamp, lerp, sstep } from './core.js';
import * as W from './world.js';
import * as SK from './skills.js';
import { G, scene, fig, people, spots, save, teleport, wear } from './play.js';
import { extra } from './sky.js';
import { J, quitJob } from './jobs.js';
import { RX, stop as stopRace } from './race.js';
import { SP } from './sport.js';
import { shape } from './fit.js';
const { addBox, BASE } = W, { sin, cos, PI } = Math, I = G.inp;

/* ---------- what there is to eat ---------- */
export const FOOD = { // name, price, health, pep in seconds (15 more stamina), fat, shape in your hand
  dog: ['Hot dog', 4, 25, 0, 3, 'dog'], veg: ['Veggie dog', 4, 25, 0, 1.5, 'dog'], pretzel: ['Pretzel', 3, 15, 0, 1.5, 'pretzel'], pop: ['Popcorn', 3, 12, 0, 1.5, 'box'], lemon: ['Lemonade', 2, 8, 120, 1, 'cup'],
  ice: ['Ice cream', 3, 14, 0, 3, 'cone'], sorbet: ['Fruit sorbet', 3, 14, 0, 1, 'cone'], taco: ['Tacos', 6, 35, 0, 2.5, 'taco'], salad: ['Bean salad', 5, 30, 0, 0, 'box'], burger: ['Burger', 8, 45, 0, 5, 'burger'], fries: ['Fries', 4, 18, 0, 3.5, 'box'],
  fish: ['Fish and chips', 9, 50, 0, 4.5, 'box'], soup: ['Soup', 5, 32, 0, 0, 'cup'], cocoa: ['Hot chocolate', 3, 14, 120, 2, 'cup'], coffee: ['Coffee', 3, 5, 240, 0, 'cup'], muffin: ['Muffin', 3, 16, 0, 2.5, 'burger'], fruit: ['Fruit cup', 3, 16, 0, 0, 'cup'], aid: ['First aid kit', 18, 75, 0, 0, 'kit']
};
export const KIND = {
  dog: { name: 'Hot dogs', col: PAL.red, bg: '#d93a30', menu: ['dog', 'veg', 'pretzel', 'lemon'] }, ice: { name: 'Ice cream', col: PAL.plum, bg: '#7c4c7d', menu: ['ice', 'sorbet', 'fruit', 'lemon'] }, coffee: { name: 'Coffee', col: PAL.teal, bg: '#2a7f86', menu: ['coffee', 'muffin', 'fruit', 'cocoa'] },
  burger: { name: 'Burgers', col: PAL.mustard, bg: '#1f4fa3', menu: ['burger', 'fries', 'salad', 'lemon'] }, taco: { name: 'Tacos', col: PAL.teal, bg: '#d93a30', menu: ['taco', 'salad', 'lemon'] }, fish: { name: 'Fish and chips', col: PAL.blue, bg: '#1f4fa3', menu: ['fish', 'fries', 'lemon'] },
  cocoa: { name: 'Hot drinks', col: PAL.red, bg: '#d93a30', menu: ['cocoa', 'soup', 'coffee', 'muffin'] }, snack: { name: 'Snack bar', menu: ['dog', 'pop', 'pretzel', 'ice', 'lemon'] }
};
export const says = id => { const [, , h, pep] = FOOD[id]; return `${h} health${pep ? `, and 15 more stamina for ${pep / 60} minutes` : ''}`; };

/* ---------- health ---------- */
export const HP = { calm: 99, flash: 0, glow: 0, out: 0, moved: false, eat: null, told: -99 };
export const hp = () => { const v = save.opt.hp; return Number.isFinite(v) ? clamp(v, 0, 100) : 100; }, bag = () => save.opt.bag ??= {}, held = () => Object.keys(bag()).filter(k => FOOD[k] && bag()[k] > 0), count = () => held().reduce((a, k) => a + bag()[k], 0), ROOM = 6;
export function hurt(n) { if (G.running && G.mode === 'drive') n *= .15;
  if (!(n > 0) || save.opt.hurt === false || G.testing || SP.on || HP.out > 0 || G.mode === 'title') return; n *= ({ Easy: .6, Hard: 1.35 }[SK.mode()] ?? 1) * (G.pad ?? 1); if (n < 1) return;
  let v = hp() - n; if (RX.on) v = Math.max(5, v); HP.calm = 0; HP.flash = Math.max(HP.flash, clamp(.35 + n / 60)); save.opt.hp = Math.max(0, v); G.dirty = true; if (v <= 0) { HP.out = 3.4; HP.moved = false; HP.eat = null; save.stat.faints = (save.stat.faints ?? 0) + 1; }
}
G.onHurt = hurt; const mend = n => { const was = hp(); save.opt.hp = Math.min(100, was + n); if (save.opt.hp > was) HP.glow = 1; G.dirty = true; return Math.round(save.opt.hp - was); };
export function patch() { const n = mend(100); G.sfx('chime'); G.say(n > 0 ? 'All patched up. Mind how you go.' : 'You’re in perfect health.'); }
G.onHome = () => { if (hp() < 99) { mend(100); setTimeout(() => G.say('Home sweet home. You feel much better.'), 60); } };
export const asleep = () => HP.out > 0;
export function eat(id) { if (HP.eat || !FOOD[id]) return false; HP.eat = { id, t: 0, n: 0, len: FOOD[id][5] === 'cup' ? 1.7 : id === 'aid' ? 2 : 2.5 }; for (const k in hand) hand[k].visible = k === FOOD[id][5]; return true; }
export const fromBag = id => { if (!(bag()[id] > 0) || HP.eat || !eat(id)) return false; if (--bag()[id] <= 0) delete bag()[id]; G.dirty = true; return true; };
export const best = () => { const need = 100 - hp(), L = held().filter(k => FOOD[k][2] >= 10).sort((a, b) => FOOD[a][2] - FOOD[b][2]); return need < 2 || !L.length ? null : L.find(k => FOOD[k][2] >= need) ?? L.at(-1); };
export const heal = () => { const k = best(); if (k) fromBag(k); };
function swallow(id) {
  const [n, , h, pep, fat] = FOOD[id], got = mend(h); if (pep) G.pep = Math.max(G.pep ?? 0, pep); if (fat) shape('fat', fat); save.stat.ate = (save.stat.ate ?? 0) + (id === 'aid' ? 0 : 1); G.sfx('tick2');
  G.say(`${n}: ${got > 0 ? `${got} health back` : 'tasty, but you were already in full health'}.${pep ? ` 15 more stamina for ${pep / 60} minutes.` : ''}`);
}

/* ---------- the food in your hand ---------- */
const hand = {
  dog: new Builder().ball(0xd9a05b, 0, 0, 0, .062, .05, .13, 1).ball(0xb5482f, 0, .035, 0, .034, .034, .155, 1).rod(PAL.mustard, 0, .07, -.1, .012, .07, 0, .009, 4).rod(PAL.mustard, .012, .07, 0, -.006, .07, .1, .009, 4), cone: new Builder().cone(0xd9a05b, 0, -.02, 0, .05, .17, 8, PI, 0, 0).ball(PAL.cream, 0, .09, 0, .066, .062, .066, 1).ball(0xf0a0b0, 0, .16, 0, .05, .05, .05, 1),
  cup: new Builder().cyl(PAL.white, 0, .02, 0, .043, .15, 0, 0, 0, 10, 1.25).cyl(PAL.red, 0, .03, 0, .05, .055, 0, 0, 0, 10, 1.08).cyl(PAL.dark, 0, .1, 0, .056, .02, 0, 0, 0, 10), taco: new Builder().cyl(0xf0b94a, 0, .02, 0, .1, .045, 0, 0, PI / 2, 12).ball(0x5fae4a, 0, .075, .02, .03, .04, .075, 1).ball(0xb5482f, 0, .07, -.04, .03, .035, .05, 1),
  burger: new Builder().ball(0xd9954a, 0, .045, 0, .085, .055, .085, 1).cyl(0x5fae4a, 0, .02, 0, .092, .016, 0, 0, 0, 10).cyl(0x6b3a22, 0, 0, 0, .085, .03, 0, 0, 0, 10).cyl(0xd9954a, 0, -.028, 0, .08, .03, 0, 0, 0, 10), box: new Builder().box(PAL.red, 0, 0, 0, .12, .13, .07).box(PAL.white, 0, 0, .037, .05, .13, .005).box(0xf6cf6a, -.03, .08, 0, .02, .09, .02).box(0xf6cf6a, 0, .09, .01, .02, .1, .02).box(0xf6cf6a, .03, .08, -.01, .02, .08, .02),
  pretzel: new Builder().rod(0xa8642c, -.07, .04, 0, 0, -.05, 0, .02).rod(0xa8642c, .07, .04, 0, 0, -.05, 0, .02).rod(0xa8642c, -.07, .04, 0, -.03, .09, 0, .02).rod(0xa8642c, .07, .04, 0, .03, .09, 0, .02).rod(0xa8642c, -.03, .09, 0, .035, -.01, .01, .018).rod(0xa8642c, .03, .09, 0, -.035, -.01, .01, .018), kit: new Builder().box(PAL.white, 0, 0, 0, .2, .14, .09).box(PAL.green ?? 0x2f9e6a, 0, 0, .047, .09, .028, .005).box(PAL.green ?? 0x2f9e6a, 0, 0, .047, .028, .09, .005).box(PAL.dark, 0, .085, 0, .07, .02, .02)
};
for (const k in hand) { hand[k] = hand[k].mesh(); hand[k].visible = false; hand[k].position.set(0, -.31, .05); hand[k].rotation.x = 2.3; hand[k].scale.setScalar(1.25); fig.arm[1].e.add(hand[k]); }

/* ---------- carts, trucks and huts: the front, where you stand, faces +z ---------- */
const cloth = (b, c, y, r, x = 0, z = 0) => { for (let i = 0; i < 8; i++) { const a = i * PI / 4 + PI / 8, q = a + PI / 4, A = [x + sin(a) * r, y - .42, z + cos(a) * r], B = [x + sin(q) * r, y - .42, z + cos(q) * r], T = [x, y, z], k = i % 2 ? PAL.cream : c; b.tri(T, A, B, k).tri(T, B, A, k); } b.rod(PAL.white, x, .9, z, x, y + .1, z, .035); };
const wheel = (b, x, z, r = .36) => { b.cyl(PAL.ink, x, r, z, r, .09, 0, 0, PI / 2, 14).cyl(PAL.steel, x, r, z, r * .55, .11, 0, 0, PI / 2, 8); };
const pots = (b, y, z) => { b.cyl(PAL.red, .62, y + .1, z, .05, .2, 0, 0, 0, 8).cone(PAL.red, .62, y + .25, z, .03, .1, 6).cyl(PAL.mustard, .76, y + .1, z, .05, .2, 0, 0, 0, 8).cone(PAL.mustard, .76, y + .25, z, .03, .1, 6); };
const MAKE = {
  dog(b) { b.box(PAL.red, 0, .78, 0, 1.75, .66, .86).box(PAL.white, 0, .78, .44, 1.78, .16, .02).box(PAL.steel, 0, 1.14, 0, 1.86, .07, .98).box(PAL.steel, -.42, 1.24, -.08, .72, .16, .56).cyl(PAL.steel, -.42, 1.32, -.08, .27, .7, 0, 0, PI / 2, 12).rod(PAL.dark, -.52, 1.6, -.08, -.32, 1.6, -.08, .025); wheel(b, -.98, .1, .42); wheel(b, .98, .1, .42); b.rod(PAL.steel, -.7, 1, -.45, -.7, 1.02, -.82, .025).rod(PAL.steel, .7, 1, -.45, .7, 1.02, -.82, .025).rod(PAL.wood, -.76, 1.02, -.82, .76, 1.02, -.82, .03).box(PAL.dark, 0, .24, .3, .08, .46, .08); pots(b, 1.18, .25); cloth(b, PAL.red, 2.95, 1.3, .15, -.1); b.ball(0xd9a05b, .2, 1.33, .2, .3, .12, .13, 1).ball(0xb5482f, .2, 1.41, .2, .36, .07, .07, 1).rod(PAL.mustard, -.02, 1.48, .2, .18, 1.49, .23, .018, 4).rod(PAL.mustard, .18, 1.49, .23, .4, 1.48, .18, .018, 4); return [.95, .5, 2.4, [0, 2.28, .72, 1.7, .4], 1.05]; },
  ice(b) { b.box(PAL.plum, 0, .78, 0, 1.6, .7, .84).box(PAL.white, 0, .56, .43, 1.62, .1, .02).box(PAL.white, 0, 1.15, 0, 1.68, .08, .92); for (const x of [-.45, 0, .45]) b.cyl(PAL.steel, x, 1.21, -.05, .17, .05, 0, 0, 0, 12).ball(PAL.dark, x, 1.25, -.05, .035); wheel(b, -.9, .1, .4); wheel(b, .9, .1, .4); b.rod(PAL.steel, -.6, 1, -.44, -.6, 1.02, -.8, .025).rod(PAL.steel, .6, 1, -.44, .6, 1.02, -.8, .025).rod(PAL.wood, -.66, 1.02, -.8, .66, 1.02, -.8, .03); cloth(b, PAL.plum, 2.9, 1.25, 0, -.1); b.cone(0xd9a05b, .98, 1.72, .32, .16, .55, 10, PI, 0, 0).ball(PAL.cream, .98, 2.06, .32, .2, .18, .2, 2).ball(0xf0a0b0, .98, 2.28, .32, .16, .15, .16, 2).ball(PAL.red, .98, 2.45, .32, .05).rod(PAL.steel, .74, 1.1, .32, .98, 1.5, .32, .02); return [.9, .5, 2.3, [0, 2.24, .7, 1.6, .38], 1.05]; },
  coffee(b) { b.box(PAL.teal, 0, .78, 0, 1.7, .74, .86).box(PAL.wood, 0, 1.18, 0, 1.8, .07, .98).box(PAL.steel, -.4, 1.45, -.1, .7, .46, .46).cyl(PAL.dark, -.55, 1.36, .15, .03, .12).cyl(PAL.dark, -.25, 1.36, .15, .03, .12).cyl(PAL.white, .35, 1.3, .1, .055, .15, 0, 0, 0, 8, 1.2).cyl(PAL.white, .5, 1.3, .14, .055, .15, 0, 0, 0, 8, 1.2); wheel(b, -.94, .1, .4); wheel(b, .94, .1, .4); cloth(b, PAL.teal, 2.9, 1.28, 0, -.1); b.cyl(PAL.white, .98, 1.72, .28, .15, .42, 0, 0, 0, 12, 1.25).cyl(PAL.mustard, .98, 1.7, .28, .172, .17, 0, 0, 0, 12, 1.08).cyl(PAL.dark, .98, 1.95, .28, .195, .05, 0, 0, 0, 12).rod(PAL.steel, .8, 1.15, .28, .98, 1.52, .28, .02); return [.92, .5, 2.3, [0, 2.24, .7, 1.6, .38], 1.05]; },
  truck(b, c) { b.box(c, 0, .95, .92, 4.4, 1, .12).box(c, 0, 1.6, -.95, 4.4, 2.3, .12).box(c, -2.2, 1.6, 0, .12, 2.3, 2).box(c, 2.2, 1.6, 0, .12, 2.3, 2).box(PAL.white, 0, 2.82, 0, 4.56, .16, 2.14).box(c, -1.85, 2.05, .92, .7, 1.4, .12).box(c, 1.85, 2.05, .92, .7, 1.4, .12).box(PAL.dark, 0, .46, 0, 4.3, .1, 1.9).box(PAL.steel, 0, 1.49, 1.06, 3.1, .07, .5).box(PAL.white, 0, .7, .99, 4.42, .14, .02); for (let i = 0; i < 8; i++) b.box(i % 2 ? PAL.cream : PAL.red, -1.36 + i * .39, 2.52, 1.42, .39, .05, 1.1, .32, 0, 0); b.box(c, -2.95, 1.15, 0, 1.4, 1.3, 1.9).box(PAL.glass, -3.1, 1.95, 0, .95, .6, 1.7).box(c, -3.02, 2.3, 0, 1.15, .1, 1.86).box(PAL.white, -3.67, .95, .6, .05, .2, .3).box(PAL.white, -3.67, .95, -.6, .05, .2, .3).box(PAL.dark, -3.68, .62, 0, .1, .18, 1.9); for (const x of [-2.9, 1.3]) for (const z of [-.86, .86]) b.cyl(PAL.ink, x, .42, z, .42, .24, PI / 2, 0, 0, 14).cyl(PAL.steel, x, .42, z, .22, .27, PI / 2, 0, 0, 8); b.box(PAL.steel, 1, 1.75, -.7, 1.4, .1, .4).box(0x8d8a94, -.9, 2.96, -.5, .5, .2, .5); pots(b, 1.52, 1.12); return [2.9, 1.05, 2.8, [0, 3.24, 1.02, 3, .62], .15, .5]; },
  burger(b) { const r = MAKE.truck(b, PAL.mustard); b.ball(0xd9954a, 1.55, 3.36, 0, .62, .4, .62, 2).cyl(0x5fae4a, 1.55, 3.32, 0, .68, .09, 0, 0, 0, 12).cyl(0x6b3a22, 1.55, 3.21, 0, .63, .18, 0, 0, 0, 14).cyl(0xf6cf6a, 1.55, 3.12, 0, .67, .05, 0, .3, 0, 4).cyl(0xd9954a, 1.55, 2.99, 0, .6, .2, 0, 0, 0, 14); r[3] = [-.5, 3.26, 1.02, 2.6, .62]; return r; },
  taco(b) { const r = MAKE.truck(b, PAL.teal); b.cyl(0xf0b94a, 1.55, 3.16, .12, .7, .06, PI / 2, 0, 0, 18).cyl(0xf0b94a, 1.55, 3.16, -.12, .7, .06, PI / 2, 0, 0, 18); for (let i = 0; i < 7; i++) { const a = -.95 + i * .32; b.ball([0x5fae4a, 0xd9432f, 0xf6cf6a][i % 3], 1.55 + sin(a) * .68, 3.16 + cos(a) * .68, 0, .15, .13, .13, 1); } r[3] = [-.5, 3.26, 1.02, 2.6, .62]; return r; },
  hut(b, c, roof) { b.box(PAL.wood, 0, .58, .9, 3.2, 1.16, .16).box(PAL.wood, 0, 1.5, -1.1, 3.4, 3, .14); for (const s of [-1, 1]) b.box(PAL.wood, s * 1.66, 1.35, -.1, .14, 2.7, 2.1).box(PAL.white, s * 1.6, 1.6, .98, .16, 3.2, .16); for (let i = 0; i < 4; i++) b.box(c, 0, .22 + i * .27, .99, 3.1, .08, .03); b.box(PAL.cream, 0, 1.2, .98, 3.5, .09, .7).prism(roof, [[-1.5, 0], [0, 1.15], [1.6, 0]], 3.8, 0, 3.05, 0); return [1.75, 1.15, 3, [0, 2.78, 1.12, 2.9, .56], .1]; },
  fish(b) { const r = MAKE.hut(b, PAL.blue, PAL.blue); b.ball(PAL.steel, 1.05, 1.42, 1, .3, .12, .07, 2).cone(PAL.steel, .7, 1.42, 1, .13, .2, 6, 0, 0, -PI / 2).ball(PAL.ink, 1.22, 1.45, 1.06, .02).cyl(PAL.red, -1.1, 1.36, 1, .07, .22, 0, 0, 0, 8); return r; },
  cocoa(b) { const r = MAKE.hut(b, PAL.red, PAL.red); b.cyl(PAL.red, 1.15, 1.4, 1, .15, .3, 0, 0, 0, 12).cyl(0x6b3a22, 1.15, 1.55, 1, .13, .02, 0, 0, 0, 12).ball(PAL.white, 1.12, 1.58, 1.03, .05).ball(PAL.white, 1.2, 1.58, .97, .045).box(PAL.steel, -.8, 1.45, .92, .5, .42, .4); return r; },
  aid(b) { b.box(PAL.white, 0, 1.3, -1.2, 3.6, 2.6, .12); for (const s of [-1, 1]) b.box(PAL.white, s * 1.76, 1.3, -.1, .12, 2.6, 2.1); b.prism(PAL.white, [[-1.4, 0], [0, 1], [1.5, 0]], 3.9, 0, 2.6, 0).box(GREEN, 0, 2.62, 1.45, 3.92, .14, .1).box(PAL.cream, 0, .5, -.35, 1.9, .16, .8).box(GREEN, 0, .62, -.35, 1.9, .1, .8).box(PAL.white, -.72, .7, -.35, .4, .12, .6); for (const x of [-.85, .85]) b.rod(PAL.steel, x, 0, -.35, x, .5, -.35, .04); b.box(GREEN, 0, 1.75, -1.13, .84, .26, .04).box(GREEN, 0, 1.75, -1.13, .26, .84, .04).rod(PAL.white, 1.95, 0, 1.2, 1.95, 3.9, 1.2, .05).box(PAL.white, 1.95, 3.7, 1.2, 1, 1, .08).box(GREEN, 1.95, 3.7, 1.2, .7, .22, .11).box(GREEN, 1.95, 3.7, 1.2, .22, .7, .11); return [1.85, 1.3, 2.6, [0, 2.2, 1.52, 2.2, .5], -.55]; }
};
const GREEN = 0x2f9e6a;
export const STANDS = [['town', 'dog', -14, 62, -PI / 2], ['skate', 'ice', 20, 60, PI / 2], ['station', 'coffee', 26.4, 246.1, PI], ['air', 'burger', -885, 285, -PI / 2], ['beach', 'ice', -40, 1018, 0], ['pier', 'fish', 297.9, 1039.4, 0], ['ski', 'cocoa', -573, -617.4, PI / 2], ['lake', 'cocoa', 764.1, -629, PI], ['sports', 'dog', -167, -79, -PI / 2], ['fair', 'dog', 824, 121, PI], ['golf', 'coffee', 240, 529, PI], ['meadow', 'dog', 890, 340, PI], ['gorge', 'dog', -361.5, 601.1, -PI / 2], ['dirt', 'taco', -134, 308, PI / 2]].map(([id, kind, x, z, yaw]) => ({ id, kind, x, z, yaw, y: W.groundAt(x, z) }));
export const POSTS = [['town', -60, 66, PI / 2], ['ski', -523.2, -622.5, -PI / 2], ['beach', -70, 1015, 0]].map(([id, x, z, yaw]) => ({ id, kind: 'aid', x, z, yaw, y: W.groundAt(x, z) }));
const GEO = {}, SIGN = {};
for (const o of [...STANDS, ...POSTS]) {
  if (!GEO[o.kind]) { const b = new Builder(); GEO[o.kind] = { r: MAKE[o.kind](b), g: b.build() }; const [, , , [, , , w, h]] = GEO[o.kind].r; SIGN[o.kind] = o.kind === 'aid' ? sign('FIRST AID', w, h, '#2f9e6a') : sign(KIND[o.kind].name.toUpperCase(), w, h, KIND[o.kind].bg); }
  const { r: [hx, hz, tall, [sx, sy, sz], back, lift = 0], g } = GEO[o.kind], c = cos(o.yaw), s = sin(o.yaw), put = (x, z) => [o.x + x * c + z * s, o.z - x * s + z * c], turn = Math.abs(s) > .5, m = o.m = new THREE.Group(), body = new THREE.Mesh(g, matS), sg = SIGN[o.kind].clone();
  body.castShadow = body.receiveShadow = true; sg.position.set(sx, sy, sz); m.add(body, sg); m.position.set(o.x, o.y, o.z); m.rotation.y = o.yaw; scene.add(m); if (o.kind === 'aid') { for (const [x, z, a, b] of [[0, -1.2, 1.8, .1], [-1.76, -.1, .1, 1.05], [1.76, -.1, .1, 1.05], [0, -.35, .95, .4]]) { const [X, Z] = put(x, z); addBox(X, Z, turn ? b : a, turn ? a : b, o.y - 1, o.y + (x || z < -1 ? 2.6 : .7)); } } else { const [X, Z] = put(o.kind === 'burger' || o.kind === 'taco' ? -.72 : 0, 0); addBox(X, Z, turn ? hz : hx, turn ? hx : hz, o.y - 1, o.y + (hx < 1 ? 1.2 : tall)); }
  const vend = back > 1 ? -back : o.kind === 'aid' ? -.72 : -.05, [vx, vz] = put(o.kind === 'aid' ? 1.25 : 0, vend); o.man = { st: -1, x: vx, z: vz, y: o.y + lift, yaw: o.yaw, show: 1 }; people.push(o.man); o.behind = [vx, vz]; [o.fx, o.fz] = put(0, hz + (o.kind === 'aid' ? .9 : 1.1));
  spots.push({ x: o.fx, z: o.fz, y: o.y, r: 2.5, label: o.kind === 'aid' ? 'First aid' : KIND[o.kind].name, on: () => !G.testing && !SP.on && !HP.out, go: () => o.kind === 'aid' ? G.onAid?.(o) : G.onStand?.(o) });
}
spots.push({ x: 936, z: 102.2, y: BASE, r: 2.4, label: 'Snack bar', on: () => !G.testing && !SP.on && !J.on && !HP.out, go: () => G.onStand?.({ id: 'snack', kind: 'snack' }) });
export const nearest = (L, p = G.p) => L.reduce((a, o) => Math.hypot(o.x - p.x, o.z - p.z) < Math.hypot(a.x - p.x, a.z - p.z) ? o : a);
export const visit = o => { if (G.mode === 'roll') wear(null); teleport(o.fx, o.fz, o.yaw + PI, o.y); };

/* ---------- every tick ---------- */
export function hold() { if (!(HP.out > 0)) return; I.x = I.y = 0; I.b = {}; I.hit = {}; }
export function foodTick(dt) {
  HP.calm += dt; if (G.pep > 0) { G.pep -= dt; if (G.pep <= 0) { G.pep = 0; G.say('The pep has worn off.'); } }
  if (HP.out > 0) {
    HP.out -= dt; if (HP.out < 1.7 && !HP.moved) { HP.moved = true; if (J.on) quitJob(); if (RX.on) stopRace(); const o = nearest(POSTS); wear(null); visit(o); save.opt.hp = 60; G.dirty = true; G.say('You passed out, and came round at the first aid post. Have something to eat.'); } return;
  }
  const v = hp(); if (HP.calm > 8 && v < 40) save.opt.hp = Math.min(40, v + 1.4 * dt); // you recover a little by yourself; food or first aid does the rest
  if (v < 35 && HP.calm > 3.5 && G.mode === 'foot' && G.t - HP.told > 75) { HP.told = G.t; G.say(best() ? 'You’re hurt. Tap Heal.' : 'You’re hurt. Find some food or first aid: they’re marked on the map.'); }
  const e = HP.eat; if (e) { e.t += dt; const n = Math.floor(e.t / .55); if (n > e.n) { e.n = n; G.sfx(FOOD[e.id][5] === 'cup' ? 'sip' : e.id === 'aid' ? 'clicker' : 'munch'); } if (e.t >= e.len) { HP.eat = null; for (const k in hand) hand[k].visible = false; swallow(e.id); } }
}
const FAR = 330; extra.push((dt, eye) => {
  for (const o of STANDS) o.m.visible = Math.hypot(o.x - eye.x, o.z - eye.z) < FAR; for (const o of POSTS) o.m.visible = Math.hypot(o.x - eye.x, o.z - eye.z) < FAR; HP.flash = Math.max(0, HP.flash - dt * 1.5); HP.glow = Math.max(0, HP.glow - dt * .9);
  const e = HP.eat; if (!e || !['foot', 'roll'].includes(G.mode)) { if (e && !dt) return; if (e) for (const k in hand) hand[k].visible = false; return; } const k = sstep(0, .3, e.t) * (1 - sstep(e.len - .25, e.len, e.t)), a = fig.arm[1], q = sin(e.t * PI * 2 / .55) * .1, aid = e.id === 'aid'; hand[FOOD[e.id][5]].visible = true;
  a.rotation.x = lerp(a.rotation.x, aid ? -.7 : -1.35 + q, k); a.rotation.z = lerp(a.rotation.z, .42, k); a.e.rotation.x = lerp(a.e.rotation.x, aid ? -1 : -1.75 - q, k);
});
