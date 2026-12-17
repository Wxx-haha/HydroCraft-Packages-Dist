# HydroCraft Water (`com.hydrocraft.water` v1.2.1) 使用与 API 说明文档

> **深度文档直达**：
> - **[完整 API 参考手册（58 个公开类型全量签名）](Documentation~/API_Reference.md)**
> - **[全套件文档总地图](../../docs/INDEX.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)** · **[7 大实战配方](../../docs/SCENARIO_RECIPES.md)**

可选的实时可变形水底与湿土支持：添加 `SoilWaterDepthBridge` / `SoilWaterWetness`，详见 [HydroCraft Soil](../com.hydrocraft.soil/README.md)。`WaterBody.ExternalDepthProvider` 可覆盖局部水底，单点与批量采样均支持。

**HydroCraft Water** 是面向 **Unity 6 + URP 17** 设计的独立、即插即用写实水体仿真插件，专为**水上载具仿真（快艇、大型船舶、两栖载具、潜水器）**打造。整套插件打包为标准 UPM 包，不依赖项目特定 Layer / Tag / InputSystem / TMP，直接拷贝至任意 Unity 6 URP 项目的 `Packages/` 目录即可运行。

---

## 1. 核心特性总览

| 模块 | 核心能力 |
| :--- | :--- |
| **多形态水域自由切换** | 支持 **无限海洋 Clipmap LOD（`InfiniteClipmap`）**、**有界矩形湖泊/水池（`BoundedRect`）**、**自定义网格（`CustomMesh`）**，支持运行时无缝切换及多水域按优先级（`Priority`）重叠共存。 |
| **CPU / GPU 精确同步波浪** | 弥散关系 Gerstner 多层海浪（$\omega = \sqrt{gk}$），支持蒲福风级（Beaufort 0–12）自动频谱与自定义波层；CPU 3 轮逆映射误差 `< 0.6 mm`；支持 3D 水深轨道速度指数衰减（$e^{-kz}$）与浅水波幅衰减。 |
| **Burst SIMD 高性能批量采样** | 内置 `Unity.Jobs` + `Unity.Burst` 并行批采样器，1,024 个 3D 船体采样点耗时仅 **~0.35–0.5 ms**，零 GC 分配，直接支撑大型船舶多面片浮力与多船编队。 |
| **写实光学与海水能见度** | Beer-Lambert 光谱吸收、防前景渗色屏幕折射、Schlick 菲涅尔、GGX 太阳高光、逆光次表面散射（SSS）、双层无缝细节法线、可选实时平面反射，支持 **`Water Visibility (1m–65m)`** 直观调节水面透视与水下能见度。 |
| **URP 17 原生 RenderGraph 水下系统** | 零拷贝 RenderGraph 水下后处理：水下能见度与垂直水柱光谱衰减**随下潜深度真实变暗变浑**，支持色散水下焦散（Caustics）、动态波面分屏水线弯月面（Split Waterline）及水底仰望斯涅尔窗（Snell's Window）。 |
| **形状感应 2D SDF 交互波纹** | `512×512` 9-tap 各向同性 GPU 波动方程，支持精确 2D 轮廓 SDF（**旋转方框 `OrientedBox`、圆形 `Circle`、尖艏船体 `TaperedHull`**）排开/压迫水面、清晰的**双源波纹干涉**、涉水/拖动劈开 V 字尾迹及程序化水花飞溅粒子（Play/Edit 双态支持 Scene 拖动起浪）。 |
| **场景实时可编辑流场（`WaterFlowZone`）** | 零烘焙、所见即所得，在 Scene 窗口自由摆放/旋转/拖拽手柄创建 **涡流（`Vortex`）**、**定向洋流（`DirectionalCurrent`）**、**涌泉/排水口（`RadialSourceSink`）**，CPU 标量、Burst 批量与 GPU 水面 Shader 100% 实时同步（最多 16 个叠加）。 |
| **3D 船体挖空与视觉越浪（`WaterHullMask`）** | 默认 `DepthOvertopping` 模式：海浪低于船舷时保持 100% 干舱，风暴巨浪高过船舷时自动逐像素 3D 越浪漫过甲板；同时保留 `StrictStencilCutout` 供潜艇/水下封闭舱室使用。 |
| **地形与海底高度图系统** | 内置 `Seabed Heightmap Baker` 一键烘焙场景 `Terrain` 与海底地形，输出 $O(1)$ 双线性高度/法线查询资产与 GPU `RFloat` 贴图，同步驱动浅水减浪、岸线碎浪和船底龙骨净空（`UKC` / 搁浅判定）。 |
| **非破坏式运行时切换** | 支持 6 套写实环境预设间平滑过渡（`TransitionTo`）、运行时实时修改风级/风向/能见度/附加流速，以及完整配置 JSON 导出与导入，绝不污染磁盘上的 Profile 资产。 |

