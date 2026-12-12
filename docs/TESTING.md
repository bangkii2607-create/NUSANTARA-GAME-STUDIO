# Testing and build status

## Automated smoke test

GitHub Actions runs the Godot 4.3 headless editor import/parser and starts the configured main scene for five seconds on each push and pull request to `main`.

Check the **Actions** tab for the `Godot smoke test` workflow. A green run confirms the project imports and the main scene starts in a headless Linux environment; it does not prove Android export, touch behavior on a physical phone, or APK/AAB installation.

## Android release requirements

Android export still requires Godot export templates, Android SDK, platform tools, Java, and a configured Android export preset/signing key. Do not publish a release until an APK and AAB have been built and installed/tested on a real Android device.
