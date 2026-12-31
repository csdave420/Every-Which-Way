// Your overall stats: stamina, muscle and fat change with what you eat and do; respect and style come from what you've done and own.
import { clamp } from './core.js';
import * as SK from './skills.js';
import { G, fig, save, roll } from './play.js';
import { PAINT, RIDES, HOMES, colour } from './jobs.js';
import { S as SM } from './swim.js';
const START = { sta: 5, mus: 5, fat: 17 }, NAME = { sta: 'Stamina', mus: 'Muscle', fat: 'Fat' };
export const fit = k => { const v = +save.opt.fit?.[k]; return Number.isFinite(v) ? clamp(v, 0, 100) : START[k]; };
export function shape(k, d) { // muscle and stamina are harder to gain the more you have
  if (!d) return; const was = fit(k), up = d > 0 && k !== 'fat', v = clamp(was + (up ? d * (SK.PACE[save.opt.pace] ?? 1) * (1 - was / 110) : d), 0, 100); save.opt.fit = { ...START, ...save.opt.fit, [k]: v };
  if (Math.floor(v / 5) !== Math.floor(was / 5) && G.mode !== 'title') { G.dirty = true; G.pop?.(`${NAME[k]} ${v > was ? 'up' : 'down'}`, `${Math.round(v > was ? Math.floor(v / 5) * 5 : Math.ceil(v / 5) * 5)}%`); }
}
const sum = o => Object.values(o ?? {}).reduce((a, n) => a + (+n || 0), 0);
export function respect() { // from licences, jobs, skill points, wins, records and treasure
  const t = save.stat, jobs = sum(save.jobs), lic = Object.values(save.lic).filter(Boolean).length, pts = Object.keys(SK.TREES).reduce((a, s) => a + SK.earned(s), 0), wins = (t.wins ?? 0) + (t.raceWins ?? 0) + (t.aces ?? 0) + (t.homers ?? 0) * .3 + (t.goals ?? 0) * .3 + (t.tds ?? 0) * .5 + (t.hunts ?? 0), recs = Object.keys(save.best).length, loot = Object.keys(save.loot).length;
  return 100 * (1 - Math.exp(-(jobs * 1.5 + lic * 4 + pts + wins + recs * 1.2 + loot * 3) / 150));
}
export function style() { // clothes, colours, prizes, vehicles and homes
  let n = 0; for (const k in PAINT) if (colour(k) !== PAINT[k][2]) n += 6; for (const k in RIDES) if (save.own[k]) n += 11; for (const [k, v] of [['hut', 8], ['cabin', 13], ['pent', 24]]) if (HOMES[k] && save.own[k]) n += v; for (const [k, v] of [['cap', 5], ['balloon', 5], ['teddy', 8]]) if (save.own['pz_' + k] && save.opt['wear_' + k] !== false) n += v; return clamp(n, 0, 100);
}
export const RANK = p => p < 6 ? 'Newcomer' : p < 20 ? 'Familiar face' : p < 40 ? 'Local' : p < 60 ? 'Well known' : p < 80 ? 'Big name' : 'Island legend';
G.onRestart = (was => () => { save.opt.fit = { ...START }; was?.(); })(G.onRestart);

let px = 0, pz = 0, py = 0, up = 0, slow = 9; const PEDAL = { bike: 1, bmx: 1, skate: .7, quad: 1, inline: 1, ice: 1, ski: .35, board: .3 };
export function fitTick(dt) {
  const p = G.p, m = G.mode; let d = Math.hypot(p.x - px, p.z - pz), h = Math.max(0, p.y - py); px = p.x; pz = p.z; py = p.y; if (d > 1.2 || h > 1.2) d = h = 0; // a jump on the map isn't exercise
  const st = save.stat, add = (a, b, c, k, q) => { if (a) shape('sta', a); if (b) shape('mus', b); if (c) shape('fat', -c); if (k) st[k] = (st[k] ?? 0) + q; };
  if (m === 'foot' && G.ground && d) add(d > 4.6 * dt ? d * .011 : 0, 0, d * (d > 4.6 * dt ? .006 : .002), 'ran', d);
  else if (m === 'roll' && d) { const k = PEDAL[G.gear] ?? 0; add(d * .002 * k, 0, d * .0012 * k, 'rode', d); }
  else if (m === 'climb') add(h * .012, h * .05, h * .012, '', 0);
  else if (m === 'swim' && d) add(d * .012, d * .012, d * .007, 'swam', d);
  else if (m === 'dive' && d) add(d * .004, d * .004, d * .003, 'swam', d);
  else if (m === 'sport' && G.inp.b.sprint && Math.hypot(G.inp.x, G.inp.y) > .3) add(dt * .035, 0, dt * .02, '', 0);
  if ((slow += dt) < .5) return; slow = 0; const heavy = clamp((fit('fat') - 30) / 70);
  G.lungs = 1 + .5 * clamp((fit('sta') - 5) / 95); G.legs = 1 + .07 * clamp((fit('sta') - 5) / 95) - .12 * heavy; G.arms = 1 + .2 * clamp((fit('mus') - 5) / 95); G.pad = 1 - .25 * heavy; G.fame = 1 + .2 * respect() / 100; G.charm = 1 + .4 * style() / 100;
  const f = fit('fat') / 100, u = fit('mus') / 100; fig.belly.visible = f > .2; fig.belly.scale.set(.8 + f * .42, .85 + f * .25, .62 + f * .78); for (const a of fig.arm) a.scale.set(1 + u * .5, 1, 1 + u * .5); fig.chest.visible = u > .15; fig.chest.scale.set(.96 + u * .16, 1, .9 + u * .3);
}
