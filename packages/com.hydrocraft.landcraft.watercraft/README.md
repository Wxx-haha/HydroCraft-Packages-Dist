# HydroCraft Bridge: Landcraft + Watercraft (`com.hydrocraft.landcraft.watercraft`)

Optional precompiled bridge enabling amphibious Landcraft-to-Watercraft conversion and editor upgrade utilities.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.landcraft`
- `com.hydrocraft.water`
- `com.hydrocraft.watercraft`
- `com.hydrocraft.landcraft.water`

## 包含的公开组件与编辑器工具
- `HydroCraft.Landcraft.AmphibiousLandWaterBridge`（`IVehicleSubsystem` / `IWatercraftSubsystem`）：挂载在同时包含 `LandVehicleController` 与 `WatercraftHull` 的两栖车根节点，自动在 `Land / SurfTransition / Water` 间无缝仲裁陆驱与喷水推进。
- Editor 菜单：`Tools > HydroCraft Landcraft > Upgrade Coastal Amphibious Vehicles`。

## 详情参考
- [Landcraft API Reference](../com.hydrocraft.landcraft/Documentation~/API_Reference.md) · [实战配方 5](../../docs/SCENARIO_RECIPES.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。