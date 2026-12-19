# Little Fire Truck Adventures

A gentle, complete 3D side-scrolling fire-truck sandbox made for a three-year-old.
Drive an enormous toy fire engine through an endless procedural city, spray water
(or bubbles) at everything, put out cheerful little fires, and discover what each
button does. There is no way to lose, no score, no timer and nothing to read.

Built with **Godot 4.8** and **GDScript**. Every model, material and sound in the
game is generated procedurally at runtime - there are no external assets, no
accounts, no analytics and no network access of any kind.

---

## Requirements

| | |
|---|---|
| Engine | Godot **4.8** (standard build, no .NET needed) |
| Primary OS | Linux (tested target) |
| Secondary OS | macOS |
| Controller | PlayStation 4 DualShock 4, USB or Bluetooth (any standard gamepad works) |
| Keyboard | Full keyboard fallback for development and testing |
| GPU | Anything that runs Godot's **Compatibility** (OpenGL 3.3) renderer |

The project uses the **GL Compatibility** renderer on purpose: it runs on modest
hardware, on integrated GPUs and on older machines, and it keeps a stable 60 FPS.

---

## Running the game

### From a fresh clone

`.godot/` is gitignored, so a fresh clone needs one import pass before the game
will run from the command line. Without it you will see errors like
`Identifier "MeshFactory" not declared in the current scope` - Godot has not
built its global script-class cache yet.

```bash
git clone git@github.com:jammaloo/little-fire-truck-adventures.git
cd little-fire-truck-adventures

godot --headless --path . --editor --quit   # one-time import / class cache
godot --path .                              # play
```

On macOS with the app bundle, replace `godot` with
`/Applications/Godot.app/Contents/MacOS/Godot`.

Opening the project in the editor once does the same thing.

### From the editor

```bash
godot --path . --editor      # open the project, press F5
```

### Directly, without the editor

```bash
godot --path /path/to/LittleFireTruck
```

