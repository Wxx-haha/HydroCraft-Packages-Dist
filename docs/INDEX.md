# HydroCraft Unity 6 SDK 文档总地图（Documentation Hub）

欢迎使用 **HydroCraft 物理仿真套件（Unity 6 / URP 17）**。本目录是全套件 **6 个核心 UPM 包 + 10 个可选跨包桥接包**（共 **283 个公开运行时/桥接 API 类型**）的统一开发入口，同时适用于**源码开发模式**与**闭源二进制 Dist 分发模式（GitHub / Gitee）**。

---

## 一、5 秒定位：按你的业务目标直接出发

| 我想做什么？ | 推荐先看 | 涉及核心包（闭源 Dist 另加桥接包） |
| :--- | :--- | :--- |
| **第一次接入，不知道该装哪几个包** | [选包与依赖指南](PACKAGE_SELECTION_GUIDE.md) | 见 6 套现成 `manifest.json` 组合模板 |
| **给美术 FBX 推土机挂履带、多连杆铲刀与真实推土** | [实战配方 1：FBX 履带推土机](SCENARIO_RECIPES.md#配方-1自定义-fbx-履带推土机真实履带--多连杆--推土松土) | `landcraft` + `machinery` + `soil` + `earthworks`（Dist 加 `machinery.landcraft` + `soil.landcraft` + `earthworks.machinery`） |
| **给美术 FBX 挖掘机挂液压臂、挖斗与支起履带反馈** | [实战配方 2：FBX 履带挖掘机](SCENARIO_RECIPES.md#配方-2自定义-fbx-履带挖掘机挖土--倒土--硬度支起履带) | 同上 |
| **给美术 FBX 自卸卡车挂多节伸缩顶、货箱装载与后/侧翻卸土** | [实战配方 3：FBX 自卸卡车](SCENARIO_RECIPES.md#配方-3自定义-fbx-自卸卡车后翻与左右侧翻) | 同上 |
| **在超大 Unity Terrain 上嵌一块流畅的高精可挖掘工地** | [实战配方 4：Terrain 无缝工地](SCENARIO_RECIPES.md#配方-4超大-unity-terrain-无缝嵌入高精可挖掘工地) | `soil` + `earthworks`（`TerrainSoilSurface(wheelPhysicsOnly)` + `TerrainExcavationPatch`） |
| **做普通轮式车、重卡挂车、吊车支腿、绞盘或两栖涉水车** | [实战配方 5：轮式/特种/两栖载具](SCENARIO_RECIPES.md#配方-5自定义轮式车重卡挂车支腿吊车与两栖涉水) | `landcraft`（可选 `water` / `watercraft` / `soil`） |
| **做写实海洋/湖泊、船体浮力、进水沉没、潜艇或海上浮吊** | [实战配方 6：海洋船舶与海上浮吊](SCENARIO_RECIPES.md#配方-6自定义海域船舶进水潜艇与海上-ahc-浮吊) | `water` + `watercraft`（可选 `machinery`） |
| **接方向盘/双摇杆/CAN 硬件总线、AI、6-DOF 平台或联机同步** | [实战配方 7：外设/AI/遥测/联机](SCENARIO_RECIPES.md#配方-7业务层深度集成外设--ai--遥测--联机代理) | 全套件统一 `I*Input` / `I*ControlModifier` / `Telemetry` 契约 |
| **按类名查任意公开组件、接口、参数与命名空间** | [全套件 283 个公开 API 总目录](API_CATALOG.md) | 覆盖全部 6 核心包 + 10 桥接包（含 L1/L2/L3 推荐分层） |
| **遇到穿模、卡顿、轴向反了、桥接不生效等问题** | [常见问题与排障 FAQ](TROUBLESHOOTING_FAQ.md) | 覆盖 15+ 高频避坑方案 |

---

## 二、6 个核心包深度文档入口

每个核心包内部均包含 **入口 `README.md`** 与标准 UPM 隐藏目录 **`Documentation~/`**（源码仓与闭源 Dist 仓均完整携带，本地安装后亦可在 `Library/PackageCache/<包名>/Documentation~/` 中离线查阅）：

| 核心包 | 快速上手 `README` | 完整 API 参考（100% 公开类型） | 专题深度指南 |
| :--- | :--- | :--- | :--- |
| **`com.hydrocraft.earthworks`**（真实土方作业） | [README](../packages/com.hydrocraft.earthworks/README.md) | [API Reference](../packages/com.hydrocraft.earthworks/Documentation~/API_Reference.md) | [多轴装配与调参指南](../packages/com.hydrocraft.earthworks/Documentation~/Setup_And_Tuning_Guide.md) |
| **`com.hydrocraft.machinery`**（液压工程机械） | [README](../packages/com.hydrocraft.machinery/README.md) | [API Reference](../packages/com.hydrocraft.machinery/Documentation~/API_Reference.md) | [液压装配、多连杆与驾驶室指南](../packages/com.hydrocraft.machinery/Documentation~/Rigging_And_Linkages_Guide.md) |
| **`com.hydrocraft.landcraft`**（陆上载具动力学） | [README](../packages/com.hydrocraft.landcraft/README.md) | [API Reference](../packages/com.hydrocraft.landcraft/Documentation~/API_Reference.md) | [车辆与 FBX 履带装配指南](../packages/com.hydrocraft.landcraft/Documentation~/Vehicle_And_Track_Rigging_Guide.md) |
| **`com.hydrocraft.soil`**（可形变土壤与地形） | [README](../packages/com.hydrocraft.soil/README.md) | [API Reference](../packages/com.hydrocraft.soil/Documentation~/API_Reference.md) | [Terrain 无缝工地与多地层指南](../packages/com.hydrocraft.soil/Documentation~/Terrain_And_Stratigraphy_Guide.md) |
| **`com.hydrocraft.water`**（写实水体与 URP17） | [README](../packages/com.hydrocraft.water/README.md) | [API Reference](../packages/com.hydrocraft.water/Documentation~/API_Reference.md) | 见包内 `README.md` 与 `Samples~/RuntimeShowcase` |
| **`com.hydrocraft.watercraft`**（水上与水下载具） | [README](../packages/com.hydrocraft.watercraft/README.md) | [API Reference](../packages/com.hydrocraft.watercraft/Documentation~/API_Reference.md) | 见包内 `README.md` |

---

## 三、文档分层阅读规则（避免被 283 个类淹没）

全套 API 文档统一采用三级推荐标记，帮助你迅速区分“日常必用”与“底层内部”：

- 🟢 **L1 日常高频组件与入口**：80% 的项目只需关注这一层——直接挂在 GameObject 上的核心组件、配置资产与业务高频调用入口。
- 🔵 **L2 业务扩展接口、事件、遥测与枚举**：对接实体外设、自定义 AI、UI 仪表盘、联机同步或自定义材质/流场/深度后端时查阅。
- ⚪ **L3 底层求解器与框架内部契约**：通常由 L1 组件自动创建和调度，一般业务开发无需手动挂载或直接操作，仅作深度二次开发参考。

> **闭源二进制 Dist 用户提示**：在闭源分发仓库中，每个 `.dll` 同目录均附带完整同名 `.xml` 文档文件，在 **Rider / Visual Studio / VS Code** 中输入任意 `HydroCraft.*` 类型、属性或方法时会自动弹出悬停智能提示。
