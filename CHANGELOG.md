# Changelog

## 1.2.0 (2026-12-31)

### Added

- A game server, `server.mjs`, for hosting the game yourself. It serves the game, connects the players and keeps the shared leaderboard.
- `start-server.bat`, which starts it on Windows
- Text chat for players who are online. Press Enter or tap the speech bubble. Messages show on screen and above the speaker's head.
- A Mute button for each player in the Together panel
- Time passes: 20 minutes of day, then 20 minutes of night, with a sunset and a sunrise. Everyone on a server shares the same sky. Settings can still hold it at day or night.
- A template for the AMP panel, which gets each new version from here when you click Update
- After an update, the game tells players to refresh the page

### Fixed

- Multiplayer now works on a self-hosted copy. Before, it only worked on claude.ai.
- A self-hosted copy without the game server now says why friends can't join, and has a Try again button
- Taps in the Together panel no longer get lost while it refreshes
- On phones, the archery target no longer covers the Settings button

### Changed

- The README links to the Roblox version, which has its own repository

## 1.1.1 (2026-12-31)

### Changed

- The project is now called Everything Alpha. The game itself is unchanged.

## 1.1.0 (2026-12-31)

### Added

- Trick mode for the skateboard and BMX: two-minute runs at The Yard and the dirt jumps, with combos, grinds, manuals, wallrides and specials
- Thunder Run, a downhill course for skis and snowboards, with races against five rivals, boost and trick runs
- Five street races for cars and motorcycles, with nitro, slipstream and traffic
- Drifting anywhere by car, and three drift events
- Night, with lit windows, street lamps and headlights
- Health, healing, food stands and hot dog carts
- An overall Stats screen
- Stores with faster models, and a button that resets the whole character

### Changed

- New players start with $0 and less stamina, and buy every ability except walking. Older saves can keep what they have or start over.
- Walking is the default, and sprinting uses stamina
- Everything you ride, drive or sail is faster than sprinting
- Jumping is one of the first skills in every tree that has it

### Fixed

- Prize tickets and lifetime totals no longer disappear after a reload

## 1.0.0 (2026-12-31)

First version kept on GitHub. The newest additions are:

- Four seasons, with blossom, fall leaves and bare winter trees
- Snow on low ground only in winter, while the mountains keep theirs all year
- Live multiplayer, races on four courses, a leaderboard, and pass and play
- Comet Park, an amusement park with rides, midway games and six jobs
- Bungee jumping, hunting and archery
- Fix: pressing F at a ride no longer takes your money without starting it
