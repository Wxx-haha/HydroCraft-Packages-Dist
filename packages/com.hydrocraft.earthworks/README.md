# HydroCraft Earthworks (`com.hydrocraft.earthworks` v1.2.2)

面向 **Unity 6 + URP 17** 的真实物理**质量守恒土方作业插件**，构建于 `com.hydrocraft.soil` 之上，通过零耦合可选桥接程序集 `HydroCraft.Earthworks.Machinery`（闭源 Dist 中为独立包 `com.hydrocraft.earthworks.machinery`）无缝驱动 `com.hydrocraft.machinery` 液压挖掘机、推土机、松土器与自卸卡车。

> **深度文档直达**：
> - **[完整 API 参考手册（25 个公开类型全量字段与签名）](Documentation~/API_Reference.md)**
> - **[多轴 FBX 装配、硬度反馈与调参指南](Documentation~/Setup_And_Tuning_Guide.md)**
> - **[全套件 7 大实战配方](../../docs/SCENARIO_RECIPES.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)**

---

## 一、核心能力与系统架构

```mermaid
flowchart LR
    subgraph Tools["作业工具求解器 (Earthworks)"]
        Bucket["EarthworksBucketAgent<br/>挖斗挖掘/9点防穿地/孔口倒土"]
        Blade["EarthworksBladeAgent<br/>推土滚堆/侧倾分土/脱土"]
        Ripper["EarthworksRipperAgent<br/>多齿破松原状土"]
        Bed["EarthworksHaulBedAgent<br/>2D偏心堆叠/后或侧翻卸土"]
    end

    subgraph Core["全局协调与物理核心"]
        Coord["EarthworksWorldCoordinator<br/>地表路由 / 碰撞过滤 / 质量审计"]
        Mech["SoilCuttingMechanics<br/>McKyes切削 + Terzaghi承载 + 基岩硬止"]
        Pour["EarthworksPourStreamSystem<br/>弹道抛土包 + 零GC粒子池"]
    end

    subgraph Bridge["可选零耦合机械桥接"]
        MBridge["MachineryEarthworksBridge<br/>雅可比油压回灌 + 支起履带"]
        Binder["MachineryEarthworksRigBinder<br/>单机覆写参数"]
    end

    Soil["com.hydrocraft.soil<br/>SoilLayeredSurface / TerrainExcavationPatch"]

    MBridge --> Tools
    Binder -.-> MBridge
    Tools --> Coord
    Tools --> Mech
    Tools --> Pour
    Pour --> Bed
    Pour --> Soil
    Coord --> Soil
```

| 能力模块 | 核心组件 | 亮点特性 |
| :--- | :--- | :--- |
| **挖掘机 / 装载机挖斗** | `EarthworksBucketAgent`、`EarthworksBucketFillVisual` | 扫掠切土、多地层质量包、9 点全钢背/斗底探针（收斗下压零穿地并平滑支起前履带）、15×15 有机隆起自然休止角碎土堆、按休止角孔口抛物线倒土 |
| **推土机铲刀** | `EarthworksBladeAgent`、`EarthworksBladeWaveVisual` | 挡土防倒灌屏障、正前方饱和滚动土堆与波浪网格、侧倾/斜角定向侧排成垄、抬铲/倒车自然脱土成堆、静止零突变 |
| **后置多齿松土器** | `EarthworksRipperAgent` | 多齿扫掠破松原状高粘聚黏土并产生严格守恒的膨松隆起，大幅降低后续推土与挖掘阻力 |
| **自卸车厢 / 料斗** | `EarthworksHaulBedAgent`、`EarthworksHaulBedVisual` | 车厢局部 2D 落点堆叠高度网、偏心质心与转动惯量注入驱动悬架下沉、支持**后翻/前翻/左右侧翻**全朝向滑落卸土 |
| **3D 土壤硬度与液压反馈** | `SoilCuttingMechanics`、`MachineryEarthworksBridge` | 区分松土/表土/硬黏土/砂砾/基岩硬度，经雅可比转置向液压油缸回灌油压（触发 350 bar 溢流），并在强力下压时平稳支起履带 |
| **全朝向与全吨位通用** | G1–G8 通用化架构 | 全部视觉与求解器支持 24 种 3D 正交 FBX 局部朝向；HUD `[支撑抬升]` 采用无量纲车重比（兼容 1 吨微挖至 400 吨矿卡） |

