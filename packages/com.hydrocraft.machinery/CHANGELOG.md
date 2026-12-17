# Changelog

All notable changes to `com.hydrocraft.machinery` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.2] - 2026-12-17

### Changed
- Aligned suite version to `1.2.2` alongside HydroCraft Water URP 17.0–17.3+ binary-ABI compatibility release.
## [1.2.1] - 2026-12-17

### Added
- Complete 4-layer API documentation suite (Documentation~/API_Reference.md, Documentation~/Rigging_And_Linkages_Guide.md, docs/ top-level guides & XML doc comments on bridge components).

### Fixed
- Updated ExcavatorBucketTool, ForkliftCarriageTool, HydraulicGrappleTool, DiscreteEarthworksBackend, and PhysicalWinchHoist to resolve the owning MachineryRig root instead of 	ransform.root, supporting vehicles nested inside shared scene folders.
## [1.2.0] - 2026-12-17

### Added
- `DumpBedTool`, `RipperTool`, and `VisualTelescopicCylinderLink` (multi-stage telescoping front hoist cylinders without geometry clipping).
- Generalized local cutting/width/attack/up axis configuration (`localWidthAxis`, `localAttackAxis`, `localUpAxis`) on `DozerBladeTool`, `ExcavatorBucketTool`, and `RipperTool`, plus explicit `FillVisualTransform` property exposure on `ExcavatorBucketTool` and `BulkMaterialReceiver`.
- Soil reaction force & hydraulic pressure feedback injection on `HydraulicCylinderActuator` (`ApplyExternalReactionLoad`) and `MachineryRig` earthworks telemetry integration.

## [1.1.0] - 2026-12-16

### Added
- `MechanicalLinkageSolver` (+ custom calibration Inspector, `DefaultExecutionOrder(-20)`) supporting ordered multi-stage chains across 5 industrial linkage topologies (`Parallelogram4Bar`, `PlanarFourBar`, `TwoBarDyad`, `AngularRatioMirror`, `LinearRatioFollow`) with rest-pose offset preservation, automatic 4-bar length/branch measurement, and zero-lag post-solve `VisualHydraulicCylinderLink` refresh.
- `MachineryCabLeverDriver` (+ Edit-Mode preview Inspector) for 1-axis hydraulic levers, 2-axis ISO/SAE pilot joysticks, and system pressure / LMI dashboard gauges.
- Exposed read-only `MachineryRig.CurrentInput` and `MachineryRig.GetChannelCommand(string)`.
- Expanded deterministic Edit-Mode self-diagnostics suite to 20 tests (`Test19`–`Test20`).

## [1.0.0] - 2026-12-15

### Added
- Initial UPM Git release of HydroCraft Machinery for Unity 6 URP 17.
- Physical hydraulic power unit (HPU), load-sensing valve bank, force-limited joint actuators, auto-leveling outriggers, multi-fall winch hoists with AHC & LMI, earthworks/soil contracts, and optional zero-coupling Landcraft & Watercraft bridges.
