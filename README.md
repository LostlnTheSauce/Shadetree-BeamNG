# Shadetree

**Build a V8 by hand, put it in your car, and race it. A garage mod for BeamNG.drive.**

You get a home garage on West Coast USA and a Gavril Barstow. You take real parts off with real tools, work out what's wrong by looking and testing, fix it, then drive to the strip and see if it was worth it. There's no repair button.

![Shadetree's main menu](docs/images/title.jpg)

> **This is an early test version.** Things will break, and we want to hear about it. Multiplayer is experimental.

## Download and install

### [⬇ Download shadetree.zip](https://github.com/LostlnTheSauce/Shadetree-BeamNG/releases/latest/download/shadetree.zip)

You need BeamNG.drive 0.40 on a PC. The download is about 140 MB.

1. **Download the file above. Don't unzip it.** If your browser unzips it for you, download it again with another browser.
2. **Open your mods folder.** In the BeamNG launcher, choose **Manage User Folder**, then **Open in Explorer**. Open the **`current`** folder if you see one, then **`mods`**. If there's no `mods` folder, make one.
3. **Drag `shadetree.zip` into `mods`.** Leave it as a zip.
4. **Start BeamNG** and choose **Shadetree** in the main menu.
5. Choose **New game**, leave everything as it is, and press **Begin career**.

The first start takes longer while BeamNG prepares the parts.

**Don't see Shadetree in the menu?** Check that the file in `mods` is still called `shadetree.zip` and isn't a folder. Then turn off your other mods and try again. Still stuck? [Ask on Discord](https://discord.gg/3tEN8eZKkC).

**To update:** close BeamNG and replace the old `shadetree.zip` with the new one. Your garages are kept, but [back them up](#back-up-your-garage) first.

**To remove it:** delete `shadetree.zip` from `mods`. Your BeamNG game files are never changed.

![Starting From Scratch: a bare block and shelves full of parts](docs/images/welcome.jpg)

## What it is

Shadetree is about owning one old car and doing the work yourself. You build the engine, find out why it runs badly, fix it, tune it, and race it. When something goes wrong, you get what you can see, hear and measure. Working out the cause is up to you.

You don't need to know engines to start. Start with **From Scratch**, press **Esc** any time to see the next step, and use the shop manual next to the laptop. If you want to be walked through it, set **Workshop help** to **Apprentice**.

### Ways to start

| Start | What you get |
|---|---|
| **From Scratch** (recommended) | A bare engine block and every stock part. Build the V8, put it in the car and hear it start for the first time. You learn where everything goes, which helps a lot when you have to take it apart later. |
| **Rough Runner** | A Barstow that starts and drives, but doesn't run worth a damn. What's wrong is different every new game. Track it down, fix it, then take it racing. |
| **Uncle Vic's Barstow** | It hasn't started in nine years, and the whole car has aged with it. Bring it back to life, then make it safe to drive. You get paid for reaching goals along the way. |
| **Sandbox** | From Scratch with $500,000. Buy whatever you like and play with everything. |

![The New game menu](docs/images/newgame.jpg)

### How deep it goes

- **The engine comes apart down to the bare block.** Crank, bearings, rods, pistons, rings, cam, lifters, pushrods, rockers, valves, springs and gaskets are separate parts. You choose the tool and the size, and turn the bolts yourself.
- **Wear is tracked part by part.** Each cylinder has its own rings, piston, rod bearing, valve seats, springs, plug and lifters. One bad cylinder can hide among seven good ones.
- **You diagnose it like a real car.** Read the spark plugs, look at the smoke, check the dipstick and compare how far the rockers move. There's a compression tester, leak-down tester, vacuum gauge, fuel pressure gauge, multimeter, stethoscope and timing light.
- **Causes have effects.** A clogged fuel filter can make the engine run lean, and running lean hurts pistons. Over-revving can bend pushrods. Keep driving on a small problem and it can become a big one.
- **Tuning is hands-on.** Turn the carb's mixture screws, change jets, and loosen the distributor to set the timing. Then see on the dyno what you gained or lost. A big cam really does give up low-end power.
- **Lots of ways to build it.** Carbs, intakes, cams, heads and exhaust, plus fuel injection, turbos, a blower and nitrous.
- **The rest of the car counts too.** Wheels, hubs, brakes, axle, gearbox and body panels come off. Use the jack and stands, the creeper or a lift. Crash it, and you have bodywork to do.
- **There's a town outside.** Buy parts and project cars on the laptop, pull used parts at the junkyard, and race at Alder drag strip against rivals who show up in real cars.

The numbers are made for the game. Please don't build a real engine from them.

## Your first 15 minutes

1. Choose **New game → From Scratch**, leave everything as it is, and press **Begin career**.
2. You're in front of a bare engine block on a blue stand. Look at the silver crossbar and press **E** to flip it over.
3. Press **Esc** if you want to see the next step.

Building it first makes the other two starts easier, because you'll know what you're looking at.

## Controls

Press **F1** in the garage to see every key.

| Key | What it does |
|---|---|
| **E** | Pick up, fit, set down, open |
| **Mouse wheel** | Turn a bolt, or turn the part you're holding |
| **Tab** | Toolbox |
| **Q** | Lean over the engine |
| **Alt + I** (hold) | Look closely |
| **G** | Drop the part or put the tool away |
| **Shift + P** | Phone: map, messages, tow truck |
| **Esc** | Pause, save, quit |

## Get help or say hi

**[Join the Shadetree Discord](https://discord.gg/3tEN8eZKkC)** if you're stuck, want someone to play with, or want to show off your car. There's a button for it in the mod's main menu too.

## Help us test

You don't need to know engines. If you've never built one, your feedback is worth the most.

Play for a while without asking for tips. Then open the **Issues** tab, press **New issue**, and pick **"I played it"** or **"Something broke"**. The best answers are about where you got stuck, what you expected to happen, and when you wanted to quit.

## Playing with a friend (experimental)

Up to three players can share a garage. **Everyone needs the same version.** Choose **Multiplayer** in the menu.

- On the same home network, open garages show up by themselves.
- Over the internet, the host's router has to let in TCP port 4460. This hasn't been tested between two homes yet.
- **Set a password, and only play with people you trust.** There's no cheat protection.
- The host's save holds everyone's car. When the host leaves, the session ends.

## Known problems

- Picking up and placing parts can be fiddly.
- In a crash with a friend, the two screens can disagree for a moment.
- Multiplayer has only been tested with two copies of the game on one PC.
- Only the Barstow, and only West Coast USA, for now.

## Back up your garage

Saves are in your BeamNG user folder, under `settings`, in files starting with `shadetree`. Copy them somewhere safe before you update. An older version may not open a newer save.

## Want to change it?

Go ahead. See [CONTRIBUTING.md](CONTRIBUTING.md), whether you edit by hand or with AI.

## License and credits

[MIT](LICENSE): use it, change it and share it, as long as you keep the license text. See [CREDITS.md](CREDITS.md).

Shadetree is a fan-made mod. It isn't made or endorsed by BeamNG GmbH. BeamNG.drive and its cars, maps and names belong to BeamNG GmbH and aren't covered by this license.