---

## 二、安装方式（`Packages/manifest.json`）

> 强依赖 `com.hydrocraft.soil`。若与 `com.hydrocraft.machinery` 联合使用，闭源 Dist 模式需额外声明 `com.hydrocraft.earthworks.machinery`。

```json
{
  "dependencies": {
    "com.hydrocraft.soil": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.2",
    "com.hydrocraft.earthworks.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.2"
  }
}
```

*(GitHub 官方闭源仓将域名前缀换为 `https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git`；源码仓可省略 `.earthworks.machinery` 行。)*

---

## 三、5 分钟快速体验

1. 在 Unity 菜单点击 **`Tools > HydroCraft Earthworks > Create Joint Earthworks Site Demo Scene`**，一键生成含多地层工地、履带挖掘机、6×6 自卸车与重型推土机的物理联动作业场景。
2. 点击 **Play**，体验挖土装车、举升自卸、推土成堆与松土破土。
3. 右下角 `EarthworksTelemetryHUD` 实时展示斗/铲/车厢载重、3D 土壤硬度、承载支反力、`[支撑抬升]` 指示与全场质量守恒误差（`±0.0000 kg`）。

### 内置菜单与自动化自检
- `Tools > HydroCraft Earthworks > Create Joint Earthworks Site Demo Scene`：生成联合土方演示场景
- `Tools > HydroCraft Earthworks > Run Core Self-Test`：8 项核心自检（`T01`–`T08`，含多轴 FBX 旋转、侧翻货箱与 3 吨微挖验证）
- `Tools > HydroCraft Earthworks > Run Machinery Bridge Integration Test`：6 项端到端多刚体联调测试（`I01`–`I06`）

---

## 四、最小场景装配清单（与 Machinery 联用）

1. **准备可挖掘地面**：
   - 独立网格工地：`MeshSoilSurface`（烘焙分块网格）+ `SoilLayeredSurface`（指定 `SoilStratigraphyProfile`）+ `SoilVehicleSurface`。
   - 超大 Unity Terrain 工地：外围 Terrain 挂 `TerrainSoilSurface(wheelPhysicsOnly = true)`，在工地处通过 `Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain` 嵌合 `TerrainExcavationPatch`（详见 [Terrain 无缝工地指南](../com.hydrocraft.soil/Documentation~/Terrain_And_Stratigraphy_Guide.md)）。
2. **放置全局协调器**：在场景中新建空物体 `EarthworksWorld`，挂载：
   - `EarthworksWorldCoordinator`（可指定 `EarthworksConfig` 资产）
   - `MachineryEarthworksBridge`（自动扫描并接管场景中全部 `ExcavatorBucketTool`、`DozerBladeTool`、`RipperTool`、`DumpBedTool` + `BulkMaterialReceiver`）
   - （可选）`EarthworksTelemetryHUD`
3. **（可选）单机个性化调优**：在任意机械根节点挂载 `MachineryEarthworksRigBinder`，即可独立覆写该设备的铲容、侧排灵敏度、倒土速率、货箱滑落角、支起倾角上限与松土材质。

---

## 五、最小 C# 业务对接示例

```csharp
using HydroCraft.Earthworks;
using HydroCraft.Earthworks.Machinery;
using UnityEngine;

public sealed class EarthworksJobMonitor : MonoBehaviour
{
    public MachineryEarthworksBridge bridge;

    public void PrintSiteReport()
    {
        var coord = EarthworksWorldCoordinator.Instance;
        if (coord == null) return;

        EarthworksWorldMassAudit audit = coord.AuditWorldMass();
        Debug.Log($"[土方计量] 挖斗={audit.inBucketsMassKg:F1}kg, 推土铲={audit.inBladesMassKg:F1}kg, " +
                  $"自卸车={audit.inHaulBedsMassKg:F1}kg, 守恒误差={audit.conservationErrorKg:+0.0000;-0.0000}kg");
    }

    public void ResetSite()
    {
        EarthworksWorldCoordinator.Instance?.ResetAllEarthworks();
    }
}
```
