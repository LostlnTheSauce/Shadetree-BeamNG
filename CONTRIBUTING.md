# Changing Shadetree

You can do whatever you like with your own copy. If you'd like a change to become part of the official version, send it in and the owner decides.

## Make your own version

1. Press **Fork** at the top of the GitHub page. That gives you your own copy. Nothing you do there affects the original.
2. Change files in `mod/`. That folder is the whole mod.
3. Run `pip install numpy pillow` once, then `python build.py`. It makes `dist/shadetree.zip`. Don't zip `mod/` by hand: the build adds the surface textures' coordinates to the models.
4. Put that ZIP in your BeamNG `mods` folder. Keep only one Shadetree ZIP there, and back up your saves first.

To offer a change back, open a **pull request** from your fork. Say what you changed, why, and how you tried it in the game. Small changes are easiest to accept. Please open an issue before starting something big.

## Editing with AI

1. Download your fork and open the folder in your AI coding tool. It should read [AGENTS.md](AGENTS.md), which holds the rules for this project.
2. Ask for one change at a time, in plain words.
3. **Always try it in the game yourself.** Passing tests don't tell you whether it feels right.
4. Say in the pull request that you used AI. That's fine here: most of this mod was made that way.

## What fits the mod

- Do the work a real person would do in a home garage. No repair buttons or shortcuts.
- Let players work out what's wrong. Don't tell them, but always leave a way to find out.
- Your own car comes first. Keep it easy to enjoy in 15 minutes.
- Only send in work you made or have the right to share. No BeamNG files, no parts from other mods, no music or sounds you don't have rights to.
- By sending in a change, you agree it can be shared under the [MIT license](LICENSE).

## Where things are

| Folder | What's in it |
|---|---|
| `mod/` | The mod itself. This becomes the ZIP. |
| `mod/lua/ge/extensions/shadetree/` | Garage, parts, tools, saves, money, multiplayer |
| `mod/lua/common/` | Shared pieces |
| `mod/lua/vehicle/extensions/` | What runs inside the car |
| `mod/ui/modModules/shadetree12/` | Menus, phone, laptop and on-screen text |
| `mod/art/`, `mod/vehicles/` | Models, sounds and car parts |
| `art-source/` | Scripts and Blender files that made the art. You don't need them to build the ZIP. They're kept as a record; some expect files that aren't here. |
| `tests/` | Quick checks that run without the game |
| `docs/WorkshopPrinciples.md` | How the garage should feel |

Files and folders named `shadetree_grant` keep that name on purpose. Renaming them would break saves.

## Running the checks

```
pip install lupa numpy pillow
python run_tests.py
```

Some checks read a few files from your own BeamNG install. In a command prompt in this folder, make a link called `beamng` that points to it (change the path to yours):

```
mklink /J beamng "C:\Program Files (x86)\Steam\steamapps\common\BeamNG.drive"
```

`tests/ingame/fresh.ps1` starts BeamNG with an empty profile, begins a new game, saves and reloads it. It doesn't touch your own saves.