---

## 2. 系统架构与目录结构

```mermaid
flowchart LR
    subgraph Watercraft["上层应用 / 未来水上载具系统"]
        Craft["船体浮力 / 推进 / 潜水器 / 摄像机"]
    end

    subgraph Contract["唯一解耦契约"]
        IWS["IWaterSurface & WaterSystemManager"]
    end

    subgraph HydroCraft["com.hydrocraft.water 插件核心"]
        WB["WaterBody (RuntimeState & Transition)"]
        Wave["Gerstner / Calm + Burst Batch"]
        Depth["Terrain / Baked SeabedHeightmap"]
        Flow["Uniform / WaterFlowZone (CPU+GPU)"]
        Inter["WaterInteractionSystem (512px SDF)"]
        Render["WaterSurface + WaterHullMask + URP17 Underwater"]
    end

    Craft -->|"TrySampleWater / TrySamplePoint3D / Batch"| IWS
    IWS --> WB
    WB --> Wave
    WB --> Depth
    WB --> Flow
    WB --> Inter
    WB --> Render
```

### 包目录结构（`Packages/com.hydrocraft.water/`）

* `Runtime/Core/`：`IWaterSurface.cs`、`WaterSample.cs`、`WaterSystemManager.cs`、`WaterBody.cs`、`WaterClock.cs`
* `Runtime/Config/`：`WaterEnums.cs`、`WaterSubConfigs.cs`、`WaterProfile.cs`、`WaterRuntimeState.cs`
* `Runtime/Simulation/Waves/`：`WaterWaveModel.cs`、`GerstnerWaveModel.cs`、`WaterBurstBatchSampler.cs`
* `Runtime/Simulation/Flow/`：`IWaterFlowProvider.cs`、`WaterFlowZone.cs`
* `Runtime/Simulation/Depth/`：`IWaterDepthProvider.cs`、`SeabedHeightmapAsset.cs`
* `Runtime/Rendering/`：网格生成（Clipmap / BoundedRect）、Shader 绑定器、平面反射、`WaterHullMask`、URP 17 `WaterUnderwaterRendererFeature`、`WaterInteractionSystem` / `WaterInteractor`
* `Runtime/Debug/`：`WaterBuoyancyProbe.cs`（带吃水比例与阻尼的测试浮体）、`WaterRuntimeControlHUD.cs`（零依赖运行态控制台）
* `Shaders/`：`WaterGerstner.hlsl`、`WaterSurface.shader`、`WaterHullMask.shader`、`WaterUnderwaterPost.shader`、`WaterInteractionSim.shader`
* `Editor/`：菜单项、精简 `WaterBodyEditor`、`WaterFlowZoneEditor`、环境检查器 `WaterSetupValidator`、`SeabedBakerWindow`、`WaterDemoSceneBuilder`、`WaterSelfTest`

---

## 3. 快速上手与编辑器工作流

