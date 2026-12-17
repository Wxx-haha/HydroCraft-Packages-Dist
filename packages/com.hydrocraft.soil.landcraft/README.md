# HydroCraft Bridge: Soil + Landcraft (`com.hydrocraft.soil.landcraft`)

Optional precompiled bridge enabling persistent tire/track ruts and soil compaction feedback for HydroCraft Landcraft vehicles.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.soil`
- `com.hydrocraft.landcraft`

## 包含的公开组件（命名空间 `HydroCraft.Soil`）
- `SoilVehicleSurface`（`IVehicleDeformableSurface`）：挂载在 `MeshSoilSurface` 或 `TerrainSoilSurface` 同一物体上，自动让所有 `Landcraft` 轮式与履带车产生真实沉陷、车辙、滑移刨土与自适应钢履带接触反馈（无需改动车辆预制体）。
- `SoilDemoController`：土壤演示场景多车与自动行驶控制器。

## 详情参考
- [Soil API Reference](../com.hydrocraft.soil/Documentation~/API_Reference.md) · [Terrain 无缝工地指南](../com.hydrocraft.soil/Documentation~/Terrain_And_Stratigraphy_Guide.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。