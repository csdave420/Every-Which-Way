// Pass and play: two to four players take turns on one device. From the web game's social.js.
import { open, close, ICON } from './ui.js';
import * as SK from './skills.js';
import { G, save } from './play.js';
import { play as sport } from './park.js';
import { KINDS } from './fair.js';
import { SITES, jump, fit, cls, weigh } from './bungee.js';
import { SP } from './sport.js';
const LOWER = ['race_town', 'race_dash'], race = id => G.onRace(id);
const EV = { race_town: ['Town loop', 'bike', () => race('town')], race_dash: ['Park dash', 'climb', () => race('dash')], bung_gorge: ['Gorge bungee', 'bungee', () => { const s = SITES.gorge, kg = weigh(); jump(s, fit(s, cls(kg), kg, s.goal)); }], bumper: ['Bumper cars', 'fair', () => KINDS.bumper.start()], mole: ['Whack-a-mole', 'fair', () => KINDS.mole.start()], cans: ['Knock ’em down', 'fair', () => KINDS.cans.start()], threes: ['Three-pointers', 'hoops', () => sport('hoops', 1)], derby: ['Home run derby', 'baseball', () => sport('baseball', 1)], archpop: ['Balloon pop', 'archery', () => sport('archery', 3)] };
const ORDER = ['bung_gorge', 'bumper', 'mole', 'cans', 'threes', 'derby', 'archpop', 'race_town', 'race_dash'];
export const PY = { on: false, n: 2, names: ['Player 1', 'Player 2', 'Player 3', 'Player 4'], ev: 'bung_gorge', rounds: 1, res: [], t: 0, t0: 0, st: '', keep: null };
const unit = v => LOWER.includes(PY.ev) ? `${v.toFixed(1)} s` : `${v} ${v === 1 ? 'point' : 'points'}`;
export function set() {
  const b = open('Pass and play', `<p style="margin-top:0">Two to four players on this device. Take turns at the same event, and the best score wins.</p><h3>Players</h3><div class="chips">${[2, 3, 4].map(n => `<button data-n="${n}" class="${PY.n === n ? 'on' : ''}">${n} players</button>`).join('')}</div>${PY.names.slice(0, PY.n).map((s, i) => `<label class="nm"><span>Player ${i + 1}</span><input type="text" data-p="${i}" value="${s}"></label>`).join('')}<h3>Event</h3><div class="chips">${ORDER.map(k => `<button data-ev="${k}" class="${PY.ev === k ? 'on' : ''}">${EV[k][0]}</button>`).join('')}</div><h3>Rounds</h3><div class="chips">${[1, 2, 3].map(n => `<button data-r="${n}" class="${PY.rounds === n ? 'on' : ''}">${n}</button>`).join('')}</div><div class="acts"><button class="btn" data-start="1">Start</button></div>`);
  b.oninput = e => { PY.names[+e.target.dataset.p] = e.target.value || `Player ${+e.target.dataset.p + 1}`; };
  b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.n) { PY.n = +d.n; return set(); } if (d.ev) { PY.ev = d.ev; return set(); } if (d.r) { PY.rounds = +d.r; return set(); } if (d.start) { close(); startParty(); } };
}
const best = i => { const L = PY.res[i].filter(v => v >= 0); return L.length ? (LOWER.includes(PY.ev) ? Math.min(...L) : Math.max(...L)) : -1; };
const ranked = () => PY.names.slice(0, PY.n).map((n, i) => ({ n, i, v: best(i) })).sort((a, b) => a.v < 0 ? 1 : b.v < 0 ? -1 : (a.v - b.v) * (LOWER.includes(PY.ev) ? 1 : -1)), rows = () => ranked().map((q, i) => `<p style="font-size:18px">${q.v < 0 ? '–' : i + 1}.  <b>${q.n}</b>   ${q.v < 0 ? 'No score yet' : unit(q.v)}</p>`).join('');
const restore = () => { if (PY.keep) save.best[PY.ev] = PY.keep.v; };
function turn(again) {
  restore(); PY.st = 'card'; const i = PY.t % PY.n, r = Math.floor(PY.t / PY.n); if (r >= PY.rounds) return done(); const b = open(EV[PY.ev][0], `<div class="card">${ICON[EV[PY.ev][1]]}<div><b>${PY.names[i]}, you’re up</b>${PY.rounds > 1 ? `Round ${r + 1} of ${PY.rounds}. ` : ''}${again ? 'That turn didn’t count. Have another go, or skip it.' : 'Take the controls, then tap Start.'}</div></div>${PY.t ? rows() : ''}<div class="acts"><button class="btn" data-go="1">Start</button>${again ? '<button class="btn quiet" data-skip="1">Skip my turn</button>' : ''}<button class="btn quiet" data-x="1">Stop playing</button></div>`, { close: false });
  b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.x) { close(); return quit(); } if (d.skip) { PY.res[i].push(-1); PY.t++; return turn(); } if (d.go) { close(); PY.st = 'play'; PY.t0 = G.t; G.party = true; EV[PY.ev][2](); } };
}
const quit = () => { restore(); PY.on = false; G.party = false; };
function done() { const L = ranked(), tie = L[1].v >= 0 && L[0].v === L[1].v, b = open(L[0].v < 0 ? 'No winner' : tie ? 'It’s a tie!' : `${L[0].n} wins!`, `${rows()}<div class="acts"><button class="btn" data-a="1">Play again</button><button class="btn quiet" data-c="1">Change the event</button><button class="btn quiet" data-x="1">Done</button></div>`); G.sfx('win'); quit(); b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; close(); if (d.a) return startParty(); if (d.c) return set(); }; }
export function startParty() { Object.assign(PY, { on: true, t: 0, res: Array.from({ length: PY.n }, () => []), keep: { v: save.best[PY.ev] } }); turn(); }
let wait = 0;
G.scored = (k, v) => { if (!PY.on || PY.st !== 'play' || k !== PY.ev) return; PY.st = 'got'; PY.res[PY.t % PY.n].push(v); PY.t++; wait = 2.6; };
export function partyTick(dt) { // the next player's card, once the last one's result has been seen
  if (!PY.on) return; if (PY.st === 'got' && (wait -= dt) < 0 && !G.paused && !SP.on && !G.busy()) turn(); if (PY.st === 'play' && G.t - PY.t0 > 3 && !G.paused && !SP.on && !G.busy() && G.mode === 'foot') turn(true);
}
