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

- Added four lightweight AI traffic vehicles with lane offsets, curved-road following, collision bodies and route recycling. Traffic is an initial prototype; overtaking rules, opposing lanes, traffic signals, pedestrians and richer vehicle models are still pending.


## Current physics and traffic implementation
- The player car now uses VehicleBody3D with four VehicleWheel3D suspension nodes, a lowered centre of mass, front steering and four-wheel traction.
- Godot vehicle-body engine/brake forces drive the wheels; wheel friction changes between asphalt and off-road.
- Curved road pieces and checkpoints align with the local road tangent. Selected bends have collision-enabled guardrail sections.
- Four lightweight AI traffic cars follow the route in lane offsets and recycle at the far end.
- These are development implementations, not yet calibrated or verified against real vehicle telemetry. Professional 3D asset production, richer traffic AI, bridges/rivers, audio, and physical-device testing remain.

- Added a river crossing at the mountain route midpoint, with a drivable concrete bridge deck, collision, guard rails, support piers and a water surface. It is procedural placeholder art; production water shaders, riverbank terrain and high-resolution material textures are still needed.

- Added procedural 3D engine-loop and horn sound generation using AudioStreamGenerator, plus a press-and-hold horn control. These are synthesized placeholder tones, not recorded vehicle audio; authentic engine, gear, tyre, wind, water and forest sound libraries remain a production asset task.


## Procedural Himalayan terrain pass
- Replaced smooth sphere mountain placeholders with layered FastNoiseLite height meshes using elliptical mountain profiles, ridge variation, generated smooth normals and elevation-based forest/rock/snow vertex colours.
- The terrain is still procedural art rather than scanned Nepal landscape data or production sculpted assets. It has no walkable/driveable collision yet; terrain collision, real satellite/heightmap reference, material layers, cliffs and vegetation scattering need additional passes.


## Animated river water pass
- Replaced the flat water tint with a procedural spatial shader: layered time-driven vertex waves, moving surface ripples, depth-colour variation and specular highlights.
- Shader uses no external texture or licensed asset and is intentionally lightweight for the Android Compatibility renderer.
- It remains stylized procedural water; riverbank sculpting, foam meshes, real flow maps and authored water audio are still future production-art tasks.
