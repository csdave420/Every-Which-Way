// Work and money: jobs that use the licences and skills you have, and a shop to spend it in.
import { THREE, Builder, PAL, mat, sign, clamp, wrap } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { save, gain } from './skills.js';
import { G, scene, fig, bike, vehicles, first, put, reset, addV, board, exit, wear, teleport, train, putTrain, people, NEED } from './play.js';
import { equip } from './sky.js';
import { PIER, FISH, deepAt } from './water.js';
import { T, markSteps } from './tests.js';
const { BASE, SEA, groundAt, heightAt } = W, R = Math.random, pick = a => a[Math.floor(R() * a.length)], some = (a, n) => a.slice().sort(() => R() - .5).slice(0, n);

/* ---------- money ---------- */
export const cash = n => `${n < 0 ? '-' : ''}$${Math.abs(Math.round(n)).toLocaleString('en')}`;
export function pay(n) { save.money = Math.max(0, Math.round(save.money + n)); save.moneyAt = Date.now(); G.dirty = true; }
G.pay = pay;
const price = f => Math.max(2, Math.round(4 * Math.pow(f.kg, .75) * (FISH[f.id][6] < 1 ? 2.2 : 1)));
G.sellText = f => T.on ? 'Keep it' : f.cm < f.min ? 'Keep it anyway' : `Keep and sell, ${cash(price(f))}`;
G.onSell = f => { pay(price(f)); G.sfx('coin'); G.say(`Sold for ${cash(price(f))}.`); };

/* ---------- places jobs go ---------- */
const STOPS = [[-82.5, -30, 'Mill Street'], [-30, -82.5, 'North Row'], [30, -77.5, 'Mint Lane'], [77.5, 30, 'the skate park'], [-2.5, 52, 'the Licence Centre'], [-120, 82.5, 'South Walk'], [120, -82.5, 'East Side'], [-77.5, -120, 'Old Town'], [82.5, 120, 'Yard Corner'], [2.5, -120, 'North Gate']];
const onRing = (x, z, name) => { const p = W.ring.at(W.ring.nearest(x, z).s); return [p.x - p.tz * 2.6, p.z + p.tx * 2.6, name]; };
const FAR = [onRing(310, 960, 'the Harbour'), [-815, 77.5, 'the Airfield'], [757, -612, 'Frozen Lake'], [994, 332, 'Balloon Meadow'], onRing(-60, 965, 'the Promenade'), [157.5, 205, 'Town Central']];
const DOORS = []; for (const [bi, bj, n] of [[0, 0, 'Mill Street'], [1, 0, 'North Row'], [2, 0, 'Mint Lane'], [3, 0, 'East Side'], [0, 1, 'Market Row'], [3, 1, 'Coin Street'], [0, 2, 'West Side'], [3, 2, 'Yard Road'], [0, 3, 'South Walk'], [1, 3, 'Station Street'], [2, 3, 'Rail View']]) for (const s of [-1, 1]) DOORS.push([-120 + bi * 80 + s * 31.5, -120 + bj * 80 + 12 * s, `${3 + (bi * 7 + bj * 5 + s) % 28} ${n}`]);
const go = ([x, z, name], say, r, extra) => ({ t: 'stop', x, z, yaw: 0, r, say: say.replace('%', name), name, ...extra }), ring = (x, y, z, yaw, r, say) => ({ t: 'ring', x, y, z, yaw, r, say });
const POTS = [[360, 1250], [250, 1300], [470, 1260], [180, 1240], [420, 1330], [120, 1320], [540, 1300]], CRATES = [[90, 1190], [205, 1192], [250, 1215], [400, 1185], [440, 1190], [35, 1200], [345, 1210]];

