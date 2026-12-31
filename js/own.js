// What you can do. Walking is free: every other ability is bought once, and stores sell better models of anything you ride.
import { clamp } from './core.js';
import * as SK from './skills.js';
import { G, GEAR, SPEC, FLY, WATER, save } from './play.js';
import { applyOwned, dropOwned, resetPaint } from './jobs.js';

export const ABLE = { // name, what a sign says, the store that sells it, its models as [name, price]
  climb: ['Climbing', 'Climb any wall, tree or cliff', 'alpine', [['Climbing lessons', 25]]], swim: ['Swimming', 'Swim in the sea, rivers and ponds', 'marine', [['Swimming lessons', 20]]],
  bike: ['Bicycle', 'Ride it, balance it, jump it', 'wheels', [['Town bike', 60], ['Road bike', 180], ['Carbon racer', 450]]], bmx: ['BMX', 'Tricks, ramps and rails', 'wheels', [['Street BMX', 80], ['Park BMX', 200], ['Pro BMX', 480]]],
  skate: ['Skateboard', 'Kick, ollie and grind', 'wheels', [['Beginner board', 35], ['Street deck', 110], ['Pro deck', 260]]], quad: ['Roller skates', 'Four wheels on each foot', 'wheels', [['Rink rollers', 30], ['Court rollers', 90], ['Speed rollers', 220]]], inline: ['Inline skates', 'Fast and smooth on roads', 'wheels', [['Fitness inlines', 45], ['Street inlines', 120], ['Race inlines', 280]]],
  ice: ['Ice skates', 'For the Frozen Lake', 'alpine', [['Rink skates', 35], ['Hockey skates', 100], ['Speed skates', 240]]], sled: ['Sled', 'Straight down the hill', 'alpine', [['Plastic sled', 25], ['Wooden sled', 80], ['Racing sled', 180]]], ski: ['Skis', 'Slalom, jumps and four runs', 'alpine', [['Used skis', 90], ['All-mountain skis', 240], ['Race skis', 560]]], board: ['Snowboard', 'Carve and ride the snow park', 'alpine', [['Used snowboard', 90], ['All-mountain board', 240], ['Race board', 560]]],
  moto: ['Motorcycle', 'Your own, called to any road', 'motor', [['Used 125', 350], ['Street 600', 900], ['Superbike', 2200]]], car: ['Car', 'Your own, called to any road', 'motor', [['Used hatchback', 500], ['Sport sedan', 1400], ['Supercar', 3600]]], truck: ['Truck', 'Big loads, big pay', 'motor', [['Old hauler', 900], ['Long-haul rig', 2200], ['Heavy hauler', 4800]]], train: ['Train', 'The railway driver’s course', 'motor', [['Railway course', 500]]],
  sail: ['Sailboat', 'Real wind, no fuel', 'marine', [['Dinghy', 400], ['Cruiser', 1000], ['Racing sloop', 2400]]], boat: ['Motorboat', 'Your own, called to any deep water', 'marine', [['Runabout', 600], ['Sport boat', 1500], ['Speedboat', 3800]]], sub: ['Submarine', 'Down to the deep trench', 'marine', [['Survey sub', 1500], ['Explorer sub', 3500], ['Deep sub', 8000]]], fish: ['Fishing', 'Rod, line and bait', 'marine', [['Fishing rod', 25]]], dive: ['Scuba diving', 'Tank, mask and fins', 'marine', [['Diving gear', 180]]],
  chute: ['Parachute', 'Without one, a long fall ends badly', 'hangar', [['Parachute', 75]]], kite: ['Kite', 'Fly it anywhere there’s wind', 'hangar', [['Kite', 15]]], bunch: ['Party balloons', 'Enough of them will lift you', 'hangar', [['Party balloons', 40]]], hang: ['Hang glider', 'Run off a hill and fly', 'hangar', [['Trainer wing', 220], ['Sport wing', 600], ['Contest wing', 1400]]], glider: ['Glider', 'Silent flight from the summit', 'hangar', [['Club glider', 650], ['Cross-country glider', 1600], ['Contest glider', 3800]]], balloon: ['Hot air balloon', 'Go where the wind goes', 'hangar', [['Basic balloon', 700], ['Touring balloon', 1700], ['Racing balloon', 4000]]], plane: ['Plane', 'Take off from the airfield', 'hangar', [['Trainer plane', 1400], ['Touring plane', 3400], ['Stunt plane', 8500]]],
  disc: ['Frisbee', 'Disc golf, and fetch with Biscuit', 'sports', [['Frisbee', 10]]], putt: ['Mini putt', 'Nine lanes by the golf club', 'sports', [['Putter', 10]]], soccer: ['Soccer', 'Matches and shootouts', 'sports', [['Soccer cleats', 15]]], hoops: ['Basketball', 'One on one and threes', 'sports', [['Basketball', 15]]], football: ['Football', 'Drills and field goals', 'sports', [['Football gear', 20]]], baseball: ['Baseball', 'Innings and home runs', 'sports', [['Bat and glove', 20]]], bungee: ['Bungee jumping', 'Three jump sites', 'sports', [['Bungee membership', 40]]], archery: ['Archery', 'Matches, rounds and trails', 'sports', [['Bow and arrows', 80]]], golf: ['Golf', 'Nine holes and the range', 'sports', [['Golf clubs', 90]]], hunt: ['Hunting', 'Bow, pack and tags', 'sports', [['Hunting gear', 120]]]
};
export const tiers = id => ABLE[id][3].length, price = (id, t = 1) => ABLE[id][3][t - 1][1], owned = id => save.own[id + '3'] ? 3 : save.own[id + '2'] ? 2 : save.own[id] ? 1 : 0, got = (id, t) => !!save.own[t === 1 ? id : id + t];
export const locked = id => !!ABLE[id] && !G.party && !save.own[id]; G.locked = locked;
export const using = id => { const n = owned(id), m = +save.opt.model?.[id]; return got(id, m) ? m : n || 2; }, modelName = id => ABLE[id][3][Math.min(using(id), tiers(id)) - 1][0];
export const pick = (id, t) => { save.opt.model = { ...save.opt.model, [id]: t }; G.dirty = true; };
export function purchase(id, t = 1) {
  const p = price(id, t); if (got(id, t) || save.money < p) return false; G.pay(-p); save.own[id] = 1; if (t > 1) save.own[id + t] = 1; pick(id, t); if (GEAR[id] || id === 'hang') save.opt.ride = id; else if (id === 'car' || id === 'moto') save.opt.ride = 'my:' + id; applyOwned(); G.dirty = true; G.sfx('coin'); return true;
}

