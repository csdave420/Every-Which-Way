# Everything Alpha for Roblox

The island from the web game, rebuilt in Luau with the web game's own models, colours and ink outlines, and everything you can do there.

- `src/first`: the loading screen
- `src/shared`: rules and lists both sides use
- `src/server`: everything that decides something, such as money, licences, prizes and saving
- `src/client/Controllers` and `src/client/Modes`: controls, camera, screens and most ways of getting about
- `src/client/Web`: the sports, golf, archery, hunting, fishing, kites, bungee, train and Comet Park. The files in `Web/Games` are translated from `js` in the web game, so change those or `tools/port/patches.mjs` and run `tools/port/build.sh` rather than editing them
- `map`: the island, the vehicles and the character
- `models`: the models and pictures that were brought into Roblox
- `tools`: the scripts that make `map` and `models`
- `tests`: the whole game running against a stand-in engine

## Build

With [Rojo](https://rojo.space):

```
mkdir -p build
rojo build -o "build/Everything Alpha.rbxl"
```

Then open the file in Roblox Studio and press F5.

To save progress between visits, publish the game, then turn on Game Settings → Security → Enable Studio Access to API Services.

## Models and pictures

These were brought in with Studio's 3D importer, and `tools/ids.json` holds their Roblox ids. They are private to the account that brought them in, so publish the game from that account.

To use another account, bring in the files from `models` and `tools/pictures` again, put the new ids and sizes in `tools/ids.json`, and run the scripts that make `map`. The ids for pictures are also in `src/shared/Data/Pictures.luau`.

## Test

With [Lune](https://lune-org.github.io/docs), run several at once:

```
tests/run.sh t1 t2 "t7 golf"
```

They go from `t1` to `t11`. Some take a name to run one part:

- `t7 soccer`: one of the games
- `t8 car`: a practical licence test, driven properly
- `t9 rail`: a job, a shift or something from your bag
- `t11 map`: travel. Also `set`, `traffic`, `parked`, `title`, and `nell`, which only runs by name

They catch broken rules and errors. They can't show how the game looks or feels in Roblox itself.

## Trying things out

Type `/all` in chat in Studio to unlock every ride, skill and licence, with $100,000. Settings has a button for it too. The others are `/money 5000`, `/own`, `/licences`, `/xp car 900`, `/go air` and `/heal`.

To use them in a live game, add your user id to `TESTERS` in `src/shared/Config.luau`.

## Changing the island

The scripts in `tools` are written in Python and need numpy. The first line of each says what it makes. They read what was recorded from the web game, so run `tools/exports/unpack.py` first, which puts those files in `/tmp`.
