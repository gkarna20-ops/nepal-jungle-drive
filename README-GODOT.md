# Nepal Jungle Drive — Godot 4

Godot 4 project for the Android and Windows driving simulator.

## Current prototype
- Animated branded startup screen
- Procedurally generated forest roadside and mountain scenery
- Third-person follow camera
- Keyboard driving controls (WASD / arrows)
- On-screen accelerator, brake/reverse and left/right touch controls for Android
- Steering-wheel visual feedback and optional gyroscope tilt steering
- Nepali-script registration plates on front and rear of the vehicle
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


## Download Android and Windows test builds

Every successful run of the **Nepal Jungle Drive — Android and Windows Builds** workflow uploads:
- `Nepal-Jungle-Drive-Android-APK` — ARM64 Android debug/test APK.
- `Nepal-Jungle-Drive-Windows-EXE` — Windows 64-bit executable.
- `Nepal-Jungle-Drive-SHA256` — checksum file.

Open the repository's Actions tab, select the latest successful build workflow, scroll to **Artifacts**, and download the required ZIP. Extract the ZIP to get the APK or EXE. Artifacts are retained for 30 days.

The Android APK is currently a debug/test build. A signed public release requires a private release keystore configured as GitHub Actions secrets; never commit the keystore or its passwords. The Windows EXE is a development build and may show a SmartScreen warning because it is not code-signed.


### Route gameplay
- Four route checkpoints with a route-completion objective.
- Driving HUD includes gear, fuel, distance and road-surface status.
- Fuel use is tied to driving distance; empty fuel prevents further acceleration.
