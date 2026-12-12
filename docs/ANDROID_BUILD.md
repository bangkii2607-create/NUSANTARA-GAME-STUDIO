# Android build guide

This project is a Godot starter scaffold. A successful APK/AAB has not yet been produced.

## Requirements
- Godot 4.x matching the project version.
- Matching Godot export templates.
- Android SDK and Android build tools.
- JDK version supported by the selected Godot release.
- A release keystore for publishing.

## Export APK for testing
1. Open the project in Godot.
2. Install export templates from the Editor menu.
3. Configure Android SDK and Java SDK paths in Editor Settings.
4. Open Project > Export and add an Android preset.
5. Set the package name and version.
6. Export a debug APK and install it on a test device.

## Export AAB for Google Play
1. Create and safely back up a release keystore.
2. Configure the Android export preset to use the release keystore.
3. Increase the version code for each release.
4. Enable Gradle build if required by the selected Godot release.
5. Export an Android App Bundle (.aab).
6. Test the bundle using an appropriate Android testing workflow before publishing.

Never commit keystore files, passwords, API keys, or signing credentials to GitHub.
