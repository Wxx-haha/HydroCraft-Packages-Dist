# HydroCraft Bridge: Machinery + Watercraft (`com.hydrocraft.machinery.watercraft`)

Optional precompiled bridge coupling offshore HydroCraft Machinery cranes and AHC winches with HydroCraft Watercraft vessels.

## 前置依赖包（需先安装或写入 `Packages/manifest.json`）

- `com.hydrocraft.machinery`
- `com.hydrocraft.water`
- `com.hydrocraft.watercraft`

## 包含的公开组件与工厂类（命名空间 `HydroCraft.Machinery`）
- `WatercraftMachineryBridge`：挂载在海上浮吊船根节点，自动向 `PhysicalWinchHoist` 注入实时波浪升沉速度驱动 AHC 主动波浪补偿。
- `WatercraftMachineryFactory`：一键生成海上起重船原型（`CreateOffshoreCraneBarge`）。
- Editor 菜单：`Tools > HydroCraft Machinery > Create Offshore Floating Crane Demo Scene` 与 2 项海上桥接自检。

## 详情参考
- [Machinery API Reference](../com.hydrocraft.machinery/Documentation~/API_Reference.md) · [实战配方 6](../../docs/SCENARIO_RECIPES.md)

完整安装与选包指南见仓库根目录 [README.md](../../README.md) 与 [docs/INDEX.md](../../docs/INDEX.md)。