### 3.1 移植到任意新项目（30 秒完成）
1. 将整个 `Packages/com.hydrocraft.water/` 文件夹复制到目标 Unity 6 URP 项目的 `Packages/` 目录下（Unity 会自动识别加载）。
2. 打开菜单 **`Tools > HydroCraft Water > Setup Validator`**，若检测到 `Depth Texture`、`Opaque Texture` 或 `WaterUnderwaterRendererFeature` 未配置，直接点击对应的 **`Fix Now`** 一键自动修复。
3. 运行 **`Tools > HydroCraft Water > Setup Terrain Coastal Demo`** 一键体验完整海湾岛屿演示场景（含 Unity `Terrain`、烘焙海底、实时洋流与涡流、越浪敞口船、双吃水浮箱与运行态 HUD），直接点 Play 即可测试。

### 3.2 菜单速查

* **`Tools > HydroCraft Water >`**（高频常用工具）：
  * `Setup Terrain Coastal Demo`：一键创建完整 Terrain 海湾演示场景。
  * `Seabed Heightmap Baker`：打开海底高度图烘焙器（自建地形后使用 `Fit Active Terrain` → `Bake Seabed Heightmap` 一键烘焙并自动绑定到水面）。
  * `Create Flow Zone (Vortex)`：在当前 Scene 视角中心创建实时涡流区。
  * `Create Flow Zone (Directional Current)`：在当前 Scene 视角中心创建实时定向洋流通道。
  * `Setup Validator`：URP 管线配置检查与自动修复窗口。
  * `Advanced >`：高级/维护项（`Generate 6 Default Preset Assets`、`Install Underwater Feature on URP Renderer`、`Setup Mesh Coastal Demo (Legacy)`、`Run Self-Diagnostics` 13 项全量自检）。
* **`GameObject > HydroCraft Water >`**：快速创建无限海洋、平静湖泊、8 级风暴海、标定水池、物理浮标、物理浮箱、船体挖空 Mask、运行态 HUD 及流场区。

---

## 4. 核心组件配置说明

### 4.1 `WaterBody`（水体核心组件）
挂在场景水体对象（如 `HydroCraft_Ocean`）上，Inspector 已精简为 3 块高频配置 + 1 个默认折叠的高级栏：
1. **Water Preset & Domain**：指定 `WaterProfile` 资产、设置无限海洋跟随目标 `Follow Target`（默认跟随主相机）、一键切换 `Infinite Ocean` / `Bounded Lake`。
2. **Water Clarity & Optics**：
   * **`Water Visibility (m)`（1m–65m）**：统一控制水面透视清澈度与水下潜水能见度（`3m` 浑浊港口、`16m` 标准近海、`40m+` 清澈海岛）。
   * **`Planar Reflection`**：开关实时平面镜面反射（平静湖面/港口推荐开启，开阔大浪可关闭以节省一次反射渲染）。
3. **Terrain & Flow Zones**：
   * 关联 `Linked Terrain` 与烘焙的 `Seabed Heightmap`（右侧 **`Bake...`** 按钮可直达海底烘焙器）。
   * 一键 **`+ Add Vortex`** / **`+ Add Current`** 放置流场区，点击 **`Show Flow Arrows`** 可在 Scene 窗口常驻显示合成流场箭头。
4. **`▸ Advanced & Debug Tools`**（默认折叠）：包含多水域优先级 `Priority`、自定义网格/Shader、`RuntimeModifiers`、Gizmo 细项、快速天气测试与 JSON 导出。

### 4.2 `WaterFlowZone`（场景实时流场区）
直接挂在空物体上并放到海面任意位置，**无需烘焙，移动/旋转/拉手柄实时同步 CPU 物理与 GPU 水面**：
* **`Vortex`（涡流/漩涡）**：
  * `Radius`：影响外半径（Scene 中可拖青色球手柄）；
  * `Vortex Core Radius`：涡核眼墙半径（Scene 中可拖橙色球手柄）；
  * `Flow Speed`：切向转速（正数逆时针、负数顺时针，单位 m/s）；
  * `Inward Suction`：向心吸力（正数将船只/浮箱吸入涡心旋转）。
