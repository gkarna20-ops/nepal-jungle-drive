# Nepal Jungle Drive — Ultra Cinematic Graphics Upgrade

Target: Godot 4, Windows x64 and Android ARM64.

## Visual target
- Windows: high-end Forward+ rendering, configurable native 4K output, cinematic lighting, ambient occlusion, glow, detailed materials and shadows.
- Android: device-native resolution with adaptive quality, reduced post-processing, optimized geometry and texture memory. "4K quality" means a high-detail visual target; it does not force a 4K render resolution on phones that cannot sustain it.

## Development phases
1. Rendering foundation: desktop Forward+ and Android Compatibility fallback; platform-aware environment, lighting, glow and ambient occlusion.
2. World art: layered Nepal mountain terrain, improved road geometry and shoulders, foliage variety, rocks, cliffs, water and material detail.
3. Vehicle art: detailed vehicle model, glass/paint materials, wheels, headlights, brake lights and improved camera.
4. Graphics settings: Low / Medium / High / Ultra presets, desktop 4K output option, Android adaptive resolution and performance safeguards.
5. Validation: Godot import/parse, scene smoke tests, Android APK and Windows EXE builds, then real-device visual and performance testing.

## Constraints
- Keep all work on `godot-development`; do not merge to `main` or call a build final until the full game and device tests pass.
- Android quality is selected according to device capability, thermals and memory; no promise of native 4K rendering on every phone.
- Existing Made in Nepal and Developer: Ganesh Karna branding and boot screen remain.
