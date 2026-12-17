# Changelog

All notable changes to `com.hydrocraft.water` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.2] - 2026-12-17

### Fixed
- Added internal zero-GC RenderGraphCompat binary-ABI compatibility layer for WaterUnderwaterRendererFeature, eliminating MissingMethodException / TypeLoadException when running precompiled Dist DLLs on Unity 6000.0 / URP 17.0–17.1 (RenderGraph.GetTextureDesc, TextureDesc.depthBufferBits field-vs-property, RenderGraph.CreateTexture, IBaseRenderGraphBuilder.UseTexture, and IRenderAttachmentRenderGraphBuilder.SetRenderAttachment).

### Added
- WaterUnderwaterRendererFeature.ValidateRenderGraphCompatibility(out string diagnostic) runtime diagnostic API and live underwater CheckUnderwaterRenderGraphCompat() check in WaterSelfTest.
## [1.2.1] - 2026-12-17

### Added
- Complete 4-layer API documentation suite (Documentation~/API_Reference.md, docs/ top-level guides & updated UPM package README).
## [1.2.0] - 2026-12-17

### Changed
- Aligned suite version to `1.2.0` alongside HydroCraft Earthworks, Machinery, and Soil feature release.

## [1.1.0] - 2026-12-16

### Changed
- Aligned suite version to `1.1.0` alongside HydroCraft Landcraft and Machinery feature release.

## [1.0.0] - 2026-12-15

### Added
- Initial UPM Git release of HydroCraft Water for Unity 6 URP 17.
- CPU/GPU synchronized Gerstner waves, runtime environment presets, URP 17 RenderGraph underwater effects & caustics, hull stencil masking, shallow-water seabed grounding, and `Samples~/RuntimeShowcase`.