export const JOBS = {
  round: { name: 'Paper round', icon: 'round', skill: '', base: 24, speed: 4.4, text: 'On foot. Drop five newspapers at five doors in town.', start() { teleport(-31, 63, Math.PI); }, steps: () => some(DOORS, 5).map(d => go(d, 'Drop the paper at %', 3.4)) },
  courier: { name: 'Bike courier', icon: 'bike', skill: 'bike', base: 28, speed: 6, text: 'Five parcels to five doors around town.', start() { teleport(-31, 63, Math.PI); wear('bike'); }, steps: () => some(DOORS, 5).map(d => go(d, 'Deliver to %', 4)) },
  window: { name: 'Window cleaner', icon: 'climb', skill: 'climb', base: 34, speed: .75, text: 'Climb up and clean five dirty windows.', start() { teleport(-40, 56, Math.PI); }, steps: () => { const sky = (save.jobs.window ?? 0) >= 2; if (sky) teleport(W.TOWER.x, W.TOWER.z + 20, Math.PI); return (sky ? [[-49, 17], [-33, 25], [-46, 36], [-31, 44], [-41, 56]] : [[-56, 11.5], [-26, 13], [-50, 16.5], [-31, 17], [-23, 16]]).map(([x, y]) => ({ t: 'touch', x, y, z: sky ? W.TOWER.z + 13.05 : 47.15, r: 1.9, yaw: 0, dirt: true, say: 'Climb to the dirty window' })); }, bonus: () => (save.jobs.window ?? 0) >= 2 ? 1.8 : 1 },
  taxi: { name: 'Taxi driver', icon: 'car', need: 'car', veh: 'car', skill: 'car', base: 45, speed: 11.5, text: 'Three fares. Drive smoothly: every knock costs you.', at: [-2.5, 66, 0], steps: () => { const a = some([...STOPS, ...STOPS, ...FAR], 6).filter((p, i, L) => L.findIndex(q => q[2] === p[2]) === i), o = []; while (a.length < 6) { const p = pick(STOPS); if (!a.includes(p)) a.push(p); } for (let i = 0; i < 6; i++) o.push(go(a[i], i % 2 ? 'Drop off at %' : 'Pick up at %', 6, { fare: i % 2 ? 0 : 1 })); return o; } },
  medic: { name: 'Medical courier', icon: 'moto', need: 'moto', veh: 'moto', skill: 'moto', base: 48, speed: 17, text: 'Urgent. Collect the medicine and ride it across the island.', at: [77.5, 66, 0], steps: () => { const f = some(FAR.slice(0, 5), 2); return [go(pick(STOPS), 'Collect the medicine at %', 5), go(f[0], 'Rush it to %', 7), go(f[1], 'Now the next one: %', 7)]; } },
  haul: { name: 'Truck haulage', icon: 'truck', need: 'truck', veh: 'truck', skill: 'truck', base: 95, speed: 10, text: 'Two loads to opposite ends of the island.', at: [172, 77.5, -Math.PI / 2], steps: () => some(FAR.slice(0, 5), 2).map((f, i) => go(f, i ? 'Second load: deliver to %' : 'Deliver to %', 9)) },
  rail: { name: 'Train driver', icon: 'train', need: 'train', skill: 'train', base: 70, limit: 480, text: 'One full lap. You’re paid for passengers and tidy stops.', start() { putTrain(0); board(train); }, steps: () => [1, 2, 3, 0].map(i => ({ t: 'station', i, x: W.stations[i].x, z: W.stations[i].z, y: 12, say: `Stop at ${W.stations[i].name} and open the doors` })) },
  mail: { name: 'Air mail pilot', icon: 'plane', need: 'plane', veh: 'plane', skill: 'plane', base: 110, limit: 330, text: 'Drop mail over three places, then land back at the airfield.', at: [-900, 285, Math.PI], steps: () => [ring(750, 62, -760, 1.7, 26, 'Fly low over Frozen Lake'), ring(912, 62, 335, .1, 26, 'Drop over Balloon Meadow'), ring(300, 48, 1090, -1.2, 26, 'Drop over the Harbour'), { t: 'land', x: -900, z: 150, y: BASE, say: 'Land on the runway and stop' }] },
  pots: { name: 'Crab boat', icon: 'boat', need: 'boat', veh: 'boat', skill: 'boat', base: 58, speed: 8, text: 'Haul five crab pots, then bring the catch home.', at: [PIER.x + 21, 1152, 0, SEA], steps: () => [...some(POTS, 5).map(p => go([...p, 'the buoy'], 'Stop beside the buoy and haul the pot', 7, { y: SEA, pot: true, slow: 2 })), go([PIER.x + 12, 1150, 'the pier'], 'Bring the crabs back to %', 7, { y: SEA, slow: 2 })] },
  salvage: { name: 'Salvage diver', icon: 'dive', need: 'dive', skill: 'dive', base: 85, limit: 300, text: 'Four crates fell off a ship. Find them on the reef.', start() { teleport(PIER.x + 6, 1195, 0, PIER.y); equip('dive'); }, steps: () => some(CRATES, 4).map(([x, z]) => ({ t: 'touch', x, y: heightAt(x, z) + .7, z, r: 3, yaw: 0, crate: true, say: 'Dive down and grab the crate' })) },
  survey: { name: 'Seabed survey', icon: 'sub', need: 'sub', veh: 'sub', skill: 'sub', base: 130, limit: 330, text: 'Scan four points in the trench, then surface.', at: [PIER.x, 1212, .1, SEA - .55], steps: () => [...some([[320, -10, 1290], [230, -16, 1350], [400, -20, 1390], [180, -24, 1420], [480, -14, 1330], [330, -30, 1440]], 4).map(([x, y, z]) => ring(x, y, z, .4, 12, 'Scan inside the ring')), { t: 'stop', x: 360, z: 1290, y: SEA, yaw: 0, r: 10, slow: 1.5, up: true, say: 'Surface in the box and stop' }] }
};