* **`DirectionalCurrent`（定向洋流/河道急流）**：
  * 使用 Unity 旋转工具（`E` 键）旋转物体，`transform.forward` 蓝色方向即为水流方向；
  * `Channel Size`：通道宽度与长度（Scene 中可直接拖拉锥形/方形手柄缩放）。
* **`RadialSourceSink`（涌泉/排水口）**：`Flow Speed > 0` 向外扩散，`< 0` 向内抽吸。

### 4.3 `WaterInteractionSystem` & `WaterInteractor`（形状感应波纹与尾迹）
* **`WaterInteractionSystem`**（挂在 `WaterBody` 同一对象上）：
  * 默认配置为高清晰非果冻参数：`512×512` 覆盖 `36m`（约 `7cm/px`）、`Displacement Scale = 0.09m`、`Height Damping = 0.990`（波纹传得远且干涉清晰）、`Simulate In Edit Mode = true`。
* **`WaterInteractor`**（挂在任意需要与水面交互的物体、浮箱、人物腿部或船体上）：
  * `Shape Mode`：默认 `AutoFromCollider`（自动把 `BoxCollider` 识别为精确旋转方框 `OrientedBox`，把 `Sphere/CapsuleCollider` 识别为 `Circle`；船艇可手动设为 `TaperedHull` 尖艏方艉轮廓）。
  * 同时追踪刚体速度与 `Transform` 位移，在 Play Mode 和 Edit Mode 下直接在 Scene 窗口拖动物体均可劈开水面产生波纹与干涉。

### 4.4 `WaterHullMask`（船体内部挖空与越浪）
在敞口船的船舷顶部开口处放一块朝上的 `Plane`（去除 `Collider`）并挂载 `WaterHullMask`：
* **`DepthOvertopping`（默认，推荐敞口船）**：海浪低于口盖时保持 100% 干舱；风暴巨浪高于船舷时自动漫过甲板。
* **`StrictStencilCutout`（推荐潜艇/水下密封舱）**：无论潜得多深都无条件挖空水体。

---

## 5. C# API 完整使用指南

所有运行时类型均位于命名空间 `HydroCraft.Water` 下；如果您的代码位于独立的 Assembly Definition (`.asmdef`) 中，只需在 `.asmdef` 的 **Assembly Definition References** 里添加 **`HydroCraft.Water.Runtime`** 即可引用。

```csharp
using Unity.Collections;
using UnityEngine;
using HydroCraft.Water;
```

### 5.1 核心水域查询 API（单点 / 3D 体积 / Burst 零 GC 批量）

推荐始终通过 `WaterSystemManager.Instance`（自动处理多水域重叠优先级）或直接持有 `IWaterSurface` 引用进行查询：

#### A. 单点水面查询（浮标、水面摄像机、水花触发）
```csharp
WaterSystemManager mgr = WaterSystemManager.Instance;
if (mgr != null && mgr.TrySampleWater(worldPos, out WaterSample sample))
{
    float waveY        = sample.surfaceHeight;   // 瞬时波面世界 Y 高度 (m)
    Vector3 waveNormal = sample.surfaceNormal;   // 波面单位法线
    Vector3 surfaceVel = sample.flowVelocity;    // 波浪轨道速度 + 洋流/涡流合成速度 (m/s)
    float seabedY      = sample.seabedHeight;    // 正下方海底世界 Y 高度 (m)
    float waterDepth   = sample.waterDepth;      // 总水柱深度 = surfaceHeight - seabedHeight (m)
    float foam         = sample.foamFactor;      // 浪尖碎浪白沫系数 [0..1]
    float density      = sample.fluidDensity;    // 液体密度 (kg/m^3，淡水 1000 / 海水 1025)
}
```

