# Project PORTAL Development Plan

## Repository inspection

- The repository initially contains only `README.md` and the supplied `Agents.md`.
- There are no existing Godot scenes, scripts, assets, or project settings to migrate.
- No `godot` or `godot4` executable is available on the current PATH.
- The new project will live at the repository root; existing files will be retained.

## Milestone 1 — Playable laboratory foundation (implemented)

**Goal:** A fresh Godot 4 project that opens into a small, explorable science-fiction laboratory on desktop and Android.

- Set up `project.godot` with the Godot 4 Mobile renderer, portrait/landscape-friendly viewport scaling, and the main scene.
- Build the laboratory from lightweight procedural primitive meshes: floor, walls, ceiling, lighting accents, consoles, and a visible test object. Avoid imported assets and expensive real-time effects for the first mobile prototype.
- Add a `CharacterBody3D` player with a first-person camera, gravity, jump, collision, and walk/sprint controls.
- Add desktop mouse-look and keyboard controls, plus Android touch joystick, drag-look, and jump controls.
- Add a minimal, readable HUD with a crosshair, movement/look hints, and touch controls that only appear on touch-enabled devices.
- Document controls, project layout, renderer choice, and validation status in `README.md`.
- Validate files and scene/resource references locally. Run Godot headless editor/import checks if a Godot executable is available; otherwise report that limitation explicitly.

**Completion check:** The project has a valid main scene and no empty placeholder scripts; a player can move, look, jump, collide with the lab, and use on-screen controls on a touch device.

## Milestone 2 — Portal interaction prototype (implemented; engine testing pending)

- Add a portal gun viewmodel with desktop and touchscreen blue/orange firing controls.
- Mark compatible lab walls and validate raycast targets, wall bounds, and player clearance.
- Add reusable blue/orange portal surfaces with a lightweight animated swirl shader.
- Teleport the player before wall collision, transform their orientation and velocity, check exit clearance, and apply a cooldown.
- Show crosshair and HUD feedback for valid and invalid placement targets.
- Run Godot editor/runtime tests when the engine is available; portal traversal remains unverified in-engine in this environment.

## Milestone 3 — Physics puzzle loop

- Add portable physics objects, interaction/grab behavior, and simple puzzle devices.
- Add a second chamber and a clear completion/restart loop.
- Tune collision layers, object weights, and touch interactions for mobile.

## Milestone 4 — Android polish and delivery

- Test on the target Infinix phone, tune touch sizing and performance, and set Android export options.
- Profile lighting, geometry, and input latency on a mid-range device.
- Add accessibility options, audio feedback, and production-ready chamber progression.

## Current implementation boundary

Milestones 1 and 2 have implementation files in place. Milestone 2 still needs Godot runtime and Android-device validation. Puzzle progression, multiple chambers, and production Android export remain scheduled for later milestones.
