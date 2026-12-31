// Two-minute trick runs: a score to beat, letters to collect, crates to smash, a hidden wheel, named gaps and cash.
import { THREE, Builder, PAL, mat, clamp } from './core.js';
import * as W from './world.js';
import { G, scene, save, roll, spots, CB, RUSH, multi, wear, teleport, puff, tricking } from './play.js';
import { extra } from './sky.js';
import { hook } from './skills.js';
import { J } from './jobs.js';
import { T } from './tests.js';
import { SP } from './sport.js';
import { spot } from './yard.js';
const { DIRT } = W, { sin, cos, hypot } = Math, P = G.p, d = (x, h, dz = 0) => [x, W.heightAt(x, DIRT.z + dz) + h, DIRT.z + dz];
export const PARKS = {
  yard: { name: 'The Yard', gear: ['skate', 'bmx'], start: [...spot(-44, 20), 2.3], marks: [10000, 35000, 100000], combo: 10000, grind: 60,
    word: [spot(-27, -8.1, 4.2), spot(0, -34, 5.6), spot(33, -15, 3.2), spot(4, 0, 3.4), spot(51.5, 0, 5)], crates: [spot(-42, -8), spot(26, 6), spot(40, 22), spot(12, 23), spot(-34, 22)], wheel: spot(18, 4, 5.6), cash: [spot(-14, 15, 1.4), spot(20, 17, 1.6), spot(-6, 22, 1.4), spot(38, 4, 1.4), spot(-35, 13, 1.4), spot(-13, -23.4, 4), spot(0, 34, 5.4), spot(-51.5, 0, 5)],
    gaps: [['Delivery gap', spot(-18, -23.4), 3.4, spot(-5.4, -23.4), 5, 600], ['Spine transfer', spot(-27, -10.5), 8, spot(-27, -5.5), 8, 500, 1.6], ['Down the ten', spot(28, -15), 5, spot(38, -15), 5, 700], ['Over the box', spot(4, -8), 4.8, spot(4, 8), 4.8, 800]] },
  dirt: { name: 'Dirt jumps', gear: ['bmx'], start: [...d(-120, 0), Math.PI / 2], marks: [8000, 25000, 70000], combo: 8000, grind: 0,
    word: [d(-82, 5.2), d(-44, 5.6), d(-3, 6), d(36, 6.2), d(62, 1.4, 3)], crates: [d(-100, 0, 3), d(-62, 0, -3), d(-24, 0, 3), d(16, 0, -3), d(56, 0, 3)], wheel: d(-84, 1.6, -5.4), cash: [d(-86, 4.4, 1), d(-66, 1), d(-46, 4.8, -1), d(-27, 1), d(-6, 5.2, 1), d(14, 1), d(34, 5.4, -1), d(56, 1)],
    gaps: [['First set', d(-91, 0), 4.5, d(-78, 0), 5, 400], ['Second set', d(-51, 0), 4.5, d(-38, 0), 5, 450], ['Third set', d(-11, 0), 4.5, d(3, 0), 5, 500], ['Big set', d(29, 0), 4.5, d(44, 0), 5, 600]] }
};
const WORD = 'TRICK', LEN = 120; export const RN = { on: null, t: 0, score: 0, st: '', best: 0, letters: [], crates: 0, wheel: false, gaps: [], cash: 0, bails: 0, specials: 0, grind: 0, big: 0, left: '', flash: 0, gap: '' };
export const GOALS = k => { const p = PARKS[k], n = v => v.toLocaleString('en-CA'); return [['high', `High score: ${n(p.marks[0])}`, 40], ['pro', `Pro score: ${n(p.marks[1])}`, 90], ['sick', `Sick score: ${n(p.marks[2])}`, 200], ['word', `Collect T-R-I-C-K`, 50], ['crates', 'Smash 5 crates', 40], ['wheel', 'Find the golden wheel', 70], ['combo', `A ${n(p.combo)} point combo`, 80], ['gap', `Land the “${p.gaps.at(-1)[0]}” gap`, 50], p.grind ? ['grind', `Grind ${p.grind} m in one run`, 50] : ['clean', 'A full run without a bail', 60], ['special', 'Land a special', 60]]; };
const key = (k, g) => `run_${k}_${g}`; export const done = (k, g) => !!save.stat[key(k, g)]; export const tally = k => GOALS(k).filter(([g]) => done(k, g)).length;
hook.lend = (s, id) => !!RN.on && s === RN.q && /^(jump|back|front|grind|grab|flip|loop)$/.test(id); // the basics are on loan during a run
/* ---------- things to collect ---------- */
const letter = c => { const cv = document.createElement('canvas'); cv.width = cv.height = 128; const x = cv.getContext('2d'); x.font = '900 118px Overpass, "Arial Black", Arial, sans-serif'; x.textAlign = 'center'; x.textBaseline = 'middle'; x.lineWidth = 18; x.lineJoin = 'round'; x.strokeStyle = '#2a1e3d'; x.strokeText(c, 64, 72); x.fillStyle = '#f7bd3f'; x.fillText(c, 64, 72); const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(cv), depthWrite: false })); s.scale.setScalar(1.7); return s; };
const letters = [...WORD].map(letter), crateG = new Builder().box(0xc99160, 0, .55, 0, 1.1, 1.1, 1.1).box(0x8a5f38, 0, 1, 0, 1.15, .17, 1.15).box(0x8a5f38, 0, .1, 0, 1.15, .17, 1.15).build(), crates = Array.from({ length: 5 }, () => { const m = new THREE.Mesh(crateG, mat); m.castShadow = true; return m; }), wheel = new Builder().cyl(PAL.mustard, 0, 0, 0, .55, .3, 0, 0, Math.PI / 2, 18).cyl(PAL.cream, 0, 0, 0, .22, .34, 0, 0, Math.PI / 2, 12).mesh(), bill = new Builder().box(0x46a96a, 0, 0, 0, .9, .5, .06).box(PAL.cream, 0, 0, .035, .3, .3, .01).box(PAL.cream, 0, 0, -.035, .3, .3, .01).build(), bills = Array.from({ length: 8 }, () => new THREE.Mesh(bill, mat));
const all = [...letters, ...crates, wheel, ...bills]; for (const m of all) { m.visible = false; scene.add(m); }
const setOut = k => { const p = PARKS[k]; letters.forEach((m, i) => { m.position.set(...p.word[i]); m.visible = true; }); crates.forEach((m, i) => { m.position.set(...p.crates[i]); m.visible = true; }); wheel.position.set(...p.wheel); wheel.visible = !done(k, 'wheel'); bills.forEach((m, i) => { m.position.set(...p.cash[i]); m.visible = true; }); }, clear = () => { for (const m of all) m.visible = false; };
/* ---------- a run ---------- */
export function start(k, q) {
  const p = PARKS[k]; q = q ?? (p.gear.includes(G.gear) ? G.gear : p.gear.find(g => !G.locked?.(g)) ?? p.gear[0]); if (G.locked?.(q)) return G.onNeed(q); if (J.on || T.on) return G.say('Finish what you’re doing first.');
  teleport(p.start[0], p.start[2], p.start[3], p.start[1]); save.opt.trick = true; wear(q); roll.v = 0; RUSH.v = RUSH.full = 0; CB.list = []; CB.pts = 0; Object.assign(RN, { on: k, q, t: LEN, score: 0, st: 'go', letters: [], crates: 0, wheel: false, gaps: [], cash: 0, bails: 0, specials: 0, grind: 0, big: 0, won: [], over: 0, from: null }); G.running = true; setOut(k); G.say('Two minutes. Link tricks before you land, and use a manual to keep a combo going.'); G.sfx('whistle');
}
export function stop(why) { if (!RN.on) return; RN.on = null; G.running = false; clear(); if (why) G.say(why); }
const win = (g, extra) => { const k = RN.on; if (done(k, g) || !GOALS(k).some(x => x[0] === g)) return; const [, name, pay] = GOALS(k).find(x => x[0] === g); RN.won.push([g, name, pay]); save.stat[key(k, g)] = 1; G.pay(pay); G.big('Goal!', `${name}. $${pay}${extra ?? ''}`); G.sfx('win'); if (tally(k) === GOALS(k).length) { G.pay(400); setTimeout(() => G.big(`${PARKS[k].name} complete`, 'Every goal done. $400 and a lot of respect.'), 1800); } G.dirty = true; };
function finish() { const k = RN.on, key = `run_${k}`, best = save.best[key] ?? 0, s = RN.score, r = { ...RN, k, new: s > best, best: Math.max(best, s) }; if (s > best) save.best[key] = s; G.scored?.(key, s); save.stat.runs = (save.stat.runs ?? 0) + 1; G.dirty = true; stop(); G.sfx('whistle'); G.onRunEnd?.(r); }
G.onCombo = (was => n => { was?.(n); if (!RN.on) return; RN.score += n; RN.big = Math.max(RN.big, n); RN.last = n; RN.flash = 2; const p = PARKS[RN.on]; ['high', 'pro', 'sick'].forEach((g, i) => { if (RN.score >= p.marks[i]) win(g); }); if (n >= p.combo) win('combo'); })(G.onCombo);
G.onBail = (was => () => { was?.(); if (RN.on) RN.bails++; })(G.onBail); G.onSpecial = (was => n => { was?.(n); if (RN.on) RN.spd = n; })(G.onSpecial); G.onGrind = (was => m => { was?.(m); if (RN.on && (RN.grind += m) >= PARKS[RN.on].grind && PARKS[RN.on].grind) win('grind'); })(G.onGrind);
G.onTrick = (was => (name, pts) => { was?.(name, pts); if (RN.on && RN.spd === name) { RN.spd = null; win('special'); } })(G.onTrick); G.onTeleport = (was => () => { was(); if (RN.on && RN.t < LEN - .5) stop('Run over.'); })(G.onTeleport);
const near = ([x, y, z], r, h = 2.2) => hypot(P.x - x, P.z - z) < r && Math.abs(P.y + .8 - y) < h; let last = null;
export function runTick(dt) {
  // named gaps count any time you're in trick mode, run or no run
  if (G.mode !== 'roll') { for (const k in PARKS) for (const g of PARKS[k].gaps) g.up = false; } else if (tricking()) for (const k in PARKS) { if (hypot(P.x - PARKS[k].start[0], P.z - PARKS[k].start[2]) > 260) continue; for (const g of PARKS[k].gaps) { const [name, a, ra, b, rb, pts, tall] = g; if (roll.air && !g.up && roll.airT < .25 && hypot(P.x - a[0], P.z - a[2]) < ra) { g.up = true; g.far = false; g.top = P.y; } if (g.up) { g.top = Math.max(g.top, P.y); if (hypot(P.x - b[0], P.z - b[2]) < rb) g.far = true; if (!roll.air) { g.up = false; if (g.far && hypot(P.x - a[0], P.z - a[2]) > 3 && (!tall || g.top - a[1] > tall)) { G.addTrick(name, pts); G.sfx('chime'); if (RN.on === k) { RN.gap = name; if (g === PARKS[k].gaps.at(-1)) win('gap'); } } } } } }
  if (!RN.on) return; const p = PARKS[RN.on]; RN.flash = Math.max(0, RN.flash - dt);
  if (!['roll', 'tumble'].includes(G.mode)) { if ((RN.off = (RN.off ?? 0) + dt) > .5) stop('Run over.'); return; } RN.off = 0; if (hypot(P.x - p.start[0], P.z - p.start[2]) > (RN.on === 'dirt' ? 240 : 150)) return stop('You left the park, so the run’s over.');
  const was = RN.t; RN.t = Math.max(0, RN.t - dt); if (was > 10 && RN.t <= 10) { G.say('Ten seconds!'); G.sfx('bad'); }
  letters.forEach((m, i) => { if (m.visible && near(p.word[i], 2)) { m.visible = false; RN.letters.push(i); RUSH.v = Math.min(.95, RUSH.v + .1); G.sfx('chime'); G.say([...WORD].map((c, j) => RN.letters.includes(j) ? c : '·').join(' ')); if (RN.letters.length === 5) win('word'); } });
  crates.forEach((m, i) => { if (m.visible && hypot(P.x - p.crates[i][0], P.z - p.crates[i][2]) < 1.5 && Math.abs(P.y - p.crates[i][1]) < 1.6) { m.visible = false; RN.crates++; puff(m.position.x, m.position.y + .5, m.position.z, 16, 4, .4, 0xc99160); G.sfx('crash'); RN.score += 250; if (RN.crates < 5) G.say(`Crate ${RN.crates} of 5`); else win('crates'); } });
  if (wheel.visible && near(p.wheel, 2)) { wheel.visible = false; RN.wheel = true; G.sfx('win'); win('wheel'); } bills.forEach((m, i) => { if (m.visible && near(p.cash[i], 1.9)) { m.visible = false; const n = save.stat.runs > 12 ? 2 : 4; RN.cash += n; G.pay(n); G.sfx('coin'); } });
  if (RN.t <= 0) { RN.over += dt; if (!CB.list.length && !roll.air && !roll.grind && !roll.bal || RN.over > 14 || G.mode === 'tumble') { if (!RN.bails) win('clean'); finish(); } } // you may finish the combo you're on
}
for (const k in PARKS) { const p = PARKS[k]; spots.push({ x: p.start[0], z: p.start[2], y: p.start[1], r: 5, label: `${p.name}: trick runs`, on: () => !G.testing && !SP.on && !RN.on && !J.on, go: () => G.onRuns?.(k) }); }
extra.push((dt, eye) => { if (!RN.on) return; const t = G.t; letters.forEach((m, i) => { m.position.y = PARKS[RN.on].word[i][1] + sin(t * 2 + i) * .15; }); wheel.rotation.y = t * 2; bills.forEach((m, i) => { m.rotation.y = t * 2.4 + i; }); });
export const status = () => RN.on ? { t: RN.t, score: RN.score, name: PARKS[RN.on].name, word: [...WORD].map((c, j) => RN.letters.includes(j) ? c : '·').join('') } : null;
