// Starts the renderer, runs the loop, follows with the camera, and keeps your progress.
import { THREE, PAL, view, look, applyLook, sun, amb, makePost, clamp, lerp, damp, dampAngle, sstep } from './core.js';
import * as W from './world.js';
import * as PL from './play.js';
import * as UI from './ui.js';
import * as XBX from './xbox.js';
import * as TS from './tests.js';
import * as A from './audio.js';
import * as SK from './skills.js';
import * as WIND from './wind.js';
import * as SKY from './sky.js';
import * as SEA from './water.js';
import * as JB from './jobs.js';
import * as SN from './snow.js';
import * as YE from './season.js';
import * as GOLF from './golf.js';
import * as SW from './swim.js';
import * as SPT from './sport.js';
import * as PK from './park.js';
import * as DS from './disc.js';
import * as AR from './archery.js';
import * as HU from './hunt.js';
import * as BJ from './bungee.js';
import * as FR from './fair.js';
import * as MW from './midway.js';
import * as CW from './crew.js';
import './counter.js';
import * as FT from './fit.js';
import * as FD from './food.js';
import './meal.js';
import * as OW from './own.js';
import * as ST from './store.js';
import './till.js';
import * as RU from './runs.js';
import * as YD from './yard.js';
import { trickHud } from './trickui.js';
import * as SP2 from './slope.js';
import './slopeui.js';
import * as NI from './night.js';
import * as ST2 from './street.js';
import './streetui.js';
import * as DF from './drift.js';
import './driftui.js';
import * as NW from './net.js';
import * as RC from './race.js';
import './social.js';
import './chat.js';
const { wisps, blow, weather, windAt } = WIND;
const { G, save, scene, vehicles, first, put, reset } = PL, $ = q => document.querySelector(q);

const canvas = $('#c'), coarse = matchMedia('(pointer:coarse)').matches; if (coarse) document.body.classList.add('touch');
const R = new THREE.WebGLRenderer({ canvas, antialias: false, powerPreference: 'high-performance' }); R.outputColorSpace = THREE.LinearSRGBColorSpace; R.shadowMap.enabled = true; R.shadowMap.type = THREE.PCFShadowMap;
const cam = new THREE.PerspectiveCamera(60, 1, .4, 4200), post = makePost(R); scene.fog = new THREE.Fog(PAL.haze, 700, 3000); scene.add(W.world, wisps, sun, sun.target, amb);
sun.castShadow = true; sun.shadow.mapSize.set(coarse ? 1024 : 2048, coarse ? 1024 : 2048); sun.shadow.bias = -.0006; sun.shadow.normalBias = .05; Object.assign(sun.shadow.camera, { near: 1, far: 420 });
const SUN = new THREE.Vector3(.52, .74, .42).normalize();

let ratio = Math.min(devicePixelRatio || 1, coarse ? 1.6 : 2);
function size() { view.read(); const w = view.w, h = view.h; R.setPixelRatio(ratio); R.setSize(w, h, false); post.size(Math.max(1, Math.floor(w * ratio)), Math.max(1, Math.floor(h * ratio)), ratio < 1.7 ? 4 : 0); cam.aspect = w / h; }
addEventListener('resize', () => { size(); if (ready) draw(0); }); size(); applyLook();
let tired = false; const shadows = () => { R.shadowMap.enabled = (save.opt.shadow ?? true) && !tired; sun.castShadow = R.shadowMap.enabled; scene.traverse(o => { if (o.material) o.material.needsUpdate = true; }); };

