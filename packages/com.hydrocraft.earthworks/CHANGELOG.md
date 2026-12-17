# Changelog

All notable changes to `com.hydrocraft.earthworks` will be documented in this file.

## [1.2.0] - 2026-12-17

### Added
- Initial stable UPM release of `com.hydrocraft.earthworks` for Unity 6 URP 17:
  - Mass-conserving excavation (`EarthworksBucketAgent`), bulldozing with frontal rolling windrows & tilted side-casting (`EarthworksBladeAgent`), multi-shank ripping (`EarthworksRipperAgent`), ballistic soil pouring (`EarthworksPourStreamSystem`), and 2D haul bed eccentric loading & tipping discharge (`EarthworksHaulBedAgent`).
  - 3D Terzaghi bearing & McKyes/Mohr-Coulomb soil hardness feedback with hydraulic Jacobian force projection, Option-B overdamped unilateral track jack-up, bedrock hard stops, and 9-point full-shell bucket hull bearing probes.
  - Procedural loose-soil visuals (`EarthworksBladeWaveVisual`, 15×15 organic heaped `EarthworksBucketFillVisual`, deformable `EarthworksHaulBedVisual`) with analytical `noise3Grad` URP shader.
  - Full arbitrary-axis FBX genericity across all 24 3D orientations (including side-tipping `±X` dump beds), tonnage-independent normalized weight-ratio HUD feedback, and complete `MachineryEarthworksRigBinder` override pass-through.
  - Optional zero-coupling `HydroCraft.Earthworks.Machinery` bridge (`MachineryEarthworksBridge`), 8-case core self-test suite (`T01`–`T08`), and 6-case end-to-end physics integration suite (`I01`–`I06`).
