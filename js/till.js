// The cards for buying: an ability you don't have yet, a store's shelves, and starting over when the game changed.
import { open, close, ICON, theory, passport } from './ui.js';
import { G, NEED, save } from './play.js';
import { cash } from './jobs.js';
import { LIC } from './tests.js';
import { ABLE, tiers, price, got, owned, locked, using, pick, purchase, stats, grant, wipe, progress } from './own.js';
import { STORE, goStore } from './store.js';
const LV = ['Basic', 'Better', 'Best'], ic = id => ICON[id] ?? ICON.fair;
G.tag = id => `${ABLE[id][0]}, ${cash(price(id))}`;
const licence = id => { const n = NEED[id] ?? (LIC[id] ? id : null); return n && LIC[n] && !save.lic[n] ? n : null; };
const bars = (id, t) => stats(id, t).map(([n, q, w]) => `<div><span>${n}</span><div class="mt"><i style="width:${Math.round(q * 100)}%"></i></div>${w ? `<em>${w}</em>` : ''}</div>`).join('');
function after(id, t) { // what to do with what you just bought
  const n = ABLE[id][3][t - 1][0], l = licence(id); close(); G.big(n, l ? 'It’s yours. Now pass the licence test.' : id === 'climb' ? 'Push into any wall to climb it.' : id === 'swim' ? 'Any water is yours now.' : 'It’s yours.'); G.sfx('win'); if (l) setTimeout(() => { if (G.mode === 'foot' && !G.paused) theory(l); }, 2300);
}
const short = p => `You have ${cash(save.money)}, so you need ${cash(p - save.money)} more. The Work button has jobs you can do on foot.`;
G.onNeed = id => {
  const [name, text, st, M] = ABLE[id], p = price(id), can = save.money >= p, S = STORE[st], b = open(name, `<div class="card">${ic(id)}<div><b>${M[0][0]}, ${cash(p)}</b>${text}.${licence(id) ? ' You’ll need to pass a licence test too.' : ''}</div></div><p>${can ? `You have ${cash(save.money)}. Buy it once and it’s yours for good.` : short(p)}${tiers(id) > 1 ? ` ${S.name} sells better ones.` : ''}</p><div class="acts">${can ? `<button class="btn" data-buy="1">Buy it, ${cash(p)}</button>` : '<button class="btn" data-work="1">Find a job</button>'}<button class="btn quiet" data-store="1">Go to ${S.name}</button></div>`);
  b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.buy && purchase(id)) after(id, 1); if (d.work) { close(); G.onWork?.(); } if (d.store) { close(); goStore(st); } };
};
G.onStore = (st, at) => {
  const S = STORE[st], ids = S.items, id = at ?? ids.find(k => tiers(k) > 1 && locked(k)) ?? ids[0], many = ids.filter(k => tiers(k) > 1), one = ids.filter(k => tiers(k) === 1), [name, text, , M] = ABLE[id];
  const btn = t => { const p = price(id, t); return got(id, t) ? using(id) === t ? '<button class="btn quiet" disabled>In use</button>' : `<button class="btn quiet" data-use="${t}">Use this</button>` : `<button class="btn${save.money < p ? ' quiet' : ''}" data-buy="${t}">${cash(p)}</button>`; };
  const b = open(S.name, `<div class="purse"><b>${cash(save.money)}</b><div class="chips">${many.map(k => `<button data-k="${k}" class="${k === id ? 'on' : ''}">${ABLE[k][0]}</button>`).join('')}</div></div>${tiers(id) > 1 ? `<p style="margin:0 0 8px">${text}.${licence(id) ? ' Needs a licence.' : ''}</p><div class="mdls">${M.map(([n], i) => `<div class="mdl${got(id, i + 1) ? ' own' : ''}"><small>${LV[i]}</small><b>${n}</b>${bars(id, i + 1)}${btn(i + 1)}</div>`).join('')}</div>` : ''}<p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:8px 0 0"></p>${one.length ? `<h3 style="margin-top:4px">Also here</h3>${one.map(k => `<div class="row1">${ic(k)}<div><b>${ABLE[k][3][0][0]}</b><span>${ABLE[k][1]}${licence(k) ? '. Needs a licence' : ''}</span></div>${owned(k) ? '<button class="btn quiet" disabled>Yours</button>' : `<button class="btn${save.money < price(k) ? ' quiet' : ''}" data-one="${k}">${cash(price(k))}</button>`}</div>`).join('')}` : ''}`);
  b.classList.add('wide'); const no = p => { G.sfx('bad'); b.querySelector('#no').textContent = short(p); };
  b.onclick = e => { const d = e.target.closest('button')?.dataset; if (!d) return; if (d.k) return G.onStore(st, d.k); if (d.use) { pick(id, +d.use); G.sfx('pop'); return G.onStore(st, id); } if (d.buy) { const t = +d.buy, first = locked(id); if (!purchase(id, t)) return no(price(id, t)); if (first && licence(id)) return after(id, t); G.onStore(st, id); b.querySelector('#no').innerHTML = `<span style="color:var(--green)">${M[t - 1][0]} is yours, and you’re using it.</span>`; } if (d.one) { if (!purchase(d.one)) return no(price(d.one)); if (licence(d.one)) return after(d.one, 1); G.onStore(st, id); } };
};
/* rows for the Shop card */
export const shelf = () => { const L = Object.keys(ABLE).filter(locked).sort((a, b) => price(a) - price(b)); return `${L.length ? `<h3>Things you can’t do yet</h3>${L.map(k => `<div class="row1">${ic(k)}<div><b>${ABLE[k][0]}</b><span>${ABLE[k][1]}${licence(k) ? '. Needs a licence' : ''}</span></div><button class="btn${save.money < price(k) ? ' quiet' : ''}" data-need="${k}">${cash(price(k))}</button></div>`).join('')}` : ''}<h3>Stores with better models</h3>${Object.keys(STORE).map(k => `<div class="row1">${ic({ wheels: 'bike', motor: 'car', alpine: 'ski', marine: 'boat', hangar: 'plane', sports: 'soccer' }[k])}<div><b>${STORE[k].name}</b><span>${STORE[k].what}</span></div><button class="btn" data-shop="${k}">Go</button></div>`).join('')}`; };

/* a save from before abilities cost money: you choose what happens to it */
G.onEra = () => {
  const b = open('The game has changed', `<p style="margin-top:0">Everyone now starts with $0 and can only walk. You work, buy the basic version of each ability, and visit stores for better models.</p><div class="row1">${ICON.fair}<div><b>Start from nothing</b><span>$0, no rides, no licences, and every skill back to level 1. This can’t be undone.</span></div><button class="btn" data-new="1">Start over</button></div><div class="row1">${ICON.bike}<div><b>Keep what I’ve earned</b><span>Your ${cash(save.money)}, skills and licences stay. Everything you’ve used is yours, as the better model.</span></div><button class="btn" data-keep="1">Keep it</button></div>`, { close: false });
  b.onclick = e => { const el = e.target.closest('button'), d = el?.dataset; if (!d) return; if (d.keep) { grant(); close(); G.say('Everything you’ve used is yours. The stores sell the best models.'); } if (d.new) { if (d.new === '1') { d.new = '2'; el.textContent = 'Tap again'; return; } wipe(); close(); G.onFresh?.(); } };
};
export { locked, progress };