#### B. 3D 体积点查询（吃水浮力点、潜水器、深水螺旋桨、船底搁浅检测）
```csharp
if (WaterSystemManager.Instance.TrySamplePoint3D(hullPointWS, out WaterPointSample3D p3d))
{
    bool submerged    = p3d.isSubmerged;         // 是否浸没于瞬时波面之下
    float subDepth    = p3d.submersionDepth;     // 浸没深度 (surfaceHeight - point.y)，> 0 在水下
    Vector3 vel3D     = p3d.fluidVelocity3D;     // 随深度指数衰减的 3D 流体速度 (m/s)
    float pressurePa  = p3d.hydrostaticPressure; // 静水压强 (Pa，海面 101325 Pa，每深 10m 约 +1 atm)
    float ukc         = p3d.underKeelClearance;  // 龙骨下富裕水深 (point.y - seabedHeight)
    bool isGrounded   = p3d.isGrounded;          // 是否触底搁浅 (underKeelClearance <= 0)
}
```

#### C. Burst SIMD 零 GC 批量查询（推荐用于船舶多点浮力与舰队仿真）
当批量点数量 `>= 16` 且水域深度源为 `BakedHeightmap` 或 `ConstantDepth` 时，底层自动路由至 `[BurstCompile]` 多线程 `IJobParallelFor`：

```csharp
public class VesselBuoyancySampler : MonoBehaviour
{
    [SerializeField] private Vector3[] localHullPoints;

    private NativeArray<Vector3> _worldPoints;
    private NativeArray<WaterPointSample3D> _samples3D;

    private void Awake()
    {
        int n = localHullPoints.Length;
        _worldPoints = new NativeArray<Vector3>(n, Allocator.Persistent);
        _samples3D   = new NativeArray<WaterPointSample3D>(n, Allocator.Persistent);
    }

    private void FixedUpdate()
    {
        WaterSystemManager mgr = WaterSystemManager.Instance;
        if (mgr == null) return;

        for (int i = 0; i < localHullPoints.Length; i++)
        {
            _worldPoints[i] = transform.TransformPoint(localHullPoints[i]);
        }

        // 零 GC 并行批量采样所有船体采样点（1024 点约 0.4ms）
        mgr.SamplePoint3DBatch(_worldPoints, _samples3D);

        for (int i = 0; i < _samples3D.Length; i++)
        {
            WaterPointSample3D s = _samples3D[i];
            if (!s.isSubmerged) continue;

            // 使用 s.submersionDepth / s.fluidVelocity3D / s.surface.fluidDensity 计算浮力与阻力
            // 使用 s.isGrounded / s.underKeelClearance 检测船底触礁搁浅
        }
    }

    private void OnDestroy()
    {
        if (_worldPoints.IsCreated) _worldPoints.Dispose();
        if (_samples3D.IsCreated)   _samples3D.Dispose();
    }
}
```

> **提示**：同样提供仅查询表层的 `mgr.SampleWaterBatch(NativeArray<Vector3>, NativeArray<WaterSample>)`；`NativeArray` 支持传入 `Allocator.Temp`、`TempJob` 或 `Persistent`（内部已自带安全中转缓冲）。

---

### 5.2 运行时环境切换、天气平滑过渡与参数控制

所有修改只作用于 `WaterBody.RuntimeState` 内存副本，**绝不会改动磁盘上的 `WaterProfile` 资产**：