/* ---------- running a job ---------- */
export const J = { on: null, i: 0, steps: [], t: 0, limit: 0, hits: 0, extra: 0, cool: 0 };
const dirt = new Builder().cyl(0x8a6b4d, 0, 0, 0, .95, .1, Math.PI / 2, 0, 0, 10).cyl(0x6d5238, .4, .35, .03, .4, .1, Math.PI / 2, 0, 0, 8).cyl(0x6d5238, -.45, -.3, .03, .33, .1, Math.PI / 2, 0, 0, 8).mesh(), crate = new Builder().box(0xc99160, 0, 0, 0, 1.4, 1.4, 1.4).box(0x8a5f38, 0, .55, 0, 1.46, .22, 1.46).box(0x8a5f38, 0, -.55, 0, 1.46, .22, 1.46).box(PAL.red, 0, 0, .72, .7, .16, .04).box(PAL.red, 0, 0, .72, .16, .7, .04).mesh(); dirt.visible = crate.visible = false; scene.add(dirt, crate);
const buoys = POTS.map(([x, z]) => { const m = new Builder().ball(PAL.red, 0, .2, 0, .6, .6, .6, 2).cyl(PAL.white, 0, .2, 0, .63, .24, 0, 0, 0, 12).rod(PAL.dark, 0, .7, 0, 0, 2, 0, .05).box(PAL.mustard, .28, 1.8, 0, .55, .36, .04).mesh(); m.position.set(x, SEA, z); scene.add(m); return m; });
const fare = { st: -1, x: 0, z: 0, y: BASE, yaw: 0, show: 1, hide: true }; people.push(fare);
const len = L => { let d = 0, p = G.p; for (const s of L) { if (s.x === undefined) continue; d += Math.hypot(s.x - p.x, s.z - p.z); p = s; } return d; };
const USES = { courier: 'bike', window: 'climb', taxi: 'car', medic: 'moto', haul: 'truck', rail: 'train', mail: 'plane', pots: 'boat', salvage: 'dive', survey: 'sub', jumpm: 'bungee' };
export const lacks = id => USES[id] && G.locked?.(USES[id]) ? USES[id] : null, locked = id => lacks(id) || JOBS[id].need && !save.lic[JOBS[id].need];
export const rank = id => Math.min(5, Math.floor((save.jobs[id] ?? 0) / 3)), wage = id => Math.round(JOBS[id].base * (JOBS[id].bonus?.() ?? 1) * (1 + rank(id) * .1) * (G.fame ?? 1));
export function startJob(id) {
  if (lacks(id)) return G.onNeed(lacks(id));
  const D = JOBS[id]; if (G.veh) { G.veh.v = 0; G.veh = null; } wear(null); if (D.run) return D.run(); J.on = id; J.D = D; J.i = 0; J.t = 0; J.hits = 0; J.extra = 0; J.cool = 0; J.late = false; J.wage = wage(id);
  if (D.veh) { const v = first(D.veh), [x, z, yaw, y] = D.at; v.lostT = 0; put(v, x, z, yaw, y); G.p.set(x, v.y, z); J.v = v; board(v); } else { J.v = null; D.start(); }
  J.steps = D.steps(); J.limit = D.limit ?? Math.round(len(J.steps) * 1.38 / D.speed + J.steps.length * 7 + 18); if (id === 'rail') train.onStop = off => { if (J.on !== 'rail') return; J.extra += off < 2 ? 8 : off < 5 ? 4 : 0; J.did = true; }; G.say(`${D.name}: ${cash(J.wage)}, more if you’re quick.`); G.sfx('chime');
}
export function quitJob(why) { J.on = null; markSteps(null); dirt.visible = crate.visible = false; fare.hide = true; if (why) G.say(why); }
function finish() {
  const id = J.on, left = clamp(1 - J.t / J.limit), tip = J.late ? 0 : Math.round(J.wage * left * .55 * (G.charm ?? 1)), cut = J.hits * 3, total = Math.max(Math.round(J.wage * .4), Math.round(J.wage * (J.late ? .7 : 1)) + tip + J.extra - cut), before = rank(id); pay(total); save.jobs[id] = (save.jobs[id] ?? 0) + 1; gain(J.D.skill, 24); const D = J.D; quitJob();
  G.big(`${cash(total)} earned`, `${D.name}: ${cash(J.wage)}${tip ? `, ${cash(tip)} for speed` : J.late ? ', cut for being late' : ''}${J.extra ? `, ${cash(J.extra)} extra` : ''}${cut ? `, ${cash(cut)} off for damage` : ''}.${rank(id) > before ? ' You got a pay rise!' : ''}`); G.sfx('win'); setTimeout(() => G.sfx('coin'), 420);
}
const hit = G.onHit; G.onHit = (n, why) => { if (J.on && why === 'hit' && n > 1.6 && J.cool <= 0) { J.hits++; J.cool = 2; G.say('Careful! That comes out of your pay.'); } return hit(n, why); };
export function jobTick(dt) {
  if (!J.on) return; J.t += dt; J.cool -= dt; if (!J.late && J.t > J.limit) { J.late = true; G.say('You’re late. Finish anyway for part of the pay.'); G.sfx('bad'); }
  const a = J.steps[J.i], v = J.v ? (G.veh === J.v ? J.v : null) : J.on === 'rail' ? (G.veh === train ? train : null) : { x: G.p.x, y: G.p.y, z: G.p.z, v: J.on === 'courier' ? 0 : 0 }; J.lost = !v;
  if (!v) { const o = J.v ?? train; markSteps(null); G.target = { x: o.x, y: o.y, z: o.z }; J.say = `Get back in the ${J.D.veh === 'plane' ? 'plane' : J.on === 'rail' ? 'train' : J.D.veh === 'boat' ? 'boat' : J.D.veh === 'sub' ? 'submarine' : J.on === 'medic' ? 'saddle' : J.D.veh}`; return; } J.say = a.say; markSteps(a.t === 'touch' || a.t === 'station' ? null : a, J.steps[J.i + 1]?.t === 'ring' ? J.steps[J.i + 1] : null); G.target = a; dirt.visible = !!a.dirt; crate.visible = !!a.crate; if (a.dirt) dirt.position.set(a.x, a.y, a.z); if (a.crate) { crate.position.set(a.x, a.y, a.z); crate.rotation.y = G.t * .2; }
  fare.hide = !a.fare; if (a.fare) { fare.x = a.x + (Math.abs(a.x) < 170 && Math.abs(a.x % 80) > 20 ? 0 : 5.5 * -Math.sign(wrap(a.x) || 1)); fare.x = a.x + 5.4; fare.z = a.z; fare.y = groundAt(fare.x, fare.z, 60); fare.yaw = Math.atan2(v.x - fare.x, v.z - fare.z); }
  const d = Math.hypot(v.x - a.x, v.z - a.z); let ok = false; if (a.t === 'stop') ok = d < a.r && Math.abs(v.v) < (a.slow ?? .8) && (!a.up || v.y > SEA - 1.2); if (a.t === 'ring') ok = Math.hypot(d, v.y - a.y) < a.r; if (a.t === 'touch') ok = Math.hypot(d, v.y + (a.dirt ? 1 : 0) - a.y) < a.r; if (a.t === 'station') { ok = J.did; J.did = false; } if (a.t === 'land') ok = !v.air && v.v < 1.5 && Math.abs(v.x + 900) < 24 && Math.abs(v.z) < 345;
  if (a.hold && ok) { const n = Math.floor((a.h ?? 0) / .42); a.h = (a.h ?? 0) + dt; if (Math.floor(a.h / .42) > n) G.sfx('clicker'); ok = a.h >= a.hold; }
  if (!ok) return; G.sfx('tick2'); if (a.pot) { const n = 1 + Math.floor(R() * 6); J.extra += n * 2; G.say(`${n} ${n === 1 ? 'crab' : 'crabs'} in the pot.`); } if (a.fare) G.say(pick(['Thanks! Smooth and steady, please.', 'Lovely day for it.', 'I’m a bit late, sorry.', 'Mind the potholes!'])); if (++J.i >= J.steps.length) finish();
}

