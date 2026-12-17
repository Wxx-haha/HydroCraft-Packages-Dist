# HydroCraft Bridge: Landcraft + Water (`com.hydrocraft.landcraft.water`)

Optional precompiled bridge enabling wading buoyancy, water drag, and surface wake coupling between HydroCraft Landcraft and HydroCraft Water.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.landcraft`
- `com.hydrocraft.water`

## 包含的公开组件与命名空间
- `HydroCraft.Landcraft.VehicleWaterFordingCoupler`（`IVehicleSubsystem`）：挂载到装有 `LandVehicleController` 的陆车根节点，自动采样轮下水深、施加涉水浮力减载与水阻、发射涟漪，并在进气喉 `AirIntakeLocalPos` 淹没时触发 `EngineModule.OnEngineHydroLocked`。

## 详情参考
- [Landcraft API Reference](../com.hydrocraft.landcraft/Documentation~/API_Reference.md) · [实战配方 5](../../docs/SCENARIO_RECIPES.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。