```csharp
WaterBody water = FindFirstObjectByType<WaterBody>();

// 1. 立即切换预设，或在 6 秒内平滑过渡到暴风雨海况（支持自定义 AnimationCurve）
water.ApplyProfile(calmLakeProfile);
water.TransitionTo(stormySeaProfile, duration: 6f);
water.TransitionTo(WaterProfile.CreateRuntimePresetCoastalReef(), duration: 4f);

// 2. 运行时动态切换水域几何形态
water.SwitchDomain(WaterDomainMode.InfiniteClipmap);
water.SwitchDomain(
    WaterDomainMode.BoundedRect,
    boundedSize: new Vector2(240f, 240f),
    boundedResolution: new Vector2Int(128, 128));

// 3. 动态调节海水能见度与水体颜色（持久生效且自动联动水下雾色）
water.SetWaterVisibility(visibilityMeters: 4.5f); // 4.5m 浑浊港湾
water.SetWaterVisibility(visibilityMeters: 38f);  // 38m 清澈热带海岛
water.ClearWaterVisibilityOverride();             // 恢复由当前 Profile 预设控制
water.SetWaterColors(
    shallow:    new Color(0.06f, 0.64f, 0.56f),   // 浅水热带翡翠色
    deep:       new Color(0.01f, 0.18f, 0.22f),   // 深海蓝绿
    subsurface: new Color(0.10f, 0.78f, 0.65f));  // 迎光波峰透射色
water.ClearWaterColorOverride();                  // 恢复由当前 Profile 控制

// 4. 非破坏式动态天气/海况微调、水位升降、雨滴涟漪与画质分级
water.SetSeaState(7.5f);                          // 蒲福风级 0..12
water.ClearSeaStateOverride();
water.SetWindDirection(135f);                     // 主风向/浪向 (度)
water.ClearWindDirectionOverride();
Vector3 windWS = water.GetWindVelocityWS();       // 获取 WMO 换算后的世界空间风速向量 (m/s)
water.SetWaveAmplitudeMultiplier(1.25f);          // 波幅倍率
water.SetAdditiveCurrent(new Vector3(1.5f, 0f, 0f)); // 叠加全局洋流 (m/s)
water.SetPlanarReflectionEnabled(true);           // 运行时开关实时平面反射
water.SetRainIntensity(0.75f);                    // 程序化水面雨滴涟漪强度 [0..1]
water.SetWaterLevel(targetWaterLevelY: 3.5f, transitionDuration: 6f); // 平滑升降水位（潮汐/蓄放水/城市内涝）
water.SetRenderQualityTier(WaterRenderQualityTier.High120FPS);        // Ultra / High120FPS / VRFast 零卡顿运行时切换

// 5. 场景地形与烘焙海底高度图绑定（跨 Play Mode / 预设切换持久生效）
water.SetSceneDepthSource(WaterDepthSourceMode.BakedHeightmap, myTerrain, myBakedSeabedAsset);

// 6. 运行时配置 JSON 快照导出与还原
string json = water.ExportStateToJson(prettyPrint: true);
water.ImportStateFromJson(json);

// 7. 订阅状态事件
water.OnConfigurationApplied += body => Debug.Log("水体参数已同步");
water.OnDomainSwitched       += (body, mode) => Debug.Log($"水域形态切换为: {mode}");
water.OnTransitionCompleted  += body => Debug.Log("天气平滑过渡完成");
water.OnWaterLevelChanged    += (body, levelY) => Debug.Log($"水位更新: {levelY:F2}m");
```

> **多光源与 VR 兼容说明**：`WaterSurface.shader` 已原生支持 URP Forward / Forward+ **附加点光源与聚光灯**（适配地下车库、夜航探照灯、港口照明），`WaterUnderwaterRendererFeature` 已全面支持 **Single-Pass Instanced Stereo VR** 双目逐眼射线重建。

---

### 5.3 代码动态创建与控制场景流场区（`WaterFlowZone`）与局部扰动源（`WaterSurfaceDisturbanceEmitter`）

```csharp
// 1. 在海面指定位置动态生成一个涡流（CPU 物理 + Burst + GPU 水面自动实时同步）
GameObject go = new GameObject("Dynamic_Whirlpool");
go.transform.position = new Vector3(20f, water.BaseWaterLevel, 10f);

WaterFlowZone vortex = go.AddComponent<WaterFlowZone>();
vortex.ZoneType         = WaterFlowZoneType.Vortex;
vortex.Radius           = 15f;   // 外圈影响半径 (m)
vortex.VortexCoreRadius = 3.0f;  // 涡核眼墙半径 (m)
vortex.FlowSpeed        = 4.5f;  // 正数逆时针，负数顺时针 (m/s)
vortex.InwardSuction    = 1.2f;  // 向心吸力 (m/s)
vortex.FalloffPower     = 1.5f;  // 边缘衰减指数

// 2. 生成弯曲峡谷/河道路径流场（Catmull-Rom 平滑转弯，弯道节点加权归一化不叠加速度）
WaterFlowZone river = go.AddComponent<WaterFlowZone>();
river.ZoneType        = WaterFlowZoneType.PathRibbon;
river.PathWidth       = 16f;
river.FlowSpeed       = 4.2f;
river.SmoothPathCurve = true;
river.SetPathWaypointsWorld(new[] { p0, p1, p2, p3 });

// 3. 局部范围水面雨滴涟漪区（纯水体涟漪，不含空中降水粒子，零冲突接入外部天气系统；支持 Circle / OrientedBox，最多 8 个）
WaterRainZone localRain = rainGo.AddComponent<WaterRainZone>();
localRain.Shape        = WaterRainZoneShape.Circle; // 或 OrientedBox
localRain.Radius       = 22f;
localRain.EdgeFeather  = 6f;
localRain.Intensity    = 0.9f;
float rainHere         = water.GetRainIntensityAt(boatPos); // 查询全局 + 局部合成雨量 [0..1]

// 4. 通用水面局部扰动源（可挂载在悬停直升机下方、瀑布底端或爆炸点，自动随高度衰减）
WaterSurfaceDisturbanceEmitter emitter = heliTransform.gameObject.AddComponent<WaterSurfaceDisturbanceEmitter>();
emitter.MaxEffectiveAltitude = 24f;
emitter.ImpactRadius         = 5.5f;
emitter.MaxOutwardWashSpeed  = 4.5f;
emitter.Intensity            = 1.0f;
```

---

### 5.4 水面波纹、船体劈浪与溅水 API（`WaterInteractionSystem` & `WaterInteractor`）

```csharp
// 1. 静态快捷 API：任意位置触发一次圆形溅水涟漪（如炮弹落水、跳跃入水）
WaterInteractionSystem.EmitWorldSplash(
    worldPos: hitPoint,
    radius: 1.2f,
    heightImpulse: -0.75f,
    foamImpulse: 0.85f);

// 2. 静态快捷 API：触发精确 2D 轮廓 SDF 排开波（快艇船体、方形货箱、涉水角色）
WaterInteractionSystem.EmitWorldShapeStamp(
    worldPos: boat.transform.position,
    halfExtentsXZ: new Vector2(1.8f, 4.2f),      // 半宽 1.8m，半长 4.2m
    yawRadians: boat.transform.eulerAngles.y * Mathf.Deg2Rad,
    shape: WaterInteractorShape.TaperedHull,     // 尖艏方艉船体轮廓
    pressMask: 1.0f,                             // 压水强度 [0..1]
    relativeVelocityXZ: relativeHorizVelocity,   // 相对水流的水平航速 (m/s)
    plungeImpulse: 0f,                           // 垂向拍浪冲量（向下拍击为负）
    foamImpulse: 0.75f);

// 3. 主动触发物体挂载的 WaterInteractor 溅水波纹 + 水花粒子爆发
WaterInteractor interactor = crateGo.GetComponent<WaterInteractor>();
interactor.EmitSplash(impulseMultiplier: 1.2f, foamMultiplier: 1.0f);

// 4. 清空当前全部波纹 / 重置为 512px 高清默认参数
water.InteractionSystem.ClearSimulation();
water.InteractionSystem.ApplyRealisticDefaults();
```

---

### 5.5 船体挖空与进水/倾覆控制 API（`WaterHullMask`）

