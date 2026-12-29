# Nepal Jungle Drive — Ultra Cinematic Graphics Upgrade

Target: Godot 4, Windows x64 and Android ARM64.

## Driving controls
- Large hold-to-accelerate and hold-to-brake/reverse touch buttons.
- Separate left/right steering buttons.
- Switchable third-person chase and cockpit camera views.
- Animated wheels, front lamps, rear brake lights and bumper details.
- Optional Android tilt steering using the gravity sensor, with a center calibration when enabled and button override retained.
- Landscape mobile layout; keyboard controls remain available on Windows.

## Visual target
- Windows: high-end Forward+ rendering, configurable native 4K output, cinematic lighting, ambient occlusion, glow, detailed materials and shadows.
- Android: device-native resolution with adaptive quality, reduced post-processing, optimized geometry and texture memory. "4K quality" means a high-detail visual target; it does not force a 4K render resolution on phones that cannot sustain it.

## Development phases
1. Rendering foundation: desktop Forward+ and Android Compatibility fallback; platform-aware environment, lighting, glow and ambient occlusion.
2. World art: layered Nepal mountain terrain, improved road geometry and shoulders, foliage variety, rocks, cliffs, water and material detail.
3. Vehicle art: detailed vehicle model, glass/paint materials, wheels, headlights, brake lights and improved camera.
4. Graphics settings: Low / Medium / High / Ultra presets, desktop 4K output option, Android adaptive resolution and performance safeguards.
5. Validation: Godot import/parse, scene smoke tests, Android APK and Windows EXE builds, then real-device visual and performance testing.

## Nepal vehicle identity and steering UI
- Front and rear registration plates use Nepali script and numerals (sample Koshi Province registration: `को १-०१-००१ च १२३४`). Replace this sample with a user-selected registration before a public release.
- A steering-wheel visual indicator rotates with the steering input; the existing left/right touch buttons and optional tilt steering remain available.

## Playable route systems
- Four visible route checkpoint gates are placed along the mountain road; passing them advances the route objective.
- Driving HUD reports gear state, fuel level, distance, road/off-road state and checkpoint progress.
- Fuel decreases with driven distance and the vehicle cannot accelerate once the tank is empty.
- Rear lamps remain visible as tail lights and brighten while braking.

## Current implementation scope
- The current branch contains a procedural prototype. Procedural scenery and simple meshes are not equivalent to professionally authored photorealistic 3D assets.
- This batch improves the playable foundation and mobile controls; full photorealism still requires production vehicle/environment models, PBR texture sets, authored audio, route content and device-side visual profiling.

## Size and asset budget
- Aim for an installed/download package in the approximate 500 MB class only when genuine high-quality environment, vehicle, audio and mission assets justify it.
- Do not add dummy files or duplicate data just to inflate package size. Use compressed textures, audio, mesh LODs and platform-specific asset variants to balance quality and performance.
- Final APK size depends on selected assets, texture formats and Android packaging; 500 MB is a target budget, not a guaranteed exact size.

## Constraints
- Keep all work on `godot-development`; do not merge to `main` or call a build final until the full game and device tests pass.
- Android quality is selected according to device capability, thermals and memory; no promise of native 4K rendering on every phone.
- Existing Made in Nepal and Developer: Ganesh Karna branding and boot screen remain.


## Handling and in-game graphics controls (current development batch)
- Added a tyre-grip/lateral-slip approximation: steering produces lateral velocity, with stronger recovery on paved road and lower grip off-road. This is a handling model improvement, not a replacement for a calibrated RigidBody/VehicleBody suspension system.
- Added Low / Medium / High / Ultra graphics selection. Mobile is capped at High to avoid enabling desktop-only post-processing; desktop Ultra enables glow, SSAO and a longer shadow distance.
- The settings currently adjust environment lighting, shadows, fog and post-processing. Dynamic resolution scaling, GPU timing, thermal telemetry and device-specific tuning remain future work.


## Suspension physics milestone (development)
- Replaced the arcade CharacterBody movement with Godot VehicleBody3D and four VehicleWheel3D suspension wheels.
- Tuned a 1,450 kg vehicle mass, lowered centre of mass, suspension travel/stiffness/damping, wheel radius and wheel roll influence.
- Front wheels steer; all four wheels provide traction. Engine, braking and reverse forces now pass through the vehicle physics body. Tyre friction is reduced off-road to allow more slip.
- This is a first physics integration, not yet a validated real-world vehicle model. Suspension tuning, braking distances, rollover behaviour, slopes, wheel contact and mobile performance still require in-engine and device tests.