/* ---------- what a better model does ---------- */
const GEARED = [{ max: .82, acc: .8, push: .85, turn: .92, brake: .85, jump: .93 }, {}, { max: 1.17, acc: 1.25, push: 1.22, turn: 1.12, brake: 1.18, jump: 1.1 }], DRIVE = [{ max: .8, acc: .78, lat: .9, brk: .86 }, {}, { max: 1.22, acc: 1.3, lat: 1.15, brk: 1.2 }], FLOAT = [{ max: .8, acc: .8 }, {}, { max: 1.3, acc: 1.35 }], WING = [{ T: .94, D: 1.06 }, {}, { T: 1.22, D: .84, Vs: .95 }], SOAR = [{ D: 1.12 }, {}, { D: .78, Vs: .94 }];
const scaled = (o, m) => { const r = { ...o }; for (const k in m) if (Number.isFinite(o[k])) r[k] = o[k] * m[k]; return r; }, memo = {}, keep = (k, f) => memo[k] ??= f();
G.tuned = g => { const t = using(g); return t === 2 ? GEAR[g] : keep(g + t, () => scaled(GEAR[g], GEARED[t - 1])); };
const raw = type => SPEC[type] ?? FLY[type] ?? WATER[type], table = type => SPEC[type] ? DRIVE : type === 'plane' ? WING : type === 'glider' ? SOAR : FLOAT;
G.model = v => { const T = v.type, o = raw(T); if (!o || !ABLE[T]) return v.spec; const t = tiers(T) > 1 ? ['car', 'moto', 'boat'].includes(T) && !v.mine && !v.lent ? (G.testing ? 2 : 1) : using(T) : 2; return t === 2 ? o : keep(T + t, () => ({ ...scaled(o, table(T)[t - 1]), hull: t === 3 ? 1.3 : 1 })); };
G.perk = id => [.84, 1, 1.28][using(id) - 1]; // balloons, sails and hang gliders use one number
export function stats(id, t) { // what the store shows: [label, how much, as a share of the best model, words]
  const kmh = v => `${Math.round(v * 3.6)} km/h`, k = [.84, 1, 1.28][t - 1], best = (T, key, inv) => (inv ? (T[2][key] ?? 1) / (T[t - 1][key] ?? 1) : (T[t - 1][key] ?? 1) / (T[2][key] ?? 1)), bar = q => clamp((q - .45) / .55, .06, 1);
  if (GEAR[id]) { const g = GEAR[id]; return [['Speed', bar(best(GEARED, 'max')), kmh(g.max * (GEARED[t - 1].max ?? 1) * (g.slide ? 1 : .7))], [g.slide ? 'Push' : 'Pick-up', bar(best(GEARED, 'acc')), ''], ['Turning', bar(best(GEARED, 'turn')), ''], ['Jump', bar(best(GEARED, 'jump')), '']]; }
  if (SPEC[id]) { const s = SPEC[id]; return [['Speed', bar(best(DRIVE, 'max')), kmh(s.max * (DRIVE[t - 1].max ?? 1))], ['Pick-up', bar(best(DRIVE, 'acc')), ''], ['Grip', bar(best(DRIVE, 'lat')), ''], ['Brakes', bar(best(DRIVE, 'brk')), '']]; }
  if (id === 'boat' || id === 'sub') { const s = WATER[id]; return [['Speed', bar(best(FLOAT, 'max')), kmh(s.max * (FLOAT[t - 1].max ?? 1))], ['Pick-up', bar(best(FLOAT, 'acc')), ''], ...(id === 'sub' ? [['Depth', t === 3 ? 1 : .7, t === 3 ? '52 m' : '40 m']] : [])]; }
  if (id === 'plane') return [['Power', bar(best(WING, 'T')), ''], ['Low drag', bar(best(WING, 'D', true)), ''], ['Slow flight', t === 3 ? 1 : .8, '']]; if (id === 'glider') return [['Glide', bar(best(SOAR, 'D', true)), ''], ['Slow flight', t === 3 ? 1 : .8, '']];
  if (id === 'balloon') return [['Burner', bar(k / 1.28), ''], ['Vent', bar(k / 1.28), '']]; if (id === 'sail') return [['Speed', bar(k / 1.28), ''], ['Pick-up', bar(k / 1.28), '']]; return [['Glide', bar(k / 1.28), ''], ['Launch', bar(k / 1.28), '']];
}

/* ---------- starting from nothing, and saves from before all this cost money ---------- */
const any = o => Object.values(o ?? {}).some(v => +v > 0 || v === true);
export const progress = d => Object.values(d?.xp ?? {}).some(x => +x > 25) || any(d?.jobs) || any(d?.lic) || Object.keys(d?.own ?? {}).length > 0;
export function grant() { for (const id in ABLE) if ((save.xp[id] ?? 0) > 0 || save.lic[id] || save.own[id] || (id === 'sail' && save.lic.boat)) { save.own[id] = 1; if (tiers(id) > 1) save.own[id + '2'] = 1; } save.eco = 1; applyOwned(); G.dirty = true; }
export function wipe(at) {
  SK.restart(); Object.assign(save, { money: 0, moneyAt: at ? 0 : Date.now(), lic: {}, loot: {}, log: {}, best: {}, jobs: {}, own: {}, paint: {}, home: null, eco: 1, era: at ?? Date.now() }); for (const k in save.stat) save.stat[k] = 0; Object.assign(save.opt, { hp: 100, bag: {}, fit: undefined, ride: undefined, model: {}, year: 1 }); dropOwned(); resetPaint(); G.dirty = true;
}