```csharp
WaterHullMask hullMask = boat.GetComponentInChildren<WaterHullMask>();

// 敞口船正常航行：低于船舷干舱，巨浪高过船舷自动 3D 越浪
hullMask.CutoutMode = WaterHullMaskMode.DepthOvertopping;

// 潜艇或水下封闭舱室：无条件保持内部干燥
hullMask.CutoutMode = WaterHullMaskMode.StrictStencilCutout;

// 当船体彻底进水沉没或倾覆（侧倾 > 90°）时，关闭挖空让海水灌满全船
hullMask.MaskActive = false;
```

---

### 5.6 仿真时钟与多水域管理（`WaterSystemManager`）

```csharp
WaterSystemManager mgr = WaterSystemManager.Instance;
mgr.TimeScale         = 1.0f;  // 全局水波时间缩放（可用于子弹时间/慢动作回放）
mgr.PauseSimulation   = false; // 暂停波浪推进（方便静态校准吃水线）
mgr.AnimateInEditMode = true;  // Scene 编辑态波浪动画开关

// 多水域共存时，高优先级水域自动覆盖低优先级（例如港口内池 priority=10 覆盖外海 priority=0）
harborWaterBody.Priority = 10;
oceanWaterBody.Priority  = 0;
```

---

## 6. 面向下一阶段（水上载具物理系统）的对接规范

为保持严格插件解耦，后续水上载具系统（`com.hydrocraft.watercraft`）**只依赖 `IWaterSurface` 与 `WaterSystemManager`**：

1. **浮力与流体阻力**：在载具 `FixedUpdate` 中通过 `SamplePoint3DBatch` 批量获取船体网格/多浮体点的 `submersionDepth`、`fluidVelocity3D` 与 `surface.fluidDensity`，结合阿基米德排水体积、粘性/形状阻力与滑行升力施加 `AddForceAtPosition`。
2. **越浪进水与搁浅判定**：
   * 沿船舷干舷一圈采样 `submersionDepth > 0` 检测物理越浪进水，累积舱内积水量（增加质量并驱动独立积水液面）；船体倾覆/满水时设置 `WaterHullMask.MaskActive = false`。
   * 沿船底龙骨采样 `underKeelClearance <= 0`（`isGrounded`）触发触礁摩擦阻力、搁浅音效与船体损伤。
3. **潜水器深度与耐压**：直接读取 `p3d.hydrostaticPressure`（Pa）与 `p3d.submersionDepth` 驱动压载水舱浮力平衡与深水耐压告警；深度越深，水下后处理会自动呈现真实深海暗蓝微光与缩短能见度。
4. **船体尾流与螺旋桨白沫**：在船体挂载 `WaterInteractor`（`Shape Mode = TaperedHull`）并在螺旋桨处按油门调用 `WaterInteractionSystem.EmitWorldStamp` 即可自动画出真实 V 字开尔文尾浪与白色航迹。

---

## 7. 性能与使用建议

* **Terrain 自建关卡**：搭建好自己的 Unity `Terrain` 后，务必打开 `Tools > HydroCraft Water > Seabed Heightmap Baker` 点击 `Fit Active Terrain` → `Bake Seabed Heightmap` 烘焙一次，以同时开启 **GPU 浅水减浪/岸线泡沫** 与 **Burst SIMD 极速批量采样**。
* **流场推荐方式**：日常制作河道、海峡急流、港口回流与海湾漩涡时，直接放置多个 `WaterFlowZone` 即可（最多同时叠加 16 个，零贴图内存、零烘焙）。
* **内置自动化自检**：任何版本升级或移植到新项目后，可运行 `Tools > HydroCraft Water > Advanced > Run Self-Diagnostics`，自动验证 4 个 Shader 编译、Gerstner 8 级浪逆映射精度、网格拓扑、运行时过渡、JSON 往返、海底高度图、双模式 HullMask、URP 17 水下管线及 Burst 1024 点采样性能。
