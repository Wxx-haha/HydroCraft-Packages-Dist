# HydroCraft Bridge: Machinery + Landcraft (`com.hydrocraft.machinery.landcraft`)

Optional precompiled bridge coupling HydroCraft Machinery cranes/excavators/outriggers with HydroCraft Landcraft chassis & PTO.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.machinery`
- `com.hydrocraft.landcraft`

## 包含的公开组件与工厂类（命名空间 `HydroCraft.Machinery`）
- `LandcraftMachineryBridge`：挂载在同时拥有 `LandVehicleController` 与 `MachineryRig` 的工程车根节点，自动耦合发动机 PTO 转速、支腿展开锁止行走传动与多机切换同步。
- `ArticulatedFrameSteering`：铰接式车架（装载机/平地机/矿卡）液压折腰转向子系统。
- `LandcraftMachineryFactory`：一键生成 7 类带底盘工程车原型（汽车吊、履带挖机、叉车、推土机、泵车、装载机、重型自卸车）。
- Editor 菜单：`Tools > HydroCraft Machinery > Create Land Engineering Site Demo Scene` 与 4 项桥接自检。

## 详情参考
- [Machinery API Reference](../com.hydrocraft.machinery/Documentation~/API_Reference.md) · [实战配方 1–3](../../docs/SCENARIO_RECIPES.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。