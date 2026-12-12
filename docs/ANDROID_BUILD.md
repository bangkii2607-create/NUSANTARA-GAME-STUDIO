# Android build

## Debug APK (cloud build)

The repository includes an Android export preset and a GitHub Actions workflow at `.github/workflows/android-apk.yml`.

1. Open the repository's **Actions** tab.
2. Select **Android APK build**.
3. Press **Run workflow** and confirm.
4. Wait for the run to finish. If successful, open the run's **Artifacts** section and download `nusantara-game-studio-debug-apk`.
5. Install the APK on an Android test device and verify launch, touch input, and editor screens.

The workflow uses Godot 4.3 export templates and installs Android SDK tools in the GitHub-hosted runner. This workflow produces a debug APK for testing, not a Play Store release.

## AAB / Play Store release

An Android App Bundle requires Godot's Gradle Android build template. A Play Store release also requires a private, non-debug signing keystore and credentials. Do not commit keystore files or passwords to this public repository. Configure them as encrypted GitHub Actions secrets only after the owner has generated and safely backed up their own signing key.

The AAB workflow is intentionally not enabled yet: the Gradle template and secure release-signing secrets have not been supplied. Never use a debug key for a production Play Store release.

## Validation limits

A successful headless Godot smoke test is not the same as an Android export or a real-device test. Mark the Android build complete only after the workflow produces the APK and it has been installed and tested on a physical Android device.
