# HydroCraft Watercraft (`com.hydrocraft.watercraft` v1.2.2) — 水上与水下载具物理插件

> **深度文档直达**：
> - **[完整 API 参考手册（38 个公开类型全量签名）](Documentation~/API_Reference.md)**
> - **[全套件文档总地图](../../docs/INDEX.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)** · **[7 大实战配方](../../docs/SCENARIO_RECIPES.md)**

可选土壤支持通过既有水域查询接口接入：WaterBody 添加 `SoilWaterDepthBridge` 后，船体/两栖车辆可读取变化后的水底深度；陆地车辙由 Landcraft 车轮完成。参见 [HydroCraft Soil](../com.hydrocraft.soil/README.md)。

`com.hydrocraft.watercraft` 是一套严格解耦、即插即用的 **Unity 6 + URP 17** 水上/水陆两栖/水下载具刚体浮力与推进物理 UPM 插件。

本插件**仅依赖** `com.hydrocraft.water` 的公开查询接口（`IWaterSurface`、`WaterSystemManager`、可选 `WaterInteractionSystem` 与 `WaterHullMask`），不硬编码任何场景名称、Layer、Tag 或外部 FBX 模型，可直接移植至任意使用 HydroCraft Water 的项目。

> **UPM Git 安装前置依赖提示**：由于 Unity Package Manager 不支持在包的 `package.json` 内解析 Git URL 传递依赖，使用 **Package Manager > Install package from git URL...** 逐个安装时，请**先安装 `com.hydrocraft.water`**，再安装本包：
> 1. `https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.water#v1.2.2`
> 2. `https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.2`
> （或将域名替换为 GitHub 源码/Dist 仓库地址，详见 [选包与依赖指南](../../docs/PACKAGE_SELECTION_GUIDE.md)。）

---

## 一、核心能力一览

| 模块 | 核心组件 | 物理模型与特性 |
| :--- | :--- | :--- |
| **精确浮力与流体动力** | `WatercraftHull`、`WatercraftHullBurstSolver`、`WatercraftHullMeshGenerator` | Burst 加速的水线三角形精确裁剪静水压强积分（阿基米德误差 `< 0.01%`）、经典压心与稳心复原力矩、纵向流线型阻力 + 垂向拍击阻尼、龙骨抗侧滑、高速滑行艇升力、球冠浮筒网格、浅滩搁浅 `UKC` 检测与摩擦力 |
| **模块化推进与舵面** | `PropellerThruster`、`WaterjetThruster`、`RudderSurface`、`WatercraftPropulsionVfx`、`WatercraftController` | 固定轴 / 可转向舷外机 / 艏侧推（`Q/E`）、矢量喷水推进与倒车斗、差异化水面特效（喷水“公鸡尾”水柱/倒车制动水幕、螺旋桨沸水带与转弯飞溅、侧推横向湍流、潜艇水下上升微气泡）、进速比衰减、离水空转失速保护、上游桨洗舵效与 `1–4` 舰队切换 |
| **物理进水与沉没** | `WatercraftFloodingSystem`、`BilgeWaterRenderer` | 8 点舷墙宽顶堰越浪进水、Torricelli 船体破口渗水（$Q = C_d A \sqrt{2gh}$）、触礁自动破损、舱底自由液面晃动重心偏移（渐进横倾/倾覆）、半透明晃动舱底积水着色器、抽水泵（`P`）、沉没自动关闭 `WaterHullMask` |
| **水陆两栖驱动** | `AmphibiousDriveModule` | 基于 Unity `WheelCollider` 的 **陆地 ↔ 浅滩涉水 ↔ 深水航行** 无缝切换；滩涂爬坡时自动混合四轮驱动与船尾喷水推进 |
| **潜艇压载与定深** | `SubmersibleBallastModule` | 精确中性浮力标定、压载水舱充排、**定深 PID 自动驾驶**（`Q` 下潜 / `E` 上浮 / `Space` 紧急吹除）、首尾水翼升降舵、三维静水压强（`atm`/`bar`）与耐压极限深度（Crush Depth）告警 |
| **尾流、相机与 HUD** | `WatercraftWaterCoupler`、`WatercraftCameraRig`、`WatercraftTelemetryHUD` | 逐帧插值 SDF 船体尾浪与高速船首劈波浪冠、程序化船首飞沫、追随/驾驶舱/自由三模式相机（自动同步水体中心）、右上角零依赖可折叠海事仪表盘 |