/* ---------- camera ---------- */
let cd = 6, fov = 60, look3 = new THREE.Vector3(), cp = new THREE.Vector3(); const tgt = new THREE.Vector3();
function camera(dt) {
  const c = G.cam, m = G.mode, v = G.veh, tall = cam.aspect < 1; let d = 5, h = 1.55, pit = 0, k = 0, yaw = G.yaw, sp = 0;
  if (m === 'title') { const a = G.t * .035 + 2.55; cam.position.set(Math.sin(a) * 250 - 10, 92 + Math.sin(G.t * .11) * 10, Math.cos(a) * 250); cam.lookAt(-10, tall ? 34 : 40, 0); fov = tall ? 72 : 50; cam.fov = fov; cam.updateProjectionMatrix(); look3.set(0, W.BASE, 0); return; }
  if (m === 'foot') { d = 5; const mv = Math.hypot(G.vel.x, G.vel.z); k = G.inp.y > -.3 && mv > 1 ? 1.5 : 0; } if (m === 'hang') { d = SKY.H.air ? 9 : 7; h = SKY.H.air ? 1 : 1.9; k = SKY.H.air ? 3 : G.inp.y > -.3 ? 1.5 : 0; sp = SKY.H.v; if (SKY.H.air) pit = -SKY.H.pitch * .5; } if (m === 'kite') { d = 6.6; h = 1.3; pit = -.16; yaw = SKY.T.A; k = Math.hypot(G.inp.x, G.inp.y) < .1 ? 1.2 : 0; } if (m === 'bunch') { d = 9; h = 2.6; } if (m === 'fish') { const f = SEA.F, out = f.st !== 'idle' && f.st !== 'charge'; d = 5.6; h = 1.9; if (out) { yaw = Math.atan2(f.bob.x - G.p.x, f.bob.z - G.p.z); k = 1.6; } else k = G.inp.y > .3 && !f.boat ? 1.2 : 0; } if (m === 'dive') { d = SEA.D.under ? 6 : 5; h = SEA.D.under ? .5 : 1.55; k = G.inp.y > -.3 && Math.hypot(G.inp.x, G.inp.y) > .1 ? 1.3 : 0; } if (m === 'swim') { d = 5; h = SW.S.under ? .7 : 1.5; pit = SW.S.under ? -.05 : 0; k = G.inp.y > -.3 && Math.hypot(G.inp.x, G.inp.y) > .1 ? 1.4 : 0; } if (m === 'climb') { d = 5.8; h = 1.2; k = 2.4; pit = -.12; } if (m === 'roll') { const r = PL.roll, sl = SN.slides(); d = sl ? 6.4 : PL.tricking() ? 5.9 : 5.4; k = r.vert ? .6 : 3; sp = Math.abs(r.v); if (sl) { h = 1.4; pit = -r.pitch * .72; } } if (m === 'lift') { d = 7.5; h = 1; k = 1.2; pit = -.1; yaw = G.yaw - .75; } if (m === 'tumble') { d = 5.4; } if (m === 'fall') { d = 6.5; h = .4; pit = .55; sp = 14; } if (m === 'chute') { d = 13; h = 2.4; k = 2; pit = .18; }
  const av = m === 'archery' || m === 'hunt' || m === 'sport' && SPT.SP.skill === 'archery' ? AR.B.view : m === 'sport' && SPT.SP.skill === 'bungee' ? BJ.B.view : m === 'sport' ? SPT.SP.cam : null; if (av?.eye) { const s = G.shake; c.free = Math.max(0, c.free - dt); cam.position.set(av.eye.x + (Math.random() - .5) * s, av.eye.y + (Math.random() - .5) * s, av.eye.z + (Math.random() - .5) * s); const q = Math.cos(av.el); if (av.dir) { cam.up.copy(av.up); cam.lookAt(cam.position.x + av.dir.x, cam.position.y + av.dir.y, cam.position.z + av.dir.z); cam.up.set(0, 1, 0); } else cam.lookAt(cam.position.x + Math.sin(av.yaw) * q, cam.position.y + Math.sin(av.el), cam.position.z + Math.cos(av.yaw) * q); cam.fov = fov = av.fov; cam.updateProjectionMatrix(); look3.copy(av.look); PL.rider.visible = !av.hide; return; }
  const gv = GOLF.GF.on ? GOLF.GF.view : m === 'sport' ? SPT.SP.view : m === 'disc' ? DS.D.view : null, foc = gv ?? G.p; if (gv) { d = gv.d ?? 5; h = gv.h ?? 1; pit = gv.pit ?? 0; k = gv.k ?? 3; yaw = gv.yaw; }
  if (v) { d = v.spec.cam[0]; h = v.spec.cam[1] * .62; k = m === 'balloon' ? 0 : m === 'fly' ? 3.2 : 4; sp = v.v ?? 0; if (m === 'fly') pit = -v.pitch * .55; if (m === 'drive') pit = -v.pitch * .7; if (v.v < -1) yaw = G.cam.yaw; if (v.dr) { yaw = v.mv + v.da * v.dr * .35; k = 5; } if (m === 'balloon') { h = 6.5; pit = .08; } if (m === 'train') { pit = .1; yaw += .4; } }
  if (m === 'roll' && PL.GEAR[G.gear]?.slide && PL.tricking()) { G.kickFov = damp(G.kickFov ?? 0, 0, 2.2, dt); sp = clamp((PL.roll.v - 13) * 1.5, 0, 26) + (PL.roll.zip ?? 0) * 20 + G.kickFov * 16; d += clamp((PL.roll.v - 13) * .06, 0, 1); }
  c.free = Math.max(0, c.free - dt); if (c.free <= 0) { if (k) c.yaw = dampAngle(c.yaw, yaw, k, dt); c.pitch = damp(c.pitch, .2, m === 'foot' ? .8 : 1.6, dt); }
  const p = clamp(c.pitch + pit, -.5, 1.4), D = d * c.zoom * (tall ? 1.18 : 1); tgt.set(foc.x, foc.y + h, foc.z); if (v && m !== 'balloon') { tgt.x += Math.sin(yaw) * d * .06; tgt.z += Math.cos(yaw) * d * .06; } if (m === 'balloon') tgt.y = G.p.y + h;
  const dx = -Math.sin(c.yaw) * Math.cos(p), dy = Math.sin(p), dz = -Math.cos(c.yaw) * Math.cos(p); let free = D; for (let i = 1; i <= 14; i++) { const t = D * i / 14; if (t > .6 && W.inside(tgt.x + dx * t, tgt.y + dy * t, tgt.z + dz * t)) { free = Math.max(.7, t - D / 14 - .15); break; } } cd = free < cd ? damp(cd, free, 22, dt) : damp(cd, free, 3, dt);
  const s = G.shake; cam.position.set(tgt.x + dx * cd + (Math.random() - .5) * s, tgt.y + dy * cd + (Math.random() - .5) * s, tgt.z + dz * cd + (Math.random() - .5) * s); const gy = W.heightAt(cam.position.x, cam.position.z) + .5; if (cam.position.y < gy) cam.position.y = gy; if (G.under) cam.position.y = Math.min(cam.position.y, W.SEA - .45); else if (cam.position.y < W.SEA + .5) cam.position.y = W.SEA + .5;
  cam.lookAt(tgt.x - dx * 4, tgt.y - dy * 4 + .1, tgt.z - dz * 4); if (m === 'kite') { const u = clamp(SKY.T.E * .47, 0, tall ? .54 : .5) - (c.pitch - .2); cam.lookAt(cam.position.x + Math.sin(c.yaw) * Math.cos(u), cam.position.y + Math.sin(u), cam.position.z + Math.cos(c.yaw) * Math.cos(u)); } fov = damp(fov, gv?.fov ?? (tall ? 70 : m === 'kite' ? 78 : 58) + clamp(sp * .28, 0, m === 'roll' ? 17 : 14), gv?.fov ? 6 : 3, dt); cam.fov = fov; cam.updateProjectionMatrix(); look3.copy(foc); PL.rider.visible = PL.rider.visible && (cd > 1 || m !== 'foot') || (['foot', 'climb', 'hang', 'kite', 'bunch', 'fish', 'dive', 'roll', 'tumble', 'fall', 'chute', 'lift', 'golf', 'putt', 'swim', 'sport', 'disc', 'archery', 'hunt'].includes(m) && cd > 1);
}
function light() {
  const far = G.mode === 'title' ? 240 : G.mode === 'fly' || G.mode === 'balloon' || G.mode === 'fall' || G.mode === 'chute' || G.mode === 'hang' || G.mode === 'bunch' ? 90 + Math.min(PL.altitude(), 120) : G.veh ? 80 : 46, c = sun.shadow.camera; if (Math.abs(c.right - far) > far * .12) { c.left = c.bottom = -far; c.right = c.top = far; c.updateProjectionMatrix(); }
  const q = 2 * c.right / sun.shadow.mapSize.x * 4, f = G.mode === 'title' ? 0 : far * .55, x = look3.x + Math.sin(G.cam.yaw) * f, z = look3.z + Math.cos(G.cam.yaw) * f; sun.target.position.set(Math.round(x / q) * q, look3.y, Math.round(z / q) * q); sun.position.copy(sun.target.position).addScaledVector(SUN, 230); W.sky.position.copy(cam.position);
}
function pointer() { const a = TS.arrow, t = G.target; a.visible = !!t && !G.paused && !GOLF.GF.on; if (!t) return; const h = G.veh?.type === 'truck' ? 5.4 : G.veh === PL.train ? 6 : G.mode === 'fly' ? 4.6 : G.mode === 'sub' ? 5 : G.mode === 'dive' ? 1.7 : G.mode === 'boat' ? (G.veh.type === 'sail' ? 3.4 : 3.2) : 3; a.position.set(G.p.x, G.p.y + h + Math.sin(G.t * 4) * .12, G.p.z); a.scale.setScalar(G.veh?.type === 'truck' || G.mode === 'fly' || G.veh === PL.train ? 2 : 1.2); a.lookAt(t.x, ['fly', 'sub', 'dive', 'climb'].includes(G.mode) && t.y !== undefined ? t.y + (G.mode === 'fly' ? h : 0) : a.position.y, t.z); }

/* ---------- progress: on this device, and in the artifact's private storage when signed in ---------- */
const KEY = 'every-which-way-1'; let cloud = null, sent = 0;
const pack = () => ({ v: 2, resetAt: save.resetAt ?? 0, xp: save.xp, tree: save.tree, lic: save.lic, best: save.best, stat: save.stat, loot: save.loot, log: save.log, money: save.money, moneyAt: save.moneyAt, jobs: save.jobs, own: save.own, paint: save.paint, home: save.home, opt: save.opt, look: { ...look }, eco: save.eco ?? 0, era: save.era ?? 0 });
let ready = false;
function merge(d, settings) {
  if (!d) return; { const de = +d.era || 0, me = +save.era || 0; if (de < me) return; if (de > me && ready) OW.wipe(de); if (de > me) save.era = de; } const old = !d.eco && OW.progress(d), mixed = old && save.eco === 1; if (d.eco) save.eco = 1; else if (old && save.eco !== 1) save.eco = 0; if (mixed) setTimeout(OW.grant);
  const at = +d.resetAt || 0, mine = save.resetAt ?? 0; // whichever side started its skills over last wins
  if (at > mine) { SK.restart(); save.resetAt = at; }
  if (at >= mine) for (const k in save.xp) { const x = +d.xp?.[k] || 0; save.xp[k] = Math.max(save.xp[k], (d.v ?? 1) < 2 ? SK.convert(k, x) : x); for (const n of SK.nodes(k)) if (d.tree?.[k]?.[n.id]) save.tree[k][n.id] = 1; }
  for (const k in d.lic ?? {}) if (d.lic[k] && TS.LIC[k]) save.lic[k] = true; for (const k in d.loot ?? {}) save.loot[k] = 1; if ((+d.moneyAt || 0) > save.moneyAt) { save.money = +d.money || 0; save.moneyAt = +d.moneyAt; Object.assign(save.paint, d.paint); save.home = d.home ?? save.home; } for (const k in d.own ?? {}) save.own[k] = 1; for (const k in d.jobs ?? {}) save.jobs[k] = Math.max(save.jobs[k] ?? 0, +d.jobs[k] || 0); if (ready) JB.applyOwned(); for (const k in d.log ?? {}) { const a = save.log[k], b = d.log[k]; if (!a || +b.cm > a.cm) save.log[k] = { n: Math.max(a?.n ?? 0, +b.n || 0), cm: +b.cm || 0, kg: +b.kg || 0 }; else a.n = Math.max(a.n, +b.n || 0); } for (const k in d.best ?? {}) { const v = +d.best[k] || 0; save.best[k] = SK.LOWER.has(k) ? Math.min(save.best[k] ?? 1e9, v || 1e9) : Math.max(save.best[k] ?? 0, v); } for (const k in d.stat ?? {}) save.stat[k] = Math.max(save.stat[k] ?? 0, +d.stat[k] || 0);
  if (settings) { Object.assign(save.opt, d.opt); if (save.opt.pace === 'Relaxed') save.opt.pace = 'Easy'; for (const k in look) if (Number.isFinite(d.look?.[k])) look[k] = d.look[k]; applyLook(); }
}
G.onSound = XBX.sound; G.onPrize = n => JB.pay(n); G.jump = PL.teleport;
G.onRestart = () => { sent = -1e9; keep(true); }; G.wipe = () => { OW.wipe(); G.climb.sta = PL.staMax(); }; G.onFresh = () => { sent = -1e9; keep(true); PL.teleport(-31, 63, Math.PI); G.say('You have $0 and two good feet. Tap the briefcase for a job, then buy your first ride.'); };
let had = false; try { const d = JSON.parse(localStorage.getItem(KEY)); had = !!d; merge(d, true); } catch { }
(async () => { try { const [db, user] = await Promise.all([window.claude?.use?.('db'), window.claude?.use?.('user')]); if (!db || !user) return; const id = await user.id(); if (!id) return; const doc = db.doc(`data/users/${id}/progress`), s = await doc.get(); if (s.exists) merge(s.data(), !had); cloud = doc; G.dirty = true; } catch { } })();
function keep(force) { if (!G.dirty && !force) return; G.dirty = false; const d = pack(); try { localStorage.setItem(KEY, JSON.stringify(d)); } catch { } if (cloud && performance.now() - sent > 15000) { sent = performance.now(); cloud.set(JSON.parse(JSON.stringify(d))).catch(() => { }); } else if (cloud) G.dirty = true; }
setInterval(() => { try { keep(); } catch { } }, 4000); addEventListener('pagehide', () => keep(true)); document.addEventListener('visibilitychange', () => { if (document.hidden) keep(true); });

