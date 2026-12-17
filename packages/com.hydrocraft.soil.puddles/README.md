# HydroCraft Bridge: Soil + Puddles (`com.hydrocraft.soil.puddles`)

Optional precompiled bridge enabling dynamic puddles, muddy water splash sheets, and underwater rut interactions.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.soil`
- `com.hydrocraft.landcraft`
- `com.hydrocraft.water`
- `com.hydrocraft.landcraft.water`

## 包含的公开组件（命名空间 `HydroCraft.Soil`）
- `SoilWheelWaterInteraction`（`IVehicleSubsystem`）：挂载在车辆根节点并绑定 `spray` / `foam` 粒子与水膜池，轮胎驶入水洼时自动驱动涟漪、弹道飞溅水膜与落水泡沫。

## 详情参考
- [Soil API Reference](../com.hydrocraft.soil/Documentation~/API_Reference.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。