---

## 二、快速上手（5 秒体验四载具演示）

1. 在 Unity 顶部菜单依次执行：
   - （可选，若场景尚无海岸地形）`Tools > HydroCraft Water > Setup Terrain Coastal Demo`
   - `Tools > HydroCraft Watercraft > Setup 4-Vehicle Showcase Demo`
2. 点击 **Play**，即可直接驾驶并按 **`1 / 2 / 3 / 4`** 秒切全部 4 种载具：

| 快捷键 | 载具名称 | 类型 | 亮点体验 |
| :---: | :--- | :--- | :--- |
| **`1`** | **Interceptor** | 滑行快艇 | 开放式干船舱（`WaterHullMask`）、高速滑行抬首、转向内倾、凯尔文 V 形尾浪；可在右侧 HUD 点 **`Breach Hull`** 体验破口进水、舱底晃动积水、按 **`P`** 抽水或下沉 |
| **`2`** | **Vanguard** | 海警巡逻舰 | 33 吨排水型双桨双舵重舰、零速桨洗转向、**`Q / E`** 艏侧推港内横移靠泊、后工作甲板越浪/进水 |
| **`3`** | **Nomad 4x4** | 水陆两栖车 | 出生在海岛沙滩上，按 **`W`** 直接冲入海湾无缝切换喷水推进，调头可直接沿浅滩爬回陆地（**`Space`** 手刹） |
| **`4`** | **Nautilus** | 科考潜艇 | 按 **`Q`** 下潜、**`E`** 上浮（释放即自动定深 PID 悬停）、**`Space`** 紧急吹除上浮；支持水下视角与 32m 耐压深度告警 |

### 通用操作键位

- `W / S` 或 `↑ / ↓`：油门前进 / 倒车
- `A / D` 或 `← / →`：转向 / 操舵
- `Q / E`：巡逻舰艏侧推横移 / 潜艇下潜与上浮
- `P`：开关舱底抽水泵
- `Space`：两栖车手刹 / 潜艇紧急吹除上浮
- `1 / 2 / 3 / 4`：切换载具
- `V`：切换 `OrbitFollow`（第三人称环绕）/ `Cockpit`（驾驶台第一人称）/ `FreeInspect`（自由视角）
- 鼠标右键拖拽 / 滚轮：环绕视角与远近缩放

---

## 三、如何接入自定义船体 / 载具

### 1. 给任意自定义 3D 船体添加精确浮力

1. 在船体根节点挂载 `Rigidbody`（建议开启 `Interpolation = Interpolate`）与 `WatercraftHull`。
2. 指定简化封闭碰撞/浮力网格至 `WatercraftHull.BuoyancyMesh`（推荐 80–400 三角面，须开启 `Read/Write`）；或点击 Inspector 的 **`Apply Preset`** 与 **`Auto-Calibrate Mass for Draft`** 自动按目标吃水（如 `42%`）计算真实排水质量。
3. 挂载 `WatercraftController` 与 `WatercraftWaterCoupler`，在船尾子物体添加 `PropellerThruster`（或 `WaterjetThruster` + `RudderSurface`）。
4. 若为开放式船舱，添加子物体挂载 `WaterHullMask`（默认 `DepthOvertopping` 模式），按需附加 `WatercraftFloodingSystem` 与 `BilgeWaterRenderer`。

### 2. 无侵入扩展新载具、替换输入与“电源打火/抛锚”等业务控制（开闭原则）

`WatercraftController` 采用纯接口四层管线：**`IWatercraftInput` → `IWatercraftControlModifier[]` → `IWatercraftSubsystem[]` → `IWatercraftPropulsor[] & RudderSurface[]`**。未来扩展任何新载具类型（摩托艇、多推进器混合舰）或新控制逻辑（电源打火、燃油、抛锚、风帆、水炮），均**无需修改插件源码或新增控制器 API**：

