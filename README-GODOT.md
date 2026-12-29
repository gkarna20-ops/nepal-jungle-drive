# Nepal Jungle Drive — Godot 4

Godot 4 project for the Android and Windows driving simulator.

## Current prototype
- Animated branded startup screen
- Procedurally generated forest roadside and mountain scenery
- Third-person follow camera
- Keyboard driving controls (WASD / arrows)
- On-screen touch controls for Android
- Speed and distance HUD

## Safety and validation
- GitHub Actions checks for hard-coded credentials and selected high-risk process/eval APIs.
- Godot imports and parses project resources in CI.
- Scene smoke test checks vehicle, follow camera, HUD, viewport and generated 3D geometry.
- Existing repository security workflow also runs JavaScript CodeQL and Gitleaks.
- These checks reduce risk but do not prove the game is vulnerability-free; Android and Windows release builds still require device testing.

## Run
Open `godot/project.godot` with Godot 4.x and run the project.

## Branding
Developer: Ganesh Karna  
Made in Nepal 🇳🇵

This remains an early playable foundation, not a finished realistic simulator. Vehicle physics, terrain elevation, road networks, missions, audio, performance tuning, and export signing remain in development.
