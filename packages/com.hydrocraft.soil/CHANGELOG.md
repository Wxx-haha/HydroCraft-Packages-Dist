# Changelog

All notable changes to `com.hydrocraft.soil` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.2] - 2026-12-17

### Changed
- Aligned suite version to `1.2.2` alongside HydroCraft Water URP 17.0–17.3+ binary-ABI compatibility release.
## [1.2.1] - 2026-12-17

### Added
- Complete 4-layer API documentation suite (Documentation~/API_Reference.md, Documentation~/Terrain_And_Stratigraphy_Guide.md, docs/ top-level guides & enriched C# XML doc comments).
- TerrainSoilSurface.immediateVisualSync (enabled by default) for zero-lag real-time wheel ruts on Unity Terrain via direct SetHeights + lockstep SetAlphamaps.

### Fixed
- Eliminated 0.28-0.45 s delayed rut pop-in on native Unity Terrain by replacing deferred SetHeightsDelayLOD + SyncHeightmap with tight PatchAlign = 8 immediate sync (~0.75 ms on 513x513 Terrain, 80+ FPS).
- Enabled drawInstanced = true on SoilShowcaseBuilder Terrains and tightened SoilSelfTest to assert non-forced immediate flush.
## [1.2.0] - 2026-12-17

### Added
- `TerrainExcavationPatch` (pure Runtime) + `TerrainExcavationPatchEditor` (one-click baker & `Tools/HydroCraft Soil/Create Excavation Patch On Selected Terrain` menu): embeds high-resolution multi-stratum `MeshSoilSurface` dig zones seamlessly inside any Unity Terrain using non-destructive ref-counted `TerrainData.SetHoles` cutouts and 100% lossless restore on Play Mode exit.
- `DeformableSoilSurface.SupportsEarthworksExcavation` & `OverlapPriority` routing, `TerrainSoilSurface.wheelPhysicsOnly` zero-stall vehicle interaction mode, and `MeshSoilSurface` world-bounds Terrain sub-region sampling with anti-Z-fighting collar blending.
- Multi-stratum `SoilLayeredField` blade pushing, bucket pocket reservation, ripper loosening with swell heave, and `SoilMaterialProfile.excavationHardness` 3D soil resistance parameters.
- Adaptive steel-track contact footprint length scaling from wheel radius in `SoilVehicleSurface`.
- Expanded Soil Core + Integration automated test suite to 21 tests.

## [1.1.0] - 2026-12-16

### Changed
- Aligned suite version to `1.1.0` alongside HydroCraft Landcraft and Machinery feature release.

## [1.0.0] - 2026-12-15

### Added
- Initial UPM Git release of HydroCraft Deformable Soil for Unity 6 URP 17.
- Persistent heightfield ruts, compaction, berms, and puddles on mesh & Unity Terrain, with optional Landcraft, Machinery, Water, and Watercraft bridges.
- Read-only UPM PackageCache compatibility guard in `SoilPuddleShowcase`.
