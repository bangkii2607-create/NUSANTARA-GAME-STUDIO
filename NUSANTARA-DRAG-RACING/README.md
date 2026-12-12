# NUSANTARA DRAG RACING

Godot 4 mobile 3D drag-racing prototype. Target platforms: Android and iOS. The selected game mode is online-only.

## Prototype features
- Procedurally generated 402 m drag strip and start/finish markings.
- Procedural motorcycle placeholder built from 3D primitives.
- Chase camera and mobile touch controls (gas, brake, gear shift).
- ENet client connection flow on port 24560.
- Headless dedicated-server launch mode: `godot --headless --path . -- --server`.

## Open in Godot
Open this folder (`NUSANTARA-DRAG-RACING`) as a Godot 4 project and run `scenes/main.tscn`.

## Online networking status
The client can attempt an ENet connection to a server address entered in the game. The included server mode is an early networking foundation, not a production multiplayer service. A public server host, authoritative race simulation, player identity/authentication, matchmaking, anti-cheat, persistence, and security review are still required before public online play.

Default port: UDP 24560.

## Android APK/AAB
Open Project > Export in Godot, install matching export templates, configure Android SDK/JDK, and create Android export presets. Export APK for direct installation and AAB for Google Play. Release signing must use a keystore that the project owner controls.

## iOS
iOS export requires a macOS/Xcode build environment and Apple signing/provisioning. It cannot be completed solely from an Android phone.

## Current build status
This repository contains the initial source project. No APK, AAB, or iOS app has been built or device-tested yet. The source prototype must pass Godot import/script validation and then be tested on real devices.
