# Changelog

All notable changes to `com.hydrocraft.earthworks` will be documented in this file.

## [1.2.2] - 2026-12-17

### Changed
- Aligned suite version to `1.2.2` alongside HydroCraft Water URP 17.0–17.3+ binary-ABI compatibility release.
## [1.2.1] - 2026-12-17

### Added
- Complete 4-layer API documentation suite (Documentation~/API_Reference.md, Documentation~/Setup_And_Tuning_Guide.md, docs/ top-level guides & XML doc comments).
- EarthworksToolAgentBase.ResolveCarrierRoot(...) universal carrier hierarchy resolver and I07 nested-fleet integration regression test.

### Fixed
- Fixed track jack-up, rig mass calculation, ripper soil collision filtering, and ballistic pour ignoreRoot when vehicles are grouped under a shared parent folder (e.g., Earthworks_Fleet) without a root Rigidbody.
- Calibrated EarthworksSiteDemoBuilder multi-stratum excavationHardness, wetness, and chunk mesh dirty serialization so demo bulldozer & excavator jack up tracks cleanly.
## [1.2.0] - 2026-12-17

### Added
- Initial stable UPM release of `com.hydrocraft.earthworks` for Unity 6 URP 17:
  - Mass-conserving excavation (`EarthworksBucketAgent`), bulldozing with frontal rolling windrows & tilted side-casting (`EarthworksBladeAgent`), multi-shank ripping (`EarthworksRipperAgent`), ballistic soil pouring (`EarthworksPourStreamSystem`), and 2D haul bed eccentric loading & tipping discharge (`EarthworksHaulBedAgent`).
  - 3D Terzaghi bearing & McKyes/Mohr-Coulomb soil hardness feedback with hydraulic Jacobian force projection, Option-B overdamped unilateral track jack-up, bedrock hard stops, and 9-point full-shell bucket hull bearing probes.
  - Procedural loose-soil visuals (`EarthworksBladeWaveVisual`, 15×15 organic heaped `EarthworksBucketFillVisual`, deformable `EarthworksHaulBedVisual`) with analytical `noise3Grad` URP shader.
  - Full arbitrary-axis FBX genericity across all 24 3D orientations (including side-tipping `±X` dump beds), tonnage-independent normalized weight-ratio HUD feedback, and complete `MachineryEarthworksRigBinder` override pass-through.
  - Optional zero-coupling `HydroCraft.Earthworks.Machinery` bridge (`MachineryEarthworksBridge`), 8-case core self-test suite (`T01`–`T08`), and 6-case end-to-end physics integration suite (`I01`–`I06`).
