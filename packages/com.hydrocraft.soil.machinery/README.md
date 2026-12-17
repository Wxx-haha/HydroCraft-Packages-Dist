# HydroCraft Bridge: Soil + Machinery (`com.hydrocraft.soil.machinery`)

Optional precompiled bridge connecting HydroCraft Machinery buckets/blades to HydroCraft Deformable Soil earthworks.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.soil`
- `com.hydrocraft.machinery`

## 包含的公开组件（命名空间 `HydroCraft.Soil`）
- `SoilEarthworksBridge`（`ISoilInteractionBackend`）：轻量单层土壤挖填旧桥接，放置在场景空物体即可接管基础挖填。
- **推荐提示**：如需多地层严格质量守恒、3D 土壤硬度反馈、支起履带、推土滚堆与自卸货箱装卸，请优先使用 `com.hydrocraft.earthworks` + `com.hydrocraft.earthworks.machinery`。

## 详情参考
- [Soil API Reference](../com.hydrocraft.soil/Documentation~/API_Reference.md) · [选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。