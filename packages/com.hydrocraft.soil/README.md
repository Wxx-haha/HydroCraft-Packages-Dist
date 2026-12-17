# HydroCraft Deformable Soil (`com.hydrocraft.soil` v1.2.2)

面向 **Unity 6 + URP 17** 的真实物理**持久可形变土壤与多层地层插件**，支持分块网格（`MeshSoilSurface`）、原生 Unity Terrain 轻量化车轮交互（`TerrainSoilSurface`）以及大地形无缝打洞嵌合高精可挖掘工地（`TerrainExcavationPatch`），并可与 `Landcraft`、`Earthworks`、`Machinery`、`Water`、`Watercraft` 零耦合联动。

> **深度文档直达**：
> - **[完整 API 参考手册（22 个公开类型全量字段与菜单）](Documentation~/API_Reference.md)**
> - **[Unity Terrain 无缝嵌合工地与多地层深度指南](Documentation~/Terrain_And_Stratigraphy_Guide.md)**
> - **[全套件 7 大实战配方](../../docs/SCENARIO_RECIPES.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)**

---

## 一、两大地面后端与混合工地架构

| 场景需求 | 推荐方案 | 核心组件 | 性能与能力特点 |
| :--- | :--- | :--- | :--- |
| **高精多地层推土/挖掘工地** | 分块网格 + 多地层 | `MeshSoilSurface` + `SoilLayeredSurface` + `SoilVehicleSurface` | 局部脏块异步更新 MeshCollider，支持严格质量守恒分层挖填、松土膨松与基岩硬止 |
| **超大 Unity Terrain 越野行驶 + 局部工地挖掘** | **混合架构（强烈推荐）** | 外围 `TerrainSoilSurface(wheelPhysicsOnly=true)` + 工地 `TerrainExcavationPatch` | 外围大地形零 `SyncHeightmap` 卡顿（`< 1 ms`），工地处运行时自动 `SetHoles` 无缝嵌入高精可挖掘网格，退出 Play Mode 100% 无损恢复原 `TerrainData` |
| **中小型雪/沙/泥/草车辙演示场** | 单层高度场 | `MeshSoilSurface` 或小尺寸高密 `TerrainSoilSurface` + `SoilVehicleSurface` | Bekker 承压沉陷 + 滑移剪切原地刨土 + 草皮破坏 + 水洼飞溅水花 |

---

## 二、快速上手

### 1. 在任意 Unity Terrain 上一键嵌合可挖掘工地（推荐）
1. 在原有 `Terrain` 上挂载 `TerrainSoilSurface`（勾选 `wheelPhysicsOnly = true`，保持 `allowEarthworksExcavation = false`）与 `SoilVehicleSurface`。
2. 选中该 `Terrain`，点击菜单 **`Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain`**。
3. 调整 `TerrainExcavationPatch` 的位置、`patchSize` 与网格分辨率，在 Inspector 点击 **`Bake Patch Mesh & Sync To Terrain`**。
4. （可选）挂载 `SoilLayeredSurface` 并拖入 `SoilStratigraphyProfile` 启用表土/黏土/基岩多地层；进入 Play Mode 自动打洞、退出自动无损还原。

### 2. 创建独立可形变 Mesh 场地
1. 新建空物体（旋转为零、缩放为 1），挂载 `MeshSoilSurface`，设置 `size`、`resolutionX/Z`、`materialProfile`（可指定 `sourceTerrain` 采样起伏）。
2. 在 Inspector 点击 **`Build and Bake Mesh Assets`** 在编辑模式预烘焙分块网格资产。
3. 加挂 `SoilVehicleSurface`（启用车轮/履带车辙）与可选 `SoilLayeredSurface`（启用多地层土方）。

### 3. 一键体验雪/沙/泥/草与涉水坑演示
- 菜单 **`Tools > HydroCraft Soil > Create Snow Sand Mud Showcase`** 生成完整 8 场地演示（支持自动行驶、原地刨土与 6 m/s 涉水坑水膜飞溅）。

---

## 三、自定义土壤材质与多地层配置

1. **单层材质资产（`SoilMaterialProfile`）**：右键 **`Create > HydroCraft Soil > Material Profile`**，先点击 Inspector 中的 **`Apply Snow / Sand / Mud / Grass`** 起步，再微调承载模量 `frictionModulus`、软土深度 `softLayerDepth`、滑移挖土率 `slipExcavationPerMeter`、三维挖掘硬度 `excavationHardness` 与表土/松土颜色。
2. **多地层剖面资产（`SoilStratigraphyProfile`）**：右键 **`Create > HydroCraft Soil > Stratigraphy`**，配置多层 `layers`（如表土 0.35m + 红黏土 0.60m + 砂砾）及底部不可穿透 `bedrock`，即可在挖掘切槽时露出真实的下层土色与硬度阶跃。

---

## 四、跨包可选桥接一览

| 联动包 | 桥接组件（闭源 Dist 所属桥接包） | 接入方式 |
| :--- | :--- | :--- |
| **Landcraft** | `SoilVehicleSurface`（`com.hydrocraft.soil.landcraft`） | 挂在土壤表面上，自动接管 `VehicleWheelUnit` 接触与轮载反馈（含自适应钢履带接触长度） |
| **Earthworks** | `EarthworksWorldCoordinator`（`com.hydrocraft.earthworks`） | 自动发现所有 `SupportsEarthworksExcavation == true` 的表面执行质量守恒挖/推/松/装卸 |
| **Machinery（轻量旧桥）** | `SoilEarthworksBridge`（`com.hydrocraft.soil.machinery`） | 仅需轻量单层挖填时放置于场景；工程级土方请直接选用 `com.hydrocraft.earthworks` |
| **Water / Watercraft** | `SoilWaterDepthBridge`、`SoilWaterWetness`（`com.hydrocraft.soil.water`） | 地面挂 `SoilWaterWetness`，水面挂 `SoilWaterDepthBridge` 同步实时水底深度 |
| **Puddles 水花** | `SoilWheelWaterInteraction`（`com.hydrocraft.soil.puddles`） | 挂在车辆上并绑定水花粒子，自动驱动弹道水膜与落水泡沫 |

---

## 五、常用 Editor 菜单与自动化自检

- `Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain`：在选中 Terrain 上创建无缝挖掘工地
- `Tools > HydroCraft Soil > Create Snow Sand Mud Showcase`：创建雪/沙/泥/草联合演示场
- `Tools > HydroCraft Soil > Run Core Diagnostics` / `Run Integration Diagnostics` / `Run Puddle Diagnostics`：共 21+ 项全自动诊断（含 `TerrainExcavationPatch` 对齐、打洞、优先级覆写与无损还原测试）
