// What you can play at the sports park, and where you walk up to it.
import { spots, PARK, BASE, G, SP } from './sport.js';
import { soccerMatch, soccerPens } from './soccer.js';
import { hoopsGame, threes } from './hoops.js';
import { drill, fieldGoals } from './gridiron.js';
import { ballGame, derby } from './baseball.js';
import { discGolf, playFetch } from './disc.js';
import { match, round, trail, balloons, practice } from './archery.js';
export const MENU = {
  soccer: ['Soccer', PARK.soccer[0] - 14, PARK.soccer[1] - 25, [['Match', 'Four a side, two halves of 90 seconds', soccerMatch], ['Penalty shootout', 'Five each, and you go in goal too', soccerPens]]],
  hoops: ['Basketball', PARK.hoops[0] + 2, PARK.hoops[1] + 10.4, [['One on one', 'First to 11. Shots past the arc count 2', hoopsGame], ['Three-point contest', 'Five racks, 25 balls, 70 seconds', threes]]],
  football: ['Football', PARK.field[0] + 8, PARK.field[1] + 20.5, [['Two-minute drill', 'You’re the quarterback. Score all you can', drill], ['Field goals', 'Five kicks from 20 to 52 yards, with real wind', fieldGoals]]],
  baseball: ['Baseball', PARK.ball[0] - 7, PARK.ball[1] - 9, [['Three innings', 'Bat, then pitch, against a full team', ballGame], ['Home run derby', 'Ten swings at the fence', derby]]],
  disc: ['Frisbee', -205, -156, [['Disc golf', 'Nine baskets, par 27, real wind', discGolf], ['Fetch with Biscuit', 'Throw it far and he’ll chase it. The Frisbee is in your bag too', playFetch]]],
  archery: ['Archery', -317, -26, [['Olympic match', 'One on one at 70 m. First to 6 set points', match], ['Four distances', 'Three arrows each at 18, 30, 50 and 70 m', round], ['Target trail', 'Eight foam animals on the hillside. You judge the distance', trail], ['Balloon pop', 'One minute, as many as you can', balloons], ['Practice', 'Any distance, for as long as you like', practice]]],
};
export const BEST = { soccer: s => s.stat.wins ? `${s.stat.wins} ${s.stat.wins === 1 ? 'win' : 'wins'}, ${s.stat.goals ?? 0} goals` : '', hoops: s => s.best.threes ? `Best contest ${s.best.threes} points` : '', football: s => [s.best.drill ? `best drill ${s.best.drill}` : '', s.best.fieldgoal ? `longest kick ${s.best.fieldgoal} yards` : ''].filter(Boolean).join(', '), baseball: s => [s.best.derby ? `best derby ${s.best.derby}` : '', s.best.homer ? `longest ${s.best.homer} m` : ''].filter(Boolean).join(', '), archery: s => [s.best.arch12 ? `best round ${s.best.arch12} of 120` : '', s.best.arch3d ? `trail ${s.best.arch3d} of 176` : '', s.stat.bows ? `${s.stat.bows} ${s.stat.bows === 1 ? 'match' : 'matches'} won` : ''].filter(Boolean).join(', '), disc: s => [s.best.disc9 ? `best round ${s.best.disc9}` : '', s.best.fetch ? `longest catch ${s.best.fetch} m` : ''].filter(Boolean).join(', ') };
for (const id in MENU) { const [name, x, z] = MENU[id]; spots.push({ x, z, y: BASE, r: 5, label: name, on: () => !SP.on, go: () => G.onPark?.(id) }); }
spots.push({ x: PARK.gate[0] - 7, z: PARK.gate[1], y: BASE, r: 6, label: 'Sports park', on: () => !SP.on, go: () => G.onPark?.() });
export const play = (id, i) => G.locked?.(id) ? G.onNeed(id) : MENU[id]?.[3][i]?.[2]();