/* ---------- title ---------- */
const bal = vehicles.filter(v => v.type === 'balloon'), pl = first('plane');
function titleScene() { G.mode = 'title'; PL.rider.visible = false; [[-75, 78, 95], [110, 95, 60], [60, 70, -130]].forEach(([x, y, z], i) => { const b = bal[i]; b.x = x; b.y = y; b.z = z; b.obj.g.position.set(x, y, z); }); }
function titleTick(dt) { const a = -G.t * .32; pl.obj.g.position.set(Math.cos(a) * 125, 84 + Math.sin(a * 2) * 6, Math.sin(a) * 125); pl.obj.g.rotation.set(0, -a + Math.PI, .5); pl.obj.prop.rotation.z += dt * 40; bal.forEach((b, i) => { b.obj.g.position.y = b.y + Math.sin(G.t * .4 + i * 2) * 4; }); }
function start(place, at) {
  if (G.mode !== 'title') return; A.wake(); try { screen.orientation?.lock?.('landscape')?.catch?.(() => { }); } catch { } // where the phone allows it, no turning is needed
  bal.forEach(reset); reset(pl); $('#title').remove(); $('#hud').hidden = $('#pad').hidden = false; calm = performance.now() + 2500; G.p.set(-40, W.BASE, 69); PL.wear(null); G.cam.pitch = .2;
  if (at) { PL.teleport(at.x, at.z, at.yaw, at.y); if (at.gear) PL.wear(at.gear); } else UI.goTo(place); cd = 5; if (at) return;
  const money = Object.keys(OW.ABLE).some(k => save.own[k]) || save.eco === 0, broke = 'You have $0 and two good feet. Tap the briefcase for a job, then buy your first ride.', pad = XBX.XB.on, tip = (x, t, k) => G.say(pad ? x : coarse ? t : k);
  if (place === 'town') { if (save.home) JB.goHome(); else PL.teleport(-31, 63, Math.PI); tip(money ? 'Left stick to walk, RT to sprint, right stick to look. A jumps. Tap Y to ride, or hold Y to choose a vehicle.' : broke, money ? 'Drag the left side to walk, and hold Sprint to run. Tap Ride to get on, or hold it to choose a vehicle.' : broke, money ? 'WASD to walk, hold Shift to sprint, drag to look around. Tap F to ride, or hold F to choose a vehicle.' : broke); } if (place === 'lake') tip('Hold RT to skate. LT stops you.', 'Push the stick forward to skate. Pull back to stop.', 'W to skate, S to stop, A and D to turn.'); if (place === 'skitop') tip('Hold RT to set off. Turn across the slope or hold LT to slow down.', 'Push the stick forward to set off. Turn across the slope or pull back to slow down.', 'W to set off, A and D to turn, S to slow down.'); if (place === 'skate') tip('Tap RT to kick, and steer with the left stick. LB switches to trick mode.', 'Tap Kick to push off, and steer with the stick. Tap Trick mode when you’re ready to jump.', 'W to kick, A and D to turn. T switches to trick mode.'); if (place === 'summit') G.say('Walk up to the glider.'); if (place === 'field') G.say('Walk up to a balloon.'); if (place === 'tower') G.say('Walk off the diving board, then open your parachute.');
}
$('#post').onclick = e => { const b = e.target.closest('button'); if (b && !b.disabled) start(b.dataset.go); }; $('#bLook').onclick = () => UI.lookPanel(() => { tired = false; shadows(); });