export function shift(id, q, tips = 0, text = '') { // the end of a shift: q is how well it went, 0 to 1
  const D = JOBS[id], base = Math.round(wage(id) * (.35 + .75 * clamp(q))), total = base + Math.round(tips *= G.charm ?? 1), before = rank(id); pay(total); save.jobs[id] = (save.jobs[id] ?? 0) + 1; gain(D.skill, 14 + 16 * clamp(q)); G.dirty = true; G.sfx('win'); setTimeout(() => G.sfx('coin'), 420);
  G.onShift?.({ id, title: `${cash(total)} earned`, text: `${text} ${cash(base)} pay${tips >= 1 ? ` and ${cash(tips)} in tips` : ''}.${rank(id) > before ? ' You got a pay rise!' : ''}` });
}

/* ---------- the shop ---------- */
export const COLS = [['Coral', PAL.coral], ['Mustard', PAL.mustard], ['Teal', PAL.teal], ['Blue', PAL.blue], ['Plum', PAL.plum], ['Red', PAL.red], ['Cream', PAL.cream], ['Ink', 0x3a3350]];
const c1 = new THREE.Color(), c2 = new THREE.Color();
function repaint(o, from, to) { c1.set(from); c2.set(to); o.traverse(m => { const a = m.geometry?.attributes.color; if (!a) return; let n = 0; for (let i = 0; i < a.count; i++) if (Math.abs(a.getX(i) - c1.r) + Math.abs(a.getY(i) - c1.g) + Math.abs(a.getZ(i) - c1.b) < .012) { a.setXYZ(i, c2.r, c2.g, c2.b); n++; } if (n) a.needsUpdate = true; }); }
export const RIDES = { car: ['Your own car', 650, 'Call it to the nearest road, anywhere.'], moto: ['Your own motorcycle', 450, 'Call it to the nearest road, anywhere.'], boat: ['Your own motorboat', 900, 'Call it whenever you’re near deep water.'] };
export const HOMES = { hut: ['Beach hut', 400, 'On the sand by the promenade.', -212, 1040, 0], cabin: ['Lake cabin', 1400, 'Wake up beside the Frozen Lake.', 640, -640, 1.2], pent: ['Skyline penthouse', 4500, 'The top of the tower. Parachute not included.', W.TOWER.x + 3, W.TOWER.z - 2, 0] };
export const PAINT = { top: ['Shirt', 20, PAL.coral, () => [fig.body, ...fig.arm]], legs: ['Trousers', 20, 0x35507e, () => [fig.body, ...fig.leg]], bike: ['Bicycle', 30, PAL.teal, () => [bike.g]], car: ['Your car', 60, PAL.blue, () => mine.car && [mine.car.obj.g]], moto: ['Your motorcycle', 45, PAL.blue, () => mine.moto && [mine.moto.obj.g]], boat: ['Your motorboat', 70, PAL.blue, () => mine.boat && [mine.boat.obj.g]] };
const mine = {}, now = {}; for (const k in PAINT) now[k] = PAINT[k][2];
export function paintIt(k, col) { const T2 = PAINT[k][3](); if (!T2 || now[k] === col) return; for (const o of T2) repaint(o, now[k], col); now[k] = col; }
export const colour = k => now[k];
function getRide(k) { if (mine[k]) return; mine[k] = k === 'car' ? addV('car', MD.makeCar(PAL.blue), -70, 57, 0) : k === 'moto' ? addV('moto', MD.makeMoto(PAL.blue), -66, 57, 0) : addV('boat', first('boat').spec.build(PAL.blue, PAL.white), PIER.x + 9, 1120, 0, SEA); mine[k].mine = true; if (save.paint[k]) paintIt(k, save.paint[k]); }
export function dropOwned() { for (const k in mine) { const v = mine[k]; scene.remove(v.obj.g); vehicles.splice(vehicles.indexOf(v), 1); delete mine[k]; } }
export const resetPaint = () => { for (const k in PAINT) if (now[k] !== PAINT[k][2]) paintIt(k, PAINT[k][2]); }, myCar = () => mine.car;
export function applyOwned() { for (const k in RIDES) if (save.own[k]) getRide(k); for (const k in save.paint) if (PAINT[k]) paintIt(k, save.paint[k]); }
export function call(k, hop) { // hop: get straight in if it can stop beside you and you're licensed
  const step = v => { const n = NEED[v.type]; if (!hop || Math.hypot(v.x - G.p.x, v.z - G.p.z) > 16 || n && !save.lic[n]) return false; board(v); return true; };
  const v = mine[k]; if (!v) return; if (G.veh) return G.say('Get out first.'); if (k === 'boat') { for (let r = 3; r < 34; r += 2) for (let a = 0; a < 16; a++) { const x = G.p.x + Math.sin(a * .3927) * r, z = G.p.z + Math.cos(a * .3927) * r; if (deepAt(x, z) > 2 && deepAt(x + 3, z) > 1.4 && deepAt(x - 3, z) > 1.4 && groundAt(x, z, 90) < SEA) { v.lostT = 0; put(v, x, z, a * .3927, SEA); G.sfx('splash'); if (step(v)) return; return G.say('Your boat is waiting on the water.'); } } return G.say('Get closer to deep water first.'); }
  let b = null, bd = 60; for (const r of W.roads) { const n = r.nearest(G.p.x, G.p.z); if (n.d < bd) { bd = n.d; b = r.at(n.s); } } const kd = W.kindAt(G.p.x, G.p.z); v.lostT = 0; if (b && bd > 3) put(v, b.x - b.tz * 2.6, b.z + b.tx * 2.6, Math.atan2(b.tx, b.tz)); else if (b || kd === 1 || kd === 2) put(v, G.p.x - Math.cos(G.yaw) * 3, G.p.z + Math.sin(G.yaw) * 3, G.yaw); else return G.say('There’s no road close enough.'); G.sfx('horn'); if (step(v)) return; G.say(`Your ${k === 'car' ? 'car' : 'motorcycle'} is ${Math.round(Math.hypot(v.x - G.p.x, v.z - G.p.z))} m away.`);
}
export function buy(kind, id) { const it = kind === 'ride' ? RIDES[id] : HOMES[id]; if (save.own[id] || save.money < it[1]) return false; pay(-it[1]); save.own[id] = 1; if (kind === 'ride') getRide(id); else save.home = id; G.dirty = true; G.sfx('coin'); return true; }
export function buyPaint(k, col) { const cost = PAINT[k][1]; if (save.money < cost || now[k] === col) return false; pay(-cost); save.paint[k] = col; paintIt(k, col); G.dirty = true; G.sfx('coin'); return true; }
export function goHome(id = save.home) { const h = HOMES[id]; if (!h) return; G.onHome?.(); if (id === 'pent') teleport(h[3], h[4], 0, W.TOWER.top); else teleport(h[3] + Math.sin(h[5]) * 6.4, h[4] + Math.cos(h[5]) * 6.4, h[5]); }
{ // the two houses
  for (const [id, wall, roof] of [['hut', PAL.teal, PAL.cream], ['cabin', PAL.wood, PAL.snow]]) { const [, , , x, z, yaw] = HOMES[id], y = heightAt(x, z), b = new Builder().box(wall, 0, 1.5, 0, 7, 4, 6).prism(roof, [[-3.8, 0], [0, 2.6], [3.8, 0]], 8, 0, 3.5, 0).box(PAL.dark, .8, 1, 3.05, 1.2, 2.3, .12).box(PAL.glass, -1.8, 1.7, 3.05, 1.6, 1.3, .12).box(PAL.wood, 0, -.1, 4, 7, .3, 2.2).box(PAL.white, 2.2, 4.6, -1, .9, 3, .9); const m = b.mesh(); m.position.set(x, y, z); m.rotation.y = yaw; scene.add(m); W.addBox(x, z, 3.5, 3, y - 2, y + 4.6, yaw); }
}
