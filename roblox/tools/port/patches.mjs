export const TITLES = { strings: 'Lines and ribbons', models: 'Models built from simple shapes', walk: 'Walking with your hands full, and the people about town', sport: 'The sports park', soccer: 'Soccer', hoops: 'Basketball', gridiron: 'Football', baseball: 'Baseball', disc: 'Frisbee', golf: 'Golf', archery: 'Archery', hunt: 'Hunting', fair: 'Comet Park', midway: 'The midway', crew: 'Working at Comet Park', bungee: 'Bungee jumping', sky: 'Kites and balloons', water: 'Fishing', park: 'What you can play at the sports park', counter: 'Comet Park cards', steps: 'Comet Park jobs done out in the park', train: 'The train', screens: 'Menus and results for the games', party: 'Pass and play', hill: 'The chairlift, the racks and everyone else on the ski hill' };
const between = (a, b, keep = '') => [new RegExp(a.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '[\\s\\S]*?(?=' + b.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ')'), keep]; // cut from one piece of text up to another
export const PATCH = {
  dotted: [],
  models: { swap: [ // the balloon's envelope, as a stack of rounds instead of one stretched skin
    [/const L = new THREE\.LatheGeometry[\s\S]*?env\.castShadow = true;/, "const E = new Builder(); for (let i = 1; i <= 16; i++) { const p = pts[i], q = pts[i - 1], y = (p.y + q.y) / 2; E.cyl(y > 0 && y < 2.4 ? c : i % 2 ? a : b, 0, y, 0, (p.x + q.x) / 2, p.y - q.y + .02, 0, 0, 0, 24); } const env = at(E.mesh(), 0, 13.4, 0);"],
  ] },
  sport: { swap: [
    ['import { swimTick }', '// import { swimTick }'], [' void swimTick;', ''], // the pitches, goals and stands are in the map already
    between('const gear = new Builder(), glass', 'export const SOC ='), [/\n\{\n  const Y0 = FLOOR; \{ \/\/ soccer[\s\S]*$/, '\n'],
  ] },
  sky: { swap: [
    between('const NS = 64, NQ = 14', '/* ---------- models'), ["import * as MD from './models.js';", "import * as MD from './models.js';\nimport { strand, endStrands } from './strings.js';\nexport { strand };\nconst c1 = new THREE.Color();"],
  ] },
  archery: { swap: [ // target faces drawn as rounds, one on another
    [/faceMat = \(\(\) => \{ const c = document[\s\S]*?\}\)\(\), disk = new THREE\.CircleGeometry\(1, 48\)/, "targetFace = () => { const B = new Builder(); for (let i = 0; i < 5; i++) B.cyl(COL[i * 2], 0, 0, i * .02, 1 - i * .2, .016, Math.PI / 2); return B.mesh(); }"], ['new THREE.Mesh(disk, faceMat)', 'targetFace()'],
    between("const box = document.querySelector('#sight');", 'let rn = 0; function ranger', `let wn = 0, wd = 0; export const SIGHT = { on: false, pins: [] };
function sight(o) { // what the bow's sight shows; the score board draws it
  SIGHT.on = B.st === 'draw' && B.u > .3 && !G.paused; if (!SIGHT.on) return; const L = lift(o.D0); if (has('archery', 'wind') && performance.now() - wn > 120) { wn = performance.now(); wd = drift(o.pins ? clamp(B.far || o.D0, 5, 90) : o.D0); }
  Object.assign(SIGHT, { fade: clamp((B.u - .3) / .4), size: B.amp * 1.75, tired: B.tired, full: B.draw >= 1, steady: B.draw >= 1 && B.hold > .5, wind: has('archery', 'wind') ? Math.tan(wd) : 0, far: o.range && B.far ? Math.round(B.far) : 0 });
  SIGHT.pins = o.pins ? o.pins.map((D, i) => ({ up: Math.tan(lift(D) - L), t: \`\${D} m\`, c: [0x6fd06f, 0xf7bd3f, 0xf2745a][i] })) : [{ up: 0, t: '', c: 0xf7bd3f }];
}
`), [/\(S\.fd - \.1\)/g, '((S.fd ?? 0) - .1)'],
  ] },
  golf: { swap: [ // the club heads face along the line of play, and you stand so the head rests behind the ball
    ['? .62 : .84; P.set(bp.x + cos(a) * r, 0, bp.z - sin(a) * r);', '? .52 : .64; P.set(bp.x + cos(a) * r - sin(a) * .21, 0, bp.z - sin(a) * r - cos(a) * .21);'],
    ['GF.lane.h(bp.x + cos(a) * r - GF.lane.o[0], bp.z - sin(a) * r - GF.lane.o[1])', 'GF.lane.h(P.x - GF.lane.o[0], P.z - GF.lane.o[1])'],
    ['ball(PAL.coral, .05, -1.17, .12, .08, .045, .06)', 'ball(PAL.coral, 0, -1.165, .17, .052, .045, .085)'],
    ['box(PAL.steel, .05, -1.16, .11, .12, .07, .03, .3, 0, 0)', 'box(PAL.steel, 0, -1.15, .165, .03, .075, .13, 0, 0, .35)'],
    ['box(PAL.mustard, .02, -1.04, .11, .16, .035, .05)', 'box(PAL.mustard, 0, -1.035, .15, .045, .035, .15)'],
  ] },
  hunt: { swap: [['parts[k + s]', 'parts[`${k}${s}`]']] },
  water: { swap: [['save.stat.warn++', 'save.stat.warn = (save.stat.warn ?? 0) + 1'],
    [/\n\{\n  const B = new Builder\(\), wy = [\s\S]*?\n\}\n/, '\n'], // the wreck, ruin and reef are in the map
    between('const wakeN = 26', 'export const noGo'), ['wakeTick(dt);', ''], ['deep.add(m); return { id', 'return { id'],
  ] },
  hill: {
    swap: [[/const gear = G\.mode === 'roll' \? G\.gear : null; wear\(null\); if \(gear\) \{ fig\.gear\(gear\); if \(gear === 'ski'\) fig\.helmet\.visible = true; \}/, 'const gear = G.riding(); wear(null);'], ['if (g) wear(g);', 'if (g) G.ride(g);'], ["r: 5.5, label: 'Ride the lift up',", "r: 5.5, roll: true, label: 'Ride the lift up',"]],
    head: `import { THREE, Builder, PAL, mat, clamp, lerp } from './core.js';
import * as W from './world.js';
import * as MD from './models.js';
import { G, scene, rider, fig, wear, teleport, spots, MODES } from './play.js';
const { heightAt, skiAt, SKI } = W, sin = Math.sin, cos = Math.cos, V3 = THREE.Vector3, P = G.p, I = G.inp, R = Math.random;`,
    pick: [['snow', ['const yaw = SKI.yaw', 'const A = at(384', 'const cableY =', 'const chairG =', 'const NC = 20', 'scene.add(chairs)', 'const _m = new', 'const lift =', 'const chairAt =', 'spots.push({ x: A.x', 'spots.push({ x: Z.x', 'MODES.lift =', 'const NS = 9', 'scene.add(bodies)', 'for (let i = 0; i < NS + 8', 'const folk =', 'function folkTick']]],
    tail: `for (const [u, v0] of [[394, -40], [6, 4]]) for (const [g, label, dv] of [['ski', 'Put on skis', 0], ['board', 'Ride a snowboard', 5], ['sled', 'Grab a sled', 10]]) { const p = at(u, v0 + dv); spots.push({ x: p.x, z: p.z, y: p.y, r: 2.4, roll: true, label, on: () => G.gearNow() !== g, go() { G.ride(g); } }); }
export { folkTick };`
  },
  screens: {
    swap: [['o[2].kind', 'notes(o[2]).kind']],
    head: `import { open, close, ICON, trees, theory } from './ui.js';
import { clamp, notes } from './core.js';
import * as SK from './skills.js';
import { G, save } from './play.js';
import { cash, startJob } from './jobs.js';
import { T, quit } from './tests.js';
import { SP } from './sport.js';
import { MENU, BEST, play } from './park.js';
import { FISH, WHERE, settle } from './water.js';
import { B as BJ, SITES, CORDS, CHECKS, WISH, guess, depth, fit, span, cls, weigh, jump as bungeeJump, RECORD } from './bungee.js';
import { H as HN, KIND, SEASON, downed, claim, go as goHunt } from './hunt.js';
import { GF, parText, playRound, playRange, playMini } from './golf.js';
const $ = q => document.querySelector(q);`,
    pick: [['ui', ['G.onLodge =', 'const lengthRow', 'G.onBungee =', 'G.onJumped =', 'G.onRigUp =', 'G.onShift =', 'G.onHunt =', 'G.onPark =', 'G.onResult =', 'G.onClub =', 'G.onCard =']]],
    tail: `G.onCatch = f => { const b = open(f.name, \`<p style="font-size:20px;font-weight:700">\${f.cm} cm, \${f.kg} kg</p><p>The smallest you may keep is <b>\${f.min} cm</b>.</p><div class="acts"><button class="btn" data-a="keep">\${G.sellText?.(f) ?? 'Keep it'}</button><button class="btn quiet" data-a="free">Let it go</button></div>\`, { close: false });
  b.onclick = e => { const a = e.target.dataset?.a; if (!a) return; close(); const ok = settle(f, a === 'keep'); if (T.on === 'fish') { if (ok) G.onDo('rule'); else G.onHit(3, 'size'); } else if (ok && a === 'keep') G.onSell?.(f); }; };
export function catchLog() { open('Catch log', ['sea', 'deep', 'river', 'lake'].map(w => \`<h3>Caught \${WHERE[w]}</h3>\` + Object.entries(FISH).filter(f => f[1][1] === w).map(([k, f]) => { const l = save.log[k]; return \`<div class="row1">\${l ? '🐟' : '·'}<div><b>\${l ? f[0] : 'Not caught yet'}</b><span>\${l ? \`Biggest \${l.cm} cm, \${l.kg} kg. Caught \${l.n}\` : \`Size limit \${f[4]} cm\`}</span></div></div>\`; }).join('')).join('')); }
void [HN, SP, RECORD, clamp, GF, play, BEST, depth];`
  }
};
// things built once that never move: the map has them, so they aren't built again
export const STILL = { golf: [184, 188, 191, 240], fair: [136], archery: [], water: [54, 59] };
// lines where moving and still things are built together: all of it is built here, none of it in the map
export const MIXED = { fair: [77, 88, 97], bungee: [163] };
