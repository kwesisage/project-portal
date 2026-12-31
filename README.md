# Project PORTAL

A fresh Godot 4 first-person science-fiction laboratory prototype, designed for the
Mobile renderer and Android touchscreen play.

## Open and run

1. Install Godot 4.
2. In the Godot Project Manager, import this folder by selecting its `project.godot`.
3. Run the project (F6 is not required; the configured main scene is the laboratory).

## Controls

- **Desktop:** WASD or arrow keys to move, mouse to look, Space to jump, Shift to sprint,
  Escape to release/capture the mouse, left click or Q to fire blue, and right click or E
  to fire orange.
- **Touchscreen:** drag the left virtual stick to move, drag on the right half to look,
  tap Jump, or use the separate BLUE and ORANGE portal buttons.

Touch controls appear when Godot detects a touchscreen or a mobile platform. The desktop
controller uses the same player and collision scene.

## Project layout

- `project.godot` — Godot 4 project settings and Mobile renderer configuration.
- `scenes/` — main, laboratory, player, portal gun, portal surface, and HUD scenes.
- `scripts/` — player movement, portal placement/traversal, touch HUD, scene wiring, and lab construction.
- `shaders/` — the lightweight animated portal surface shader.
- `DEVELOPMENT_PLAN.md` — staged milestones and implementation boundary.

The room is built from low-cost primitive meshes and static collision shapes; it does not
require imported assets. Portal placement and puzzle progression are planned for later
milestones, not included in this prototype. The current portal visuals are animated surfaces;
they do not render a live view through to the paired portal.

Portal shots are accepted only on the four marked vertical laboratory walls. Portals replace
their matching color when fired again. Traversal preserves movement through a paired opening,
rotates the player and velocity for the exit wall, checks for a clear exit, and applies a short
teleport cooldown.

## Validation status

GDScript parser/lint and static scene/resource-path checks pass in this workspace. The Godot
command-line executable is not installed here, so Godot import, shader compilation, runtime
traversal, and Android-device validation could not be performed in this environment.
