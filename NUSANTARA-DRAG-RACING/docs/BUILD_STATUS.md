# Build status and roadmap

## Phase 1 - Source prototype
- [x] Godot project structure
- [x] Main 3D scene
- [x] Procedural drag strip and motorcycle placeholder
- [x] Touch control UI
- [x] ENet connection attempt and dedicated-server startup mode

## Phase 2 - Validation
- [ ] Run Godot 4 headless import and parse validation
- [ ] Test on Android device
- [ ] Test connection against a reachable server
- [ ] Profile rendering and thermal performance

## Phase 3 - Multiplayer production work
- [ ] Deploy persistent public server with UDP 24560 open
- [ ] Implement server-authoritative physics and race state
- [ ] Add accounts, sessions, matchmaking, rooms, and reconnect
- [ ] Add leaderboard and server-side result validation
- [ ] Add privacy policy and service monitoring

## Phase 4 - Mobile exports
- [ ] Configure Android SDK/JDK and Godot export templates
- [ ] Create signed APK and AAB
- [ ] Test install, orientation, touch, and performance on Android
- [ ] Export iOS via macOS/Xcode and Apple signing

A successful source import or headless test does not mean an APK/AAB is already built or that online multiplayer is production-ready.
