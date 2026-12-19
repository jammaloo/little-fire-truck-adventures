# Controller reference

Primary controller: **PlayStation 4 DualShock 4** (USB or Bluetooth).
Any standard gamepad works through the operating system's normal controller
support - the mapping below uses Godot's standardised SDL layout.

All actions are created at runtime in `scripts/core/input_manager.gd`.
Actions are device-agnostic (`device = -1`), so a controller can be unplugged and
reconnected without restarting the game.

## DualShock 4 layout used by Godot

| Physical control | Godot button / axis |
|---|---|
| Cross (X) | button 0 (`JOY_BUTTON_A`) |
| Circle (O) | button 1 (`JOY_BUTTON_B`) |
| Square | button 2 (`JOY_BUTTON_X`) |
| Triangle | button 3 (`JOY_BUTTON_Y`) |
| Share | button 4 |
| PS button | button 5 |
| Options | button 6 (`JOY_BUTTON_START`) |
| L3 / R3 (stick clicks) | buttons 7 / 8 |
| L1 | button 9 (`JOY_BUTTON_LEFT_SHOULDER`) |
| R1 | button 10 (`JOY_BUTTON_RIGHT_SHOULDER`) |
| D-pad up / down / left / right | buttons 11 / 12 / 13 / 14 |
| Left stick X / Y | axes 0 / 1 |
| Right stick X / Y | axes 2 / 3 |
| L2 / R2 triggers | axes 4 / 5 |

## Game actions

| Action name | DualShock 4 | Keyboard | What it does |
|---|---|---|---|
| `drive_left` / `drive_right` | Left stick X | `A` `D`, `←` `→` | Drive. Analogue: further = faster. |
| `aim_left/right/up/down` | Right stick | `J` `L` `I` `K` | Aim and spray. Release to stop. |
| *(mouse)* | — | move mouse / hold left button | Aim the hose at the cursor (see below) |
| `ladder` | Cross | `Space` | Raise / lower the ladder |
| `horn` | Circle | `H` | Honk |
| `siren` | Square | `Y` | Toggle siren |
| `lights` | Triangle | `G` | Toggle emergency lights |
| `bell` | L1 | `B` | Ring the bell |
| `bubble` | R1 | `N` | Toggle bubble mode |
| `brake` | L2 | `Shift` | Brake to a stop |
| `turbo` | R2 | `T` | Temporary speed boost (hold) |
| `zoom_in` | D-pad up | `E` | Zoom in |
| `zoom_out` | D-pad down | `Q` | Zoom out |
| `colour_prev` | D-pad left | `Z` | Previous paint colour |
| `colour_next` | D-pad right | `X` | Next paint colour |
| `pause` | Options | `Esc`, `P` | Parental menu / pause |

Menu navigation uses Godot's built-in `ui_up` / `ui_down` / `ui_left` / `ui_right`
/ `ui_accept` actions, which `input_manager.gd` also maps to the D-pad, the left
stick and Cross/Circle, so the parental menu is fully usable with the controller.

## Mouse aiming

The hose can also be aimed with the mouse. Move the mouse and the cannon points
from the truck towards the cursor; the stream follows in a full 360° arc. The
hose runs while the mouse is moving (or while the left button is held) and stops
a few seconds after you stop moving it.

The last device used wins: moving the mouse takes over from the right stick, and
pushing the right stick hands control straight back. This makes the game usable
with a mouse alone, with a controller alone, or with both.

## Analogue handling

* Dead zone: `Settings.deadzone` (default **0.18**, adjustable 0.05-0.45 in the
  parental menu).
* Response curve: smoothstep after the dead zone, so small stick movements give
  precise low-speed control and full deflection gives top speed.
* Sensitivity: `Settings.sensitivity` (default **1.0**).
* Vertical left-stick movement is ignored for driving.
* Right-stick aiming is always relative to the **screen**, not the truck.

## Reversing and U-turns

Push the stick against the direction of travel:

1. The truck brakes to a stop.
2. It reverses, with white reversing lights and a gentle beep.
3. After **1.5 s** of sustained reversing it performs an animated U-turn and
   continues forwards in the requested direction.

Releasing the stick before the U-turn starts leaves the truck facing its original
direction. A 1.5 s cooldown after each turn prevents accidental repeat turns.
