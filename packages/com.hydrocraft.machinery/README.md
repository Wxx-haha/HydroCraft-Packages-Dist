# HydroCraft Machinery (`com.hydrocraft.machinery` v1.2.2)

面向 **Unity 6 + URP 17** 的独立、零强制依赖**真实物理多刚体液压工程机械插件**。严格遵循职责分离（物理执行器零键盘/零 HUD/零视觉连杆耦合），既可用于静态塔吊/港口门机，也可通过零耦合可选桥接嵌入 `Landcraft`（底盘/PTO/支腿锁止）、`Watercraft`（海上浮吊 AHC 波浪主动补偿）与 `Earthworks`（质量守恒真实土方作业）。

> **深度文档直达**：
> - **[完整 API 参考手册（75 个公开类型全量字段与通道常量）](Documentation~/API_Reference.md)**
> - **[液压多刚体装配、多连杆、多节伸缩缸与驾驶室操作杆指南](Documentation~/Rigging_And_Linkages_Guide.md)**
> - **[全套件 7 大实战配方](../../docs/SCENARIO_RECIPES.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)**

---

## 一、核心能力一览

```mermaid
flowchart LR
    In["IMachineryInput / 外部键位表<br/>(键盘 / 双摇杆 / CAN / AI)"] --> Mod["IMachineryControlModifier[]<br/>(教员接管 / 安全互锁 / 故障)"]
    Mod --> Rig["MachineryRig 总调度"]
    Rig --> HPU["HydraulicPowerUnit (HPU)<br/>排量/流量/溢流压/油温"]
    HPU --> VB["HydraulicValveBank<br/>按 PriorityOrder 流量分配"]
    VB --> Act["物理执行器<br/>Cylinder / Motor / Winch / Pump"]
    Rig --> Safe["LoadMomentIndicator (LMI)<br/>超载自动切断危险方向"]
    Rig --> Out["PhysicalOutriggerSystem<br/>物理支腿与自动调平"]
    Act --> Att["作业属具<br/>Bucket / Blade / Ripper / DumpBed / Fork / Grapple"]
    Act --> Vis["视觉与驾驶室<br/>MechanicalLinkageSolver / Telescopic / CabLever"]
    Att -.->|"IMachineryEarthworksPort"| EW["com.hydrocraft.earthworks"]
```

| 模块 | 核心组件 | 亮点特性 |
| :--- | :--- | :--- |
| **物理液压链** | `MachineryRig`、`HydraulicPowerUnit`、`HydraulicValveBank`、`HydraulicCylinderActuator`、`HydraulicMotorActuator` | 真实缸径/杆径算力、几何销轴动态力臂、过阻尼无回弹 360° 回转、土壤反力注入（`SetExternalReactionLoad`）与 350 bar 溢流憋压 |
| **安全与支撑** | `LoadMomentIndicator`、`PhysicalOutriggerSystem`、`PhysicalWinchHoist` | 倾覆力矩比预警与自动切断危险方向、碰撞实体液压支腿 + 自动调平、多倍率钢缆卷扬 + 海上波浪主动补偿 AHC |
| **作业属具** | `ExcavatorBucketTool`、`DozerBladeTool`、`RipperTool`、`DumpBedTool`、`BulkMaterialReceiver`、`ForkliftCarriageTool`、`HydraulicGrappleTool`、`ConcretePumpUnit` | 全部土方属具支持自定义局部轴（`localWidthAxis`/`localAttackAxis`/`localOpeningAxis`/`localDischargeAxis`）与显式 `FillVisualTransform` |
| **视觉机械与驾驶室** | `MechanicalLinkageSolver`、`VisualHydraulicCylinderLink`、`VisualTelescopicCylinderLink`、`VisualFourBarLinkage`、`MachineryCabLeverDriver` | 5 种工业多连杆拓扑防穿模求解、自卸车多节前顶油缸 0mm 防穿模逐节伸展、单轴/双轴先导摇杆与压力/LMI 表盘联动 |
| **跨包桥接** | `LandcraftMachineryBridge`、`ArticulatedFrameSteering`、`WatercraftMachineryBridge` | 发动机 PTO 联动、支腿展开自动锁止底盘、铰接车架折腰转向、船体升沉速度注入 AHC 卷扬 |