On macOS with the app bundle:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /path/to/LittleFireTruck
```

The game launches straight into the playable world, outside a fire station, on a
sunny morning, with a small fire already burning nearby.

### Useful command-line flags (development)

Args after `--` are passed to the game:

```bash
godot --path . -- --shot=res://screenshot.png --quit-after-shot   # capture a frame
godot --path . -- --autotest                                      # drive + spray automatically
godot --path . -- --firetest                                      # park and extinguish a fire
godot --path . -- --night                                         # start at night
godot --path . -- --rain                                          # start raining
godot --path . -- --menu                                          # open the parental menu
godot --path . -- --mousetest                                     # verify mouse aiming
```

---

## Controls

See [CONTROLS.md](CONTROLS.md) for the full reference. The short version:

| DualShock 4 | Action |
|---|---|
| Left stick | Drive left / right (push further = faster) |
| Right stick | Aim and spray water - release to stop |
| Mouse | Aim the hose at the cursor (full 360°, last device used wins) |
| Cross | Raise / lower the ladder |
| Circle | Honk the horn |
| Square | Toggle the siren |
| Triangle | Toggle the emergency lights |
| L1 | Ring the bell |
| R1 | Toggle bubble mode |
| L2 | Brake |
| R2 | Turbo boost (hold) |
| D-pad up / down | Zoom in / out |
| D-pad left / right | Previous / next paint colour |
| Options | Pause and parental settings |

Mouse aiming works too: the cannon points from the truck towards the cursor and
the hose runs while the mouse moves or the left button is held.

Keyboard equivalents: `A`/`D` or arrows to drive, `I`/`J`/`K`/`L` to aim,
`Space` ladder, `H` horn, `Y` siren, `G` lights, `B` bell, `N` bubbles,
`Shift` brake, `T` turbo, `E`/`Q` zoom, `Z`/`X` colour, `Esc`/`P` pause.

Every action is registered at runtime in `scripts/core/input_manager.gd`, so the
mapping can be changed in one place without touching `project.godot`.

---

## What is in the game

**The truck.** A detailed procedural North-American fire engine: red bodywork with
white and silver detailing, chunky tyres with rounded arches, a glass cab with a
little firefighter visible inside, mirrors, hose reels, lockers, roof beacons, a
rotating water cannon, a telescoping ladder, brake and reversing lights, a bell and
a badge. Wheels spin with speed, the body leans under acceleration and braking, it
vibrates gently at idle, and it performs an animated U-turn after ~1.5 s of
sustained reversing.

**The water cannon.** The right stick aims in *screen* space, so the stream always
goes where the child pushed regardless of camera angle or which way the truck
faces. Droplets are pooled ballistic bodies with a real gravity arc, solved so the
stream lands on the point being aimed at. Impacts create splashes, secondary
droplets, fading wet patches, puddles and occasional rainbows. Bubble mode floats
iridescent bubbles that pop on contact and trigger the same interactions.

**Interactive scenery.** Flower beds grow and change colour, dirty cars are washed
clean, pinwheels spin, ducks quack and waddle, pedestrians open umbrellas, beach
balls are pushed around, trees shake and drop leaves, and windows sparkle clean.
All of it resets over time so it can be enjoyed again.

**Firefighting.** Fires burn on houses, shops, bins, trees, cars, barns, haystacks,
warehouses and containers. Each flame shrinks over ~2.5 s of spraying, keeps its
progress if you stop, and produces steam and sizzle. Putting out every flame
triggers confetti, stars, sparkles and a jingle. New emergencies appear every
10-15 seconds ahead of the player; if you drive past one, a second fire engine
arrives to help.

**The city.** Ten districts - downtown, suburbs, shopping, park, construction,
harbour, countryside, industrial, zoo and fire station - streamed in 40 m chunks
that are generated deterministically from their index, so the world is identical
every time you return and works in both directions forever.

**A living world.** Two-way traffic that pulls over for the siren, pedestrians who
wave and open umbrellas, dogs, ducks, birds, boats, windmills, cranes and more.

**Day and night.** A continuous 15-minute cycle with sunrise, golden evening,
sunset and a bright blue moonlit night. Windows and street lamps light up at night.

**Weather.** Sunshine, clouds, light rain (with puddles and umbrellas) and soft
snow, transitioning gradually. Never severe.

**Sound.** Every sound - engine, water, horn, bell, siren, quacks, crackles,
sizzles, jingles and the background music loop - is synthesised from maths at
startup by `scripts/core/audio_synth.gd`. Separate Music / SFX / Siren buses.

**Parental menu.** Options opens a pause menu with volume sliders, stick
sensitivity and dead zone, aim assistance, driving speed, emergency frequency,
camera zoom, day/night and weather toggles, reduced flashing, fullscreen, and
hold-to-confirm restart and quit. Preferences are saved to `user://`.

---

## Exporting

Export presets for **Linux** and **macOS** are included in `export_presets.cfg`.

1. Open the project in the editor.
2. **Project → Export…**
3. Pick *Linux* or *macOS*, choose an output path and press **Export Project**.

You need the matching export templates installed
(**Editor → Manage Export Templates…**). The presets export the whole project as a
single `.pck`-embedded executable:

| Platform | Output |
|---|---|
| Linux | `build/linux/LittleFireTruck.x86_64` |
| macOS | `build/macos/LittleFireTruck.app` |

If your Godot version reports unknown preset options, open **Project → Export…**,
re-select the platform and press **Export** once - the editor will rewrite
`export_presets.cfg` with the options it expects.

---

## Project layout

