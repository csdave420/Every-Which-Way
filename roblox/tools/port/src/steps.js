// Comet Park jobs done out in the park, one step at a time: track mechanic and cleaner. From the web game's jobs.js.
import { clamp } from './core.js';
import { G } from './play.js';
import { J, JOBS, wage, cash, shift } from './jobs.js';
const len = L => { let d = 0, p = G.p; for (const s of L) { if (s.x === undefined) continue; d += Math.hypot(s.x - p.x, s.z - p.z); p = s; } return d; };
export function begin(id) {
  const D = JOBS[id]; J.on = id; J.D = D; J.i = 0; J.t = 0; J.late = false; J.wage = wage(id); D.start(); J.steps = D.steps(); J.limit = Math.round(len(J.steps) * 1.38 / D.speed + J.steps.length * 7 + 18); G.say(`${D.name}: ${cash(J.wage)}, more if you’re quick.`); G.sfx('chime');
}
export function stop(why) { J.on = null; G.target = null; if (why) G.say(why); }
export function jobTick(dt) {
  if (!J.on) return; J.t += dt; if (!J.late && J.t > J.limit) { J.late = true; G.say('You’re late. Finish anyway for part of the pay.'); G.sfx('bad'); }
  const a = J.steps[J.i], v = G.p, d = Math.hypot(v.x - a.x, v.z - a.z); J.say = a.say; G.target = a; let ok = a.t === 'stop' ? d < a.r && (!a.y || Math.abs(v.y - a.y) < 5) : Math.hypot(d, v.y - a.y) < a.r;
  if (a.hold && ok) { const n = Math.floor((a.h ?? 0) / .42); a.h = (a.h ?? 0) + dt; if (Math.floor(a.h / .42) > n) G.sfx('clicker'); ok = a.h >= a.hold; }
  if (!ok) return; G.sfx('tick2'); a.done?.(); if (++J.i >= J.steps.length) { const id = J.on, left = clamp(1 - J.t / J.limit), n = J.steps.length; stop(); shift(id, J.late ? .3 : clamp(.6 + left * .6), 0, `${n} steps done${J.late ? ', a little late' : ''}.`); }
}
