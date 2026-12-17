# HydroCraft Bridge: Earthworks + Machinery (`com.hydrocraft.earthworks.machinery`)

Optional precompiled bridge binding HydroCraft Machinery buckets, bulldozer blades, rippers, and dump truck beds to HydroCraft Earthworks mass-conserving soil manipulation.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.earthworks`
- `com.hydrocraft.soil`
- `com.hydrocraft.machinery`
- `com.hydrocraft.landcraft`
- `com.hydrocraft.machinery.landcraft`
- `com.hydrocraft.soil.landcraft`

## 包含的公开组件（命名空间 `HydroCraft.Earthworks.Machinery`）
- `MachineryEarthworksBridge`：与 `EarthworksWorldCoordinator` 同挂于场景管理节点，自动绑定全场景 `ExcavatorBucketTool`、`DozerBladeTool`、`RipperTool` 与 `DumpBedTool` + `BulkMaterialReceiver`，实现土壤硬度雅可比油压回灌、支起履带与质量守恒同步。
- `MachineryEarthworksRigBinder`：可选挂于单台机械根节点，独立覆写铲容、侧排灵敏度、倒土速率、货箱滑落角、支起倾角上限与松土材质。
- Editor 菜单：`Tools > HydroCraft Earthworks > Create Joint Earthworks Site Demo Scene` 与 6 项全物理联调测试（`I01`–`I06`）。

## 详情参考
- [Earthworks API Reference](../com.hydrocraft.earthworks/Documentation~/API_Reference.md) · [多轴装配与调参指南](../com.hydrocraft.earthworks/Documentation~/Setup_And_Tuning_Guide.md) · [实战配方 1–3](../../docs/SCENARIO_RECIPES.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。