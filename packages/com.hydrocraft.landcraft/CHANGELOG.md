# Changelog

All notable changes to `com.hydrocraft.landcraft` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.2] - 2026-12-17

### Changed
- Aligned suite version to `1.2.2` alongside HydroCraft Water URP 17.0–17.3+ binary-ABI compatibility release.
## [1.2.1] - 2026-12-17

### Added
- Complete 4-layer API documentation suite (Documentation~/API_Reference.md, Documentation~/Vehicle_And_Track_Rigging_Guide.md, docs/ top-level guides & enriched C# XML doc comments on Water/Watercraft bridges).
## [1.2.0] - 2026-12-17

### Changed
- Aligned suite version to `1.2.0` alongside HydroCraft Earthworks, Machinery, and Soil feature release.

## [1.1.0] - 2026-12-16

### Added
- `ITrackVisualBelt` interface and `ArticulatedMeshTrackBelt` (+ custom Inspector) for artist-authored FBX articulated track shoes and multi-wheel running gear (supports ordered loops, automatic nearest-neighbor loop reconstruction, automatic forward-direction detection, optional roadwheel suspension conformance, and mesh-bounds wheel radius estimation).
- `VehicleCockpitControlDriver` (+ Edit-Mode preview Inspector) for data-driven steering wheels, pedals, levers, twin crawler sticks, and dashboard needles (`LeftTrackCommand`, `RightTrackCommand`, and 16 vehicle/telemetry signals).
- Independent left/right dual-track control (`TrackedControlMode.IndependentDualTrack`, `VehicleControlInput.useIndependentTracks / leftTrack / rightTrack / leftTrackBrake / rightTrackBrake`) with configurable modern hydrostatic idle-track auto-lock (`TrackedChassisModule.LockIdleTrackOnSingleSideDrive`), neutral hold, proportional per-track speed governing, and zero-creep visual freezing on locked tracks.
- Runtime `WASD <-> DualTrack` mode switching inside `VehicleKeyboardInput` (default `Tab`; dual-track keys `W/S` left, `E/D` or `Up/Down` right, automatic v1->v2 schema migration) and live mode/lock toggles in `VehicleTelemetryHUD`.
- Expanded deterministic Edit-Mode self-diagnostics suite to 32 tests (`Test30`–`Test32`).

## [1.0.0] - 2026-12-15

### Added
- Initial UPM Git release of HydroCraft Landcraft for Unity 6 URP 17.
- Standalone land vehicle physics (SphereCast suspension, Pacejka tires, ICE/EV powertrain, differentials, ABS/TCS/ESC, tracked crawlers, motorcycles, articulated crane & outriggers, trailers, winches) with optional zero-coupling Water & Watercraft bridges.