- **任意多推进装置组合**：在船体子物体下挂载任意数量的 `PropellerThruster`、`WaterjetThruster`、`RudderSurface`（`WatercraftHull.Category` 可选 `Custom` 或任意预设起步），`WatercraftController` 自动扫描并累加全部合力与力矩。
- **完全替换默认键盘输入**：关闭 `WatercraftController.AutoAddDefaultKeyboardInput = false`，然后通过 Inspector 拖入或调用 `SetCustomInputProvider(myInput)` 接入自定义输入源（手柄 / VR / 外设船舵 / AI）。
- **通过 `IWatercraftControlModifier` 接入电源/打火/油耗/限速（中间件拦截链）**：

```csharp
using HydroCraft.Watercraft;
using UnityEngine;

public sealed class BoatIgnitionModifier : MonoBehaviour, IWatercraftControlModifier
{
    public bool powerOn;
    public bool engineRunning;
    public int ModifierPriority => 0;

    public void ModifyControl(WatercraftController controller, ref WatercraftControlInput input, float dt)
    {
        if (!powerOn)       { input.steer = 0f; input.lateralThrust = 0f; } // 断电：液压舵与侧推禁用
        if (!engineRunning) { input.throttle = 0f; }                        // 未打火：推油门无推力
    }
}
```

- **通过 `IWatercraftSubsystem` 接入全新物理子系统（如抛锚、风帆、水翼、绞盘）**：实现 `IWatercraftSubsystem` 并挂载到载具上即可自动随 `FixedUpdate` 步进与随 `ResetUpright()` 复位（内置的 `AmphibiousDriveModule` 与 `SubmersibleBallastModule` 均基于该接口实现）。

### 3. 自定义 AI 领航示例（`IWatercraftInput`）

```csharp
using HydroCraft.Watercraft;
using UnityEngine;

public sealed class PatrolWaypointHelmsman : MonoBehaviour, IWatercraftInput
{
    public Transform targetWaypoint;

    public WatercraftControlInput SampleInput(WatercraftController controller, float dt)
    {
        if (targetWaypoint == null) return WatercraftControlInput.Zero;

        Vector3 toTarget = targetWaypoint.position - controller.transform.position;
        toTarget.y = 0f;
        float dist = toTarget.magnitude;
        if (dist < 4f) return WatercraftControlInput.Zero;

        float angle = Vector3.SignedAngle(controller.transform.forward, toTarget.normalized, Vector3.up);
        return new WatercraftControlInput
        {
            throttle = Mathf.Clamp01(dist / 25f),
            steer = Mathf.Clamp(angle / 35f, -1f, 1f)
        };
    }
}
```

将该组件挂在船上并赋给 `WatercraftController.SetCustomInputProvider(...)` 即可实现完全物理化的 AI 航行。

### 3. 运行时常用 C# API 速查

