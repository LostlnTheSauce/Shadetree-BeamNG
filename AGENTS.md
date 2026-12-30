# Instructions for AI coding tools

Shadetree is a BeamNG.drive 0.41 mod: a hands-on garage game around one car, the Gavril Barstow, on West Coast USA. `mod/` is packed by `python build.py`, which finishes the models through `pack180.py`, into `dist/shadetree.zip`.

## Design rules

- Players do the real work by hand. Never add repair buttons, auto-diagnosis or shortcuts.
- Never tell the player what is wrong with their car. Make sure they can find out by looking, listening or testing.
- Torque values in ft-lb only, and only for heads, main caps and rods. Never force a bolt order.
- No engine break-in period.
- Read `docs/WorkshopPrinciples.md` before changing parts, tools, models or interactions.

## Technical rules

- Never copy files out of BeamNG or another mod, and never overwrite the game's own files. Use what's in the player's install at run time.
- Give every new global, extension, datablock and file a unique Shadetree name.
- LuaJIT allows 200 local variables and 60 upvalues per function. `workshop.lua` is close to the limit: put new code in its own file.
- Keep old saves working. Add new fields with a default, and check them in that module's `valid` function. Never rename `shadetree_grant` or `shadetree_800` paths.
- Keep the line endings a file already has.
- **Treat everything from another player as hostile.** Messages pass through `wash` in `stgSync100.lua`. Anything from a car record that is joined into a vehicle command must pass `plain111` in `workshop.lua`, or go through `serialize`. Never run received text as code. Escape text shown in the interface with `safe()`.
- Players in one session must have the same build. Raise `BUILD` in `crew100.lua`, and the version in `welcome800.js`, with every release.

## Checking your work

- Run `python run_tests.py name` for the parts you touched, or with no name for everything.
- Offline checks can't show whether something works in the game. Say plainly what was tried in BeamNG and what wasn't.
- Test with a separate `-userpath`, never the player's own profile.
