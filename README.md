# Everything Alpha

A cel-shaded 3D open-world game that runs in a web browser. It was called Every Which Way until December 31, 2026, and the web game still shows that name. It works by touch, with a keyboard and mouse, or with an Xbox controller.

![Cycling across the island in fall](docs/screenshot.png)

Play it here: https://claude.ai/artifact/XooXy2CTRcK6WxFUChsA16

There is also a [Roblox version](https://github.com/csdave420/Everything-Alpha-Roblox), which has its own repository. New work goes into that one.

## What you can do

- **Ride:** bicycle, BMX, skateboard, roller skates, inline skates, ice skates, skis, snowboard and sled, with a ride mode and a trick mode
- **Drive, sail and fly:** cars, trucks, motorcycles, trains, boats, submarines, planes, gliders, hang gliders and hot air balloons, plus parachutes and kites
- **Explore:** climb almost anything with a stamina bar, swim, dive and fish
- **Play:** golf, mini putt, soccer, basketball, football, baseball, Frisbee, disc golf, archery, hunting and bungee jumping
- **Visit Comet Park:** ride the rides, play the midway games or work a shift
- **Do tricks:** two-minute skateboard and BMX runs with combos, grinds, manuals and specials
- **Race:** skis and snowboards down Thunder Run, and cars and motorcycles through the streets at night
- **Drift:** slide a car anywhere, or take on three drift events
- **Get on:** start with $0, then use jobs, licence tests, skill trees and stores to buy abilities, better models and homes
- **Look after yourself:** health, stamina, food and an overall Stats screen
- **Play together:** see friends live, chat, race them on four courses, compare scores, or pass one device around
- **Watch time pass:** 20 minutes of day, then 20 of night, through spring blossom, summer, fall leaves and a snowy winter

## Host it yourself

There is nothing to build. You need [Node.js](https://nodejs.org) 18 or newer, and nothing else.

- **Windows:** double-click `start-server.bat`
- **Mac and Linux:** run `node server.mjs`

Then open http://localhost:8000. The server window also shows the address for other players on your network. Each player opens that address, taps the Together button (two people), picks a name and taps **Go online**.

To chat, press Enter or tap the speech bubble. Messages reach everyone who is online, and they also show in the server window, so whoever runs the server can read them. A player can mute another one in the Together panel.

| Option | What it does |
| --- | --- |
| `--port 8001` | Uses another port. The default is 8000. |
| `--players 50` | Changes how many can join. The default is 32. |
| `--data folder` | Saves the leaderboard somewhere else. The default is the `data` folder. |

For players outside your network, open the port on your router or server and give them your public address.

An ordinary web server, such as Caddy or `python3 -m http.server`, still runs the game for one player. It can't connect players to each other, so multiplayer and the shared leaderboard need `server.mjs`. If you put the game behind another web server, have it pass web sockets through as well.

You need to be online, because three.js 0.160.1 and the fonts load from the web. Each player's progress is saved in their own browser. Cloud saves need the claude.ai version.

### In AMP

[AMP](https://cubecoders.com/AMP) is a web panel for game servers. This repository has a template for it, for AMP on Linux and on Windows. It has been installed, updated and restarted in AMP 2.8 on Ubuntu. AMP on Windows has not been tried yet.

1. In AMP, open Configuration > Instance Deployment. Under Configuration Repositories, add `csdave420/Every-Which-Way:main`, then click Fetch Latest.
2. Create an instance and choose **Everything Alpha**. AMP may list it as "csdave420-alpha / Everything Alpha".
3. Open the instance, click **Update**, then **Start**. The update downloads the game and Node.js.
4. Open the address on the instance's Status page, and give it to your friends.

**Update the game:** stop the instance, click Update, then Start. With "Latest version" set in the instance's Updates settings, AMP gets the newest build from here. The leaderboard stays. Anyone who is playing reconnects, and the game tells them to refresh the page.

The console shows who joins and leaves and what they write in the chat. The player limit is in the instance's settings.

**Already running it in AMP's Node.js App Runner?** In its Download settings, set App Download Type to Download URL, and App Download Source to `https://github.com/csdave420/Every-Which-Way/raw/main/builds/latest/EverythingAlpha.zip`. Update then works the same way.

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
| `js/season.js`, `night.js`, `snow.js`, `wind.js`, `sky.js` | Seasons, night, snow, wind, and light flying gear |
| `js/water.js`, `swim.js` | Boats, fishing, diving, submarines and swimming |
| `js/jobs.js`, `own.js`, `store.js`, `till.js` | Jobs, money, buying abilities, and the stores |
| `js/food.js`, `meal.js`, `fit.js` | Health, food stands and the Stats screen |
| `js/yard.js`, `runs.js`, `trickui.js` | The Yard skate park and trick runs |
| `js/slope.js`, `slopeui.js` | Ski and snowboard races and trick runs |
| `js/street.js`, `streetui.js` | Street races |
| `js/drift.js`, `driftui.js` | Drifting and drift events |
| `js/sport.js`, `park.js` | Shared sports code, with a file for each sport |
| `js/fair.js`, `midway.js`, `crew.js`, `counter.js` | Comet Park rides, games and jobs |
| `js/net.js`, `race.js`, `social.js` | Multiplayer, races and the leaderboard |
| `js/relay.js` | Connects a self-hosted copy to its game server |
| `js/chat.js` | Text chat |
| `server.mjs`, `start-server.bat` | The game server, and a Windows file that starts it |
| `builds` | The game and server as a download. `latest` is the one that AMP gets |
| `everything-alpha*`, `manifest.json` | The AMP template |
| `tools/build.sh` | Makes the download for a new version |

## Branches

`main` holds stable versions only. New work follows this [branching strategy](https://kb.osoyalce.com/pages/Git-Branching-Strategy/).