```csharp
// 1. 读取浮力与航行遥测
WatercraftHull hull = vessel.GetComponent<WatercraftHull>();
WatercraftHullTelemetry tel = hull.Telemetry;
Debug.Log($"航速: {tel.speedKnots:F1} 节, 吃水: {tel.submergedFraction * 100f:F0}%, 龙骨富余水深: {tel.minUnderKeelClearance:F1}m");

// 2. 订阅搁浅事件
hull.OnGrounded += (impactSpeed, worldPos) => Debug.Log($"船底触礁！速度 {impactSpeed:F1} m/s");

// 3. 运行时制造船体破口、启动抽水泵、或修复排空
WatercraftFloodingSystem flood = vessel.GetComponent<WatercraftFloodingSystem>();
flood.AddBreach(new Vector3(0.8f, -0.4f, -0.6f), areaSqM: 0.06f);
flood.BilgePumpActive = true;
flood.OnSunk += f => Debug.Log("船只已沉没，WaterHullMask 已自动关闭！");
flood.RestoreAndDrain();

// 4. 潜艇定深自动驾驶与紧急上浮
SubmersibleBallastModule sub = vessel.GetComponent<SubmersibleBallastModule>();
sub.TargetDepthMeters = 15f;            // 自动下潜并在 15m 精准悬停
sub.TriggerEmergencySurfaceBlow();      // 紧急吹除主压载舱快速上浮

// 5. 订阅 6-DOF 惯性真值与原始碰撞事件（供外部独立六自由度平台或业务评分系统消费）
WatercraftHullTelemetry t = hull.Telemetry;
// t.headingDeg, t.heelAngleDeg, t.trimAngleDeg, t.heaveDisplacementM, t.heaveVelocityMs,
// t.draftMeters, t.localLinearAccelerationMs2, t.localAngularVelocityDegS, t.netAerodynamicWindForce
hull.OnHullCollision += evt =>
{
    Debug.Log($"碰撞部位={evt.hitZone}, 冲击速度={evt.impactSpeedMs:F2}m/s, 冲量={evt.impulseMagnitudeNs:F0}N·s");
};

// 6. 气动受风 & 外部局部风场/下洗气流注入
hull.SetExternalWindVelocity(new Vector3(8f, -6f, 0f)); // 叠加局部风场（离开时传 Vector3.zero 清除）

// 7. 双机分离视景端“远端镜像代理模式”（Kinematic 状态下继续驱动船体尾流、船首飞溅与螺旋桨水花）
hull.RemoteVisualProxyMode = true;
hull.ApplyRemoteState(netPos, netRot, netVel, netAngVel, isInWater: true);
controller.InjectControlInput(netRemoteControlInput);

// 8. 通用系缆单向受拉物理（MooringTetherSubsystem，实现 IWatercraftSubsystem）
var mooring = vesselGo.AddComponent<MooringTetherSubsystem>();
int bowId = mooring.AttachLine(new Vector3(0f, 0.3f, 2.2f), bollardWorldPos, restLengthMeters: 5.5f, label: "BowLine");
mooring.AdjustLineLength(bowId, 4.2f);   // 绞盘收缆
mooring.OnLineSnapped += line => Debug.Log($"系缆超载断裂: {line.label}");
mooring.DetachAllLines();

// 9. 程序化切换玩家控制载具
WatercraftController.SwitchToVehicleSlot(3); // 切换至第 4 艘载具（0-based）
```

---

## 四、自动化物理自检（24 项全覆盖）

执行 `Tools > HydroCraft Watercraft > Advanced > Run All Self-Diagnostics (24 Tests)` 可一键在几百毫秒内验证全部核心物理定律：

- **M1（1–6 项）**：封闭网格高斯体积、半浸/全浸阿基米德精确浮力（误差 `< 0.5%`）、零水平静水偏移、横倾稳心复原力矩、230 面 10 浪 Burst 求解性能（`~0.5ms/step`）、浮筒球冠体积与浅滩 `UKC` 搁浅检测。
- **M2（7–10 项）**：螺旋桨正/倒推力及离水 `0N` 空转失速、舵面转向力矩符号与零速桨洗舵效、喷水推进倒车斗与空转、控制器与尾流耦合器完整生命周期。
- **M3（11–14 项）**：Torricelli 破口精确流量（误差 `< 0.5%`）、舷墙越浪干湿对比、舱内自由液面增重与重心侧移、抽水泵排空及沉没自动关闭 `WaterHullMask`。
- **M4（15–18 项）**：两栖车 `Land / SurfTransition / Water` 模式切换、潜艇中性浮力精确标定（误差 `< 0.8%`）、定深 PID 下潜/吹除响应、水下静水压强与耐压深度告警事件。
- **OCP 解耦、6-DOF 遥测、远端代理与系缆（19–24 项）**：`IWatercraftControlModifier` 电源门控、`IWatercraftSubsystem` 生命周期、6-DOF 惯性遥测与 WMO 风速气动受风、双机 `RemoteVisualProxyMode` 尾流与推进 VFX 保持、系缆松弛零推力/拉紧弹性张力/绞盘收缆/超载断缆事件与复位解缆。
