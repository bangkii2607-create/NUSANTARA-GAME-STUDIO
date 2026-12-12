# NUSANTARA GAME STUDIO

Mobile-first Godot 4 starter project for a lightweight 2D and 3D game-creation workspace.

## Current implementation
- Mobile dashboard with navigation to both workspaces.
- 2D drawing canvas with touch/mouse input, grid toggle, undo, and clear.
- 3D preview with cube, sphere, and cylinder primitives.
- Automated GitHub Actions validation workflow.

## Automated test result
The GitHub Actions run [Godot project validation](https://github.com/bangkii2607-create/NUSANTARA-GAME-STUDIO/actions/runs/48908670181) completed successfully:
- Godot 4.3 installation.
- Project import and script parsing.
- Dashboard smoke test.
- 2D workspace smoke test.
- 3D workspace smoke test.

This is a headless smoke test, not a full manual test on an Android device.

## Open the project
1. Download or clone this repository.
2. Import the folder containing `project.godot` in Godot 4.3.
3. Run the project.

## Android export status
No APK or AAB has been built or device-tested yet. Android export still needs an Android export preset, matching export templates, Android SDK/JDK configuration, and signing setup for release builds. See [Android build guide](docs/ANDROID_BUILD.md).

## Important limitations
This is an early starter workspace, not yet a complete general-purpose game engine. Project saving/loading, sprite and asset import, layers, animation timeline, 3D transform gizmos, scene hierarchy, and robust Android packaging remain future work.
