# HydroCraft Bridge: Soil + Water (`com.hydrocraft.soil.water`)

Optional precompiled bridge synchronizing deformed seabed/terrain heights between HydroCraft Soil and HydroCraft Water.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.soil`
- `com.hydrocraft.water`

## 包含的公开组件（命名空间 `HydroCraft.Soil`）
- `SoilWaterDepthBridge`（`IWaterDepthProvider`）：挂载在 `WaterBody` 物体上并指定 `soilSurface`，自动将实时变形土壤/坑底同步为 CPU 与 GPU 水底深度。
- `SoilWaterWetness`（`ISoilWetnessProvider`）：挂载在土壤表面上，按水柱浸没深度自动计算土壤局部湿度以软化泥地承载力。

## 详情参考
- [Soil API Reference](../com.hydrocraft.soil/Documentation~/API_Reference.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。