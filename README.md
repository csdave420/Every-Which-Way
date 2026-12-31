# Every Which Way

A cel-shaded 3D open-world game that runs in a web browser. It works by touch, with a keyboard and mouse, or with an Xbox controller.

![Cycling across the island in fall](docs/screenshot.png)

Play it here: https://claude.ai/artifact/XooXy2CTRcK6WxFUChsA16

## What you can do

- **Ride:** bicycle, BMX, skateboard, roller skates, inline skates, ice skates, skis, snowboard and sled, with a ride mode and a trick mode
- **Drive, sail and fly:** cars, trucks, motorcycles, trains, boats, submarines, planes, gliders, hang gliders and hot air balloons, plus parachutes and kites
- **Explore:** climb almost anything with a stamina bar, swim, dive and fish
- **Play:** golf, mini putt, soccer, basketball, football, baseball, Frisbee, disc golf, archery, hunting and bungee jumping
- **Visit Comet Park:** ride the rides, play the midway games or work a shift
- **Get on:** licence tests, skill trees, jobs, money, vehicles and homes
- **Play together:** see friends live, race them on four courses, compare scores, or pass one device around
- **Watch the year turn:** spring blossom, summer, fall leaves and a snowy winter

## Run it on your own computer

There is nothing to build. The game needs a small web server, because browsers don't load modules straight from a folder.

```
python3 -m http.server 8000
```

Then open http://localhost:8000.

You need to be online the first time, because three.js 0.160.1 and the fonts load from the web. A copy that you run yourself saves progress in that browser only. Live multiplayer, the shared leaderboard and cloud saves need the claude.ai version. Racing the clock and pass and play work everywhere.

## Where things are

| File | What it holds |
| --- | --- |
| `index.html` | Page, styles and buttons |
| `js/main.js` | Start-up, game loop, saving and drawing |
| `js/core.js` | Shared helpers and the cel-shading materials |
| `js/world.js` | The island: ground, roads, rail, town and trees |
| `js/play.js` | Walking, climbing, riding, driving and vehicles |
| `js/ui.js`, `wheel.js`, `xbox.js` | Buttons, panels, map, vehicle wheel and controller |
| `js/skills.js`, `tests.js`, `questions.js` | Skill trees and licence tests |
| `js/season.js`, `snow.js`, `wind.js`, `sky.js` | Seasons, snow, wind, and light flying gear |
| `js/water.js`, `swim.js` | Boats, fishing, diving, submarines and swimming |
| `js/jobs.js` | Jobs, money and the shop |
| `js/sport.js`, `park.js` | Shared sports code, with a file for each sport |
| `js/fair.js`, `midway.js`, `crew.js`, `counter.js` | Comet Park rides, games and jobs |
| `js/net.js`, `race.js`, `social.js` | Multiplayer, races and the leaderboard |

## Branches

`main` holds stable versions only. New work follows this [branching strategy](https://kb.osoyalce.com/pages/Git-Branching-Strategy/).