```
project.godot                  engine config, autoloads, display, renderer
scenes/Main.tscn               the single entry scene (everything else is built in code)
scripts/
  main.gd                      builds and wires every system
  core/
    settings_manager.gd        parental preferences, saved to user://
    input_manager.gd           runtime input map (DualShock 4 + keyboard)
    audio_manager.gd           pooled players, buses, procedural generation queue
    audio_synth.gd             every sound and the music loop, synthesised
    mesh_factory.gd            rounded-box generator, primitives, material cache, blob shadows
    game_manager.gd            pause, restart, system registry
  truck/
    fire_truck.gd              driving, reversing, U-turns, turbo, buttons
    fire_truck_visuals.gd      the procedural model and its animation
    water_cannon.gd            screen-space aiming + ballistic solve
    ladder.gd                  telescoping ladder
  gameplay/
    water_system.gd            pooled droplets, bubbles, splashes, puddles, rainbows
    water_interaction_system.gd spatial hash of everything water can touch
    water_interactive.gd       base class for interactive props
    flame.gd / fire_controller.gd / emergency_manager.gd / assistant_truck.gd
    celebration_manager.gd     confetti, stars, jingles
    flower_bed.gd, pinwheel.gd, duck_prop.gd, beach_ball.gd, tree_prop.gd,
    washable_car.gd, dirty_window.gd
  world/
    world_generator.gd         chunk streaming, floating origin
    world_chunk.gd             ground, road, collision, fire sites
    district_generator.gd      the ten districts
    prop_factory.gd            every building, vehicle, animal and prop
    traffic_manager.gd, pedestrian.gd, pedestrian_manager.gd
  fx/
    day_night_manager.gd, weather_manager.gd
  camera/camera_controller.gd
  ui/
    hud.gd, controller_demo.gd, parental_menu.gd
```

---

## Tuning

Most gameplay values are constants at the top of the relevant script:

| Value | File |
|---|---|
| Top speed, acceleration, U-turn timing, turbo | `scripts/truck/fire_truck.gd` |
| Water speed, gravity, splash radius, emission rate | `scripts/gameplay/water_system.gd` |
| Time to extinguish a flame | `scripts/gameplay/flame.gd` (`EXTINGUISH_TIME`) |
| Emergency frequency | `scripts/gameplay/emergency_manager.gd` |
| Camera distance and zoom limits | `scripts/camera/camera_controller.gd` |
| Chunk length and streaming distance | `scripts/world/world_generator.gd` |
| Day length, weather | `Settings.day_length`, `scripts/fx/weather_manager.gd` |

Parent-adjustable values live in `scripts/core/settings_manager.gd` and are exposed
in the parental menu.

---

## Performance notes

* Meshes and materials are cached and shared; nothing is generated per frame.
* Water droplets, splashes and wet patches are pooled and reused.
* The city streams in 40 m chunks, three ahead and two behind.
* Only the three nearest fires keep a dynamic light.
* A floating origin shifts the world every 8 km so precision never degrades.
* Measured on an Apple M1 at 1280x720: ~2400 nodes, ~500 draw calls, 90-100 FPS
  with the water running, stable over a 1400-frame run with no growth in node or
  object counts.

---

## Known limitations and what still needs hardware testing

* **Controller testing on a physical DualShock 4 has not been performed in this
  environment.** The mapping follows Godot's standard SDL gamepad layout
  (Cross = button 0, Circle = 1, Square = 2, Triangle = 3, L1 = 9, R1 = 10,
  Options = 6, D-pad = 11-14, L2/R2 = axes 4/5). Please verify on real hardware and
  adjust `scripts/core/input_manager.gd` if your controller reports differently.
* **Bluetooth reconnection** relies on the OS and Godot's `joy_connection_changed`;
  actions are device-agnostic (`device = -1`) so a reconnecting pad should work
  without a restart, but this has not been verified on physical hardware.
* **Real-time shadows** are disabled. Godot's Compatibility renderer blends
  shadow-casting lights in sRGB space, which washed the scene out badly, so every
  object uses a soft procedural blob shadow instead. This is a deliberate art and
  performance choice, not an oversight.
* **Audio has not been listened to** in this environment (headless capture only).
  Levels are set conservatively and every sound is rate-limited, but please check
  the mix on real speakers.
* The **fire station garage doors do not open** and the **elevated train** from the
  downtown brief is not implemented; the fire station is a detailed static building
  with parked engines and waving firefighters.
* **Kitten rescues and other emergency types** are intentionally not implemented;
  the emergency system is structured so they can be added later.
* The city is deterministic per chunk index but **interaction state is not
  persisted across a restart** (washed cars and grown flowers reset when the world
  reloads).
