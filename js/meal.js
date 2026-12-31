// The cards for food stands, first aid and your overall stats, and the health bar.
import { open, close, ICON } from './ui.js';
import { G, save } from './play.js';
import { cash, startJob, JOBS, wage } from './jobs.js';
import { FOOD, KIND, HP, hp, bag, held, count, ROOM, says, eat, heal, patch } from './food.js';
import { fit, respect, style, RANK } from './fit.js';
import * as SK from './skills.js';
const $ = q => document.querySelector(q), pct = v => Math.round(v);
const strip = () => `<div class="hbar"><b>Health</b><div class="mt"><i style="width:${pct(hp())}%"></i></div><span>${pct(hp())}</span></div>`;
const carry = () => { const n = count(); return `Your bag: ${n} of ${ROOM}`; };
export const bagRows = () => held().map(k => `<div class="row1">${ICON[k === 'aid' ? 'aid' : 'food']}<div><b>${FOOD[k][0]}${bag()[k] > 1 ? ` ×${bag()[k]}` : ''}</b><span>${says(k)}</span></div><button class="btn" data-eat="${k}">${k === 'aid' ? 'Use' : FOOD[k][5] === 'cup' ? 'Drink' : 'Eat'}</button></div>`).join('') || '<p>Nothing yet. Hot dog carts and food stands are marked on the map.</p>';
G.onStand = o => {
  const K = KIND[o.kind], work = o.id === 'town', b = open(K.name, `${strip()}<p style="margin:10px 0 2px">You have <b id="cash">${cash(save.money)}</b>. <span id="bagN">${carry()}</span>.</p>${K.menu.map(k => { const [n, p] = FOOD[k]; return `<div class="row1">${ICON.food}<div><b>${n}, ${cash(p)}</b><span>${says(k)}</span></div><div class="two"><button class="btn" data-now="${k}">${FOOD[k][5] === 'cup' ? 'Drink' : 'Eat'}</button><button class="btn quiet" data-go="${k}">To go</button></div></div>`; }).join('')}<p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:8px 0 0"></p>${work ? `<div class="row1">${ICON.fair}<div><b>Work here, ${cash(wage('dogs'))}</b><span>${JOBS.dogs.text}</span></div><button class="btn" data-work="1">Start</button></div>` : ''}`);
  const no = t => { G.sfx('bad'); $('#no').textContent = t; }; b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.work) { close(); return startJob('dogs'); } const k = d.now ?? d.go; if (!k) return; const p = FOOD[k][1]; if (save.money < p) return no(`That’s ${cash(p)}, and you have ${cash(save.money)}. The Work button has jobs.`); if (d.go && count() >= ROOM) return no('Your bag is full. Eat something first.');
    G.pay(-p); G.sfx('till'); if (d.now) { close(); eat(k); return; } bag()[k] = (bag()[k] ?? 0) + 1; G.dirty = true; $('#cash').textContent = cash(save.money); $('#bagN').textContent = carry(); $('#no').textContent = ''; e.target.closest('button').textContent = `To go ×${bag()[k]}`; };
};
G.onAid = () => {
  const p = FOOD.aid[1], b = open('First aid', `${strip()}<div class="row1">${ICON.aid}<div><b>Get patched up</b><span>Free. Back to full health.</span></div><button class="btn" data-fix="1">Heal me</button></div><div class="row1">${ICON.aid}<div><b>First aid kit, ${cash(p)}</b><span>${says('aid')}. Use it anywhere.</span><span id="bagN">${carry()}</span></div><button class="btn quiet" data-go="aid">To go</button></div><p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:8px 0 0"></p><p style="margin:0">Falls, crashes and traffic hurt. Food brings your health back, and coffee, lemonade and hot chocolate give you more climbing stamina for a while.</p>`);
  b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.fix) { close(); return patch(); } if (d.go) { if (save.money < p || count() >= ROOM) { G.sfx('bad'); $('#no').textContent = save.money < p ? `You need ${cash(p)}, and you have ${cash(save.money)}.` : 'Your bag is full.'; return; } G.pay(-p); G.sfx('till'); bag().aid = (bag().aid ?? 0) + 1; G.dirty = true; $('#bagN').textContent = carry(); $('#no').textContent = ''; } };
};
const km = m => m >= 1000 ? `${(m / 1000).toFixed(1)} km` : `${Math.round(m ?? 0)} m`;
export function statsPanel() {
  const t = save.stat, r = respect(), rows = [['Health', hp(), 'Food and first aid bring it back.', 'red'], ['Respect', r, `${RANK(r)}. Licences, jobs, wins and records raise it, and every job pays more.`, ''], ['Stamina', fit('sta'), 'Sprint, ride and swim to raise it. You sprint, climb and swim for longer.', ''], ['Muscle', fit('mus'), 'Climb and swim to raise it. You climb faster.', ''], ['Fat', fit('fat'), 'Rich food adds it and exercise burns it. You run slower, but falls hurt less.', ''], ['Style', style(), 'New colours, prizes, vehicles and homes raise it. You earn bigger tips.', '']];
  const jobs = Object.values(save.jobs).reduce((a, n) => a + n, 0), lic = Object.values(save.lic).filter(Boolean).length, lv = Object.keys(SK.TREES).reduce((a, s) => a + SK.earned(s), 0), T = [['Money', cash(save.money)], ['Jobs done', jobs], ['Licences', lic], ['Skill points earned', lv], ['Travelled on foot', km(t.ran ?? 0)], ['Ridden and skated', km(t.rode ?? 0)], ['Swum', km(t.swam ?? 0)], ['Climbed', km(t.climb ?? 0)], ['Jumps', t.jumps ?? 0], ['Meals eaten', t.ate ?? 0], ['Times passed out', t.faints ?? 0], ['Treasure chests', Object.keys(save.loot).length]];
  const b = open('Stats', `<div class="stats">${rows.map(([n, v, s, c]) => `<div><b>${n}</b><div class="mt ${c}" role="img" aria-label="${n} ${pct(v)} percent"><i style="width:${pct(v)}%"></i></div><em>${pct(v)}</em><span>${s}</span></div>`).join('')}</div><h3>So far</h3><div class="sofar">${T.map(([n, v]) => `<div><span>${n}</span><b>${v}</b></div>`).join('')}</div><button class="btn quiet" data-p="1" style="margin-top:14px">Open the passport</button>`);
  b.onclick = e => { if (e.target.closest('button')?.dataset.p) G.onPassport?.(); };
}
G.onStats = statsPanel; G.bagRows = bagRows; G.onHeal = heal;

/* ---------- the health bar, and how it looks to be hurt ---------- */
const bar = $('#hp'), fill = bar.querySelector('i'), ouch = $('#ouch'), dark = $('#faint'), work = $('#bWork'); let was = -1;
G.onHud = () => {
  const v = hp(), m = G.mode; work.classList.toggle('nudge', !Object.values(save.jobs).some(Boolean)); bar.hidden = v > 99.4 && !['foot', 'climb', 'tumble', 'roll'].includes(m) || m === 'sport' || m === 'title'; const w = Math.round(v * 2) / 2; if (w !== was) { was = w; fill.style.width = w + '%'; bar.setAttribute('aria-label', `Health ${Math.round(v)} percent`); } bar.className = v < 25 ? 'low' : HP.glow > 0 ? 'glow' : '';
  ouch.style.opacity = Math.max(HP.flash, v < 25 && m !== 'title' ? .28 + .12 * Math.sin(performance.now() / 260) : 0).toFixed(2); dark.style.opacity = (HP.out > 0 ? HP.out > 1.7 ? Math.min(1, (3.4 - HP.out) / 1.1) : Math.min(1, HP.out / .9) : 0).toFixed(2);
};
