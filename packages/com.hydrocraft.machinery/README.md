# HydroCraft Machinery (`com.hydrocraft.machinery`) 使用手册

Earthworks 的包内可选桥接通过新增 `IMachineryEarthworksPort` 接入铲斗、推土板和载荷容器，支持按工具绑定、几何读取、外部载荷所有权及实际接收量回执。Machinery 核心不引用 Earthworks，接入方式参见 [HydroCraft Earthworks](../com.hydrocraft.earthworks/README.md)。

已有的 `ISoilInteractionBackend` 仍可通过 `SoilEarthworksBridge` 接入基础地形挖填、堆土与载荷反馈，参见 [HydroCraft Soil](../com.hydrocraft.soil/README.md)。

面向 **Unity 6 + URP 17** 的独立、零强制依赖**真实物理多刚体液压工程机械插件**。严格遵循职责分离（物理执行器零键盘/零 HUD/零视觉连杆耦合），可直接用于静态塔吊/门机，也可通过条件编译桥接零耦合嵌入 `com.hydrocraft.landcraft` 与 `com.hydrocraft.watercraft`，并通过标准接口可选接入 `com.hydrocraft.soil`。

---

## 一、纯物理执行器与自由组合视觉连杆

- **纯物理执行器**：`HydraulicCylinderActuator` / `HydraulicMotorActuator` / `PhysicalWinchHoist` / `ConcretePumpUnit` 仅包含物理力学、任意字符串 `ChannelId`、任意整数 `PriorityOrder`、`ManagedByValveBank` 与 LMI 安全极性，**完全不绑定 `KeyCode`、`ShowInHud` 或任何特定视觉油缸**。
- **自由组合视觉机构（`Runtime/Visuals/`）**：
  - `VisualHydraulicCylinderLink`：可按需自由挂载 0、1、2（如挖机双联并行举升缸）或 N 个，支持任意美术模型本地朝向轴（`+Z/-Z/+Y/-Y/+X/-X`）。
  - `VisualFourBarLinkage`：精确平面余弦定理四杆连杆求解器（挖机铲斗 H 型摇杆 + 狗骨连杆、装载机 Z 型反转连杆等），实时解算铰点 `KnucklePinTransform` 供 `VisualHydraulicCylinderLink` 瞄准。

---

## 二、外部可配置输入与设备无关 HUD

- **外部键位表**：`MachineryKeyboardInput` 支持通过 `MachineryInputBindingAsset`（ScriptableObject）或运行时调用 `ApplyBindings(...)` / `BindChannel(channelId, posKey, negKey)` 从外部配置表自由绑定/解绑按键。使用手柄、摇杆、VR、硬件总线或 AI 控制时，将 `MachineryRig.AutoAddKeyboardInput = false` 并接入自定义 `IMachineryInput` 即可完全脱离键盘。
- **全中文 HUD（`MachineryTelemetryHUD`）**：自行管理隐藏通道与同通道去重，通过 `MachineryRig.InjectChannelHold` 直接驱动液压通道（无键盘组件时仍 100% 可用），仅在挂载 `MachineryKeyboardInput` 时动态显示对应快捷键提示。

默认键位表（均可外部重映射）：
- **`J / ;`**：回转平台 360° 过阻尼无回弹回转
- **`T / G`**：主大臂 / 挖机动臂 / 叉车门架升降 / 推土铲升降 / 泵车一节臂 / 装载机大臂
- **`Y / H`**：二节伸缩臂 / 挖机斗杆 / 泵车二节臂
- **`[ / ]`**：挖机铲斗 / 叉车门架倾仰 / 推土铲侧倾 / 装载机铲斗 / 泵车三节臂 / 海上抓斗
- **`- / =`**：后置松土器 / 泵车四节臂
- **`N / M`**：卷扬吊钩上升与下放
- **`O`** / **`P`** / **`, / .`**：支腿一键展收 / 自动调平 / 手动微调二节支腿升降
- **`R`** / **`C`** / **`X`**：混凝土泵送启停 / 卷扬挂钩 / 海上波浪主动补偿 AHC

---

## 三、土方材质标注与自动化自检

- **显式材质标注**：使用 `EarthworksMaterialZone` 组件可直接指定任意地面/土堆的材质类型、剪切强度与容重，无需依赖 GameObject 命名猜测。
- **自动化物理自检**：
  - 核心自检（18 项）：`Tools > HydroCraft Machinery > Advanced > Run All Core Self-Diagnostics (18 Tests)`
  - 陆上桥接自检（4 项）：`Tools > HydroCraft Machinery > Advanced > Run Landcraft Bridge Diagnostics (4 Tests)`
  - 水上桥接自检（2 项）：`Tools > HydroCraft Machinery > Advanced > Run Watercraft Bridge Diagnostics (2 Tests)`
