# Changelog

All notable changes to `com.hydrocraft.machinery` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