---

## 二、快速体验与内置菜单

1. **陆地工程工地演示**：**`Tools > HydroCraft Machinery > Create Land Engineering Site Demo Scene`**（一键生成汽车吊、履带挖掘机、平衡重叉车、重型推土机、混凝土泵车、铰接装载机与重型自卸车）
2. **海上浮吊 AHC 演示**：**`Tools > HydroCraft Machinery > Create Offshore Floating Crane Demo Scene`**
3. **几何力臂销轴验证台**：**`Tools > HydroCraft Machinery > Create Lever-Arm Geometry Pin Demo Scene`**
4. **自动化物理自检**：
   - 核心自检（20 项）：`Tools > HydroCraft Machinery > Advanced > Run All Core Self-Diagnostics (20 Tests)`
   - 陆上桥接自检（4 项）：`Tools > HydroCraft Machinery > Advanced > Run Landcraft Bridge Diagnostics (4 Tests)`
   - 海上桥接自检（2 项）：`Tools > HydroCraft Machinery > Advanced > Run Watercraft Bridge Diagnostics (2 Tests)`

### 默认键盘键位表（均可通过 `MachineryInputBindingAsset` 外部重映射）

| 快捷键 | 对应 `HydraulicChannelIds` | 典型功能 |
| :---: | :--- | :--- |
| **`J / ;`** | `Slew` (`"slew"`) | 上车转台 360° 回转 |
| **`T / G`** | `PrimaryBoom` (`"primary_boom"`) | 主大臂 / 挖机动臂 / 推土铲升降 / 叉车门架升降 / 泵车一节臂 |
| **`Y / H`** | `SecondaryStick` (`"secondary_stick"`) | 挖机斗杆 / 二节臂 / 泵车二节臂 |
| **`[ / ]`** | `ToolTilt` (`"tool_tilt"`) | 挖斗收放 / 推土铲侧倾 / 叉车倾仰 / 装载机翻斗 / 抓斗开合 |
| **`- / =`** | `RearRipper` (`"rear_ripper"`) | 推土机后置松土器 / 泵车四节臂 |
| **`U / I`**（或 HUD） | `DumpBed` (`"dump_bed"`) / `Telescopic` (`"telescopic"`) | 自卸货箱举升 / 吊车伸缩臂 |
| **`N / M`** | `HoistWinch` (`"hoist_winch"`) | 卷扬吊钩上升与下放 |
| **`O` / `P` / `, .`** | `Outriggers` | 支腿展收 / 自动调平 / 手动微调垂直支腿 |
| **`R` / `C` / `X`** | 功能开关 | 混凝土泵送 / 卷扬挂摘钩 / 海上波浪主动补偿 AHC |

---

## 三、外部控制与最小 C# 示例

```csharp
using HydroCraft.Machinery;
using UnityEngine;

public sealed class CustomBoomController : MonoBehaviour
{
    public MachineryRig rig;

    private void Awake()
    {
        // 脱离键盘与默认键位，改由代码/外设直接驱动
        rig.AutoAddKeyboardInput = false;
    }

    private void FixedUpdate()
    {
        var cmd = MachineryControlInput.Zero;
        cmd.SetChannel(HydraulicChannelIds.PrimaryBoom, 0.5f);     // 升大臂
        cmd.SetChannel(HydraulicChannelIds.SecondaryStick, -0.3f); // 伸斗杆
        rig.InjectControlInput(in cmd);

        // 读取实时液压与安全遥测
        MachineryTelemetry t = rig.Telemetry;
        if (t.lmiLevel == LmiSafetyLevel.OverloadCutout)
            Debug.LogWarning($"[LMI 切断] 倾覆比 {t.lmiTippingPercent:F1}% | 油压 {t.systemPressureBar:F0} bar");
    }
}
```