/* ---------- loop ---------- */
let last = 0, slow = 0, frames = 0, calm = 1e9;
export function sim(dt) { UI.input(); FD.hold(); YE.seasonTick(dt); NI.nightTick(dt); if (G.mode === 'title') { G.t += dt; titleTick(dt); weather(dt, 1); PL.G.inp.hit = {}; return; } const n = dt > .024 ? 2 : 1; for (let i = 0; i < n; i++) { PL.step(dt / n); TS.tick(dt / n); JB.jobTick(dt / n); SN.slalomStep(dt / n); SW.swimTick(dt / n); HU.huntTick(dt / n); FR.fairTick(dt / n); CW.crewTick(dt / n); RC.raceTick(dt / n); RU.runTick(dt / n); SP2.slopeTick(dt / n); ST2.streetTick(dt / n); DF.driftTick(dt / n); FT.fitTick(dt / n); FD.foodTick(dt / n); if (save.eco !== 1 && !G.running && G.mode === 'foot' && !UI.isOpen() && !G.testing) { if (save.eco === 0) G.onEra(); else { save.eco = 1; G.dirty = true; } } if (G.paused) break; } }
const move = new THREE.Vector3(), here = {};
function breeze(dt) { // wisps only while you're in the air
  const m = G.mode, v = G.veh, up = m === 'fly' ? v.air || v.v > 8 : m === 'balloon' || m === 'chute' || m === 'fall' || m === 'kite' || (m === 'boat' && v.type === 'sail') || SKY.flyingBag(); if (m === 'fly') { windAt(v.x, v.y, v.z, here); move.set(Math.sin(v.yaw) * v.v + here.x, v.vy ?? 0, Math.cos(v.yaw) * v.v + here.z); } else if (m === 'chute' || m === 'fall' || m === 'hang') move.copy(G.vel); else move.set(0, 0, 0);
  blow(dt, up, G.p, move, m === 'balloon' || m === 'bunch' ? 60 : m === 'kite' ? 26 : m === 'boat' ? 14 : 34, cam.position, G.cam.yaw); SKY.skyTick(dt, cam.position); SEA.seaTick(dt, null, cam, post.fade); GOLF.golfTick(dt); const px = R.domElement.height / (2 * Math.tan(cam.fov * Math.PI / 360)); SN.snowTick(dt, cam, px); YE.seasonDraw(dt, cam, px); NI.nightDraw(cam);
}
export function draw(dt) { camera(dt); SPT.eye.copy(cam.position); UI.tags(cam); light(); pointer(); breeze(G.paused ? 0 : dt); post.render(scene, cam, ratio); }
function loop(t) {
  requestAnimationFrame(loop); if (document.hidden) { last = t; return; } const raw = (t - last) / 1000; last = t; if (raw <= 0) return; const dt = Math.min(raw, .05);
  XBX.poll(dt); if (!G.paused) sim(dt); UI.hud(dt); draw(dt); A.update(dt);
  if (raw < .5 && !G.paused && t > calm) { frames++; slow += raw; if (frames >= 50) { const f = slow / frames; frames = slow = 0; if (f > .027 && ratio > .8) { ratio = Math.max(.8, ratio * .84); size(); draw(0); } else if (f > .034 && ratio <= .8 && !tired) { tired = true; shadows(); } } }
}
function boot(d) {
  JB.applyOwned(); if (save.opt.year == null && save.opt.snow === 'Always') save.opt.snow = 'Sometimes'; SN.settle(); ready = true; if (save.opt.shadow === false) shadows(); titleScene(); UI.setMap(W.drawMap(1024)); $('#play').textContent = save.home ? 'Start at home' : 'Start in town'; { const has = { skitop: ['ski', 'board', 'sled'], skate: ['skate', 'bmx'], lake: ['ice'], tower: ['chute'], summit: ['glider'], field: ['balloon'] }; document.querySelectorAll('#post button').forEach(b => { const n = has[b.dataset.go]; b.disabled = false; b.hidden = !!n && save.eco !== 0 && !n.some(k => save.own[k]); }); }
  if (d && d.x !== undefined) start('town', d); requestAnimationFrame(t => { last = t; loop(t); });
}
const hot = window.claude?.hot; try { hot?.snapshot(() => G.mode === 'title' ? {} : { x: G.p.x, y: ['foot', 'roll', 'kite', 'golf'].includes(G.mode) ? G.p.y : undefined, z: G.p.z, yaw: G.yaw, gear: G.gear }); } catch { }
const go = d => { try { boot(d ?? {}); } catch (e) { console.error(e); $('#play').textContent = 'This browser can’t run the game'; } }; hot?.ready ? hot.ready(go) : go(hot?.data ?? {});
G.onTrickHud = trickHud;
window.EWW = { SR: SP2, NI, SX: ST2, DF, RU, YD, OW, ST, FT, FD, YE, NW, RC, MW, CW, FR, BJ, HU, AR, XBX, DS, SPT, PK, SW, GOLF, SN, JB, SEA, SKY, G, SK, WIND, PL, W, TS, UI, sim, draw, cam, look, applyLook, start, R };
