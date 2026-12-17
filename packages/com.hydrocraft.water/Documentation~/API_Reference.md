# HydroCraft Water 完整 API 参考手册（58 个公开类型）

命名空间：`HydroCraft.Water`（核心包 `com.hydrocraft.water`）。

---

## 一、🟢 L1 核心水域组件与资产

### 1. `WaterBody`（`MonoBehaviour, IWaterSurface`）
场景水体核心宿主组件，管理海域形态（无限海洋 Clipmap / 矩形湖泊 / 自定义网格）、波浪模型、地形/烘焙海底深度、流场区、光学能见度、平面反射、SDF 交互系统及非破坏式海况切换。

**关键事件**：
- `public event Action<WaterBody> OnConfigurationApplied;`
- `public event Action<WaterBody, WaterDomainMode> OnDomainSwitched;`
- `public event Action<WaterBody> OnTransitionCompleted;`
- `public event Action<WaterBody, float> OnWaterLevelChanged;`

**关键属性与运行时控制 API**：
```csharp
public IWaterDepthProvider ExternalDepthProvider { get; set; } // 如 SoilWaterDepthBridge 注入实时变形水底
public WaterRuntimeState RuntimeState { get; }
public WaterProfile ActiveProfile { get; }
public WaterRuntimeModifiers RuntimeModifiers { get; set; }
public Transform FollowTarget { get; set; }
public Terrain LinkedTerrain { get; set; }
public SeabedHeightmapAsset SeabedHeightmap { get; set; }
public WaterPlanarReflection PlanarReflection { get; }
public WaterInteractionSystem InteractionSystem { get; }
public IWaveModel ActiveWaveModel { get; }
public bool IsBurstBatchActive { get; }
public bool IsTransitioning { get; }
public float TransitionProgress { get; }
public int Priority { get; set; }
public float BaseWaterLevel { get; }
public float FluidDensity { get; }
public float EffectiveWaterVisibilityMeters { get; }
public WaterRenderQualityTier RenderQualityTier { get; }
public float RainIntensity { get; }

// 非破坏式运行态切换与热更新（绝不污染磁盘 WaterProfile 资产）
public void ApplyProfile(WaterProfile newProfile);
public void TransitionTo(WaterProfile targetProfile, float duration, AnimationCurve curve = null);
public void TransitionToState(WaterRuntimeState targetState, float duration, AnimationCurve curve = null);
public void SwitchDomain(WaterDomainMode mode, Vector2? boundedSize = null, Vector2Int? boundedResolution = null);
public void SetSeaState(float beaufortScale);
public void ClearSeaStateOverride();
public void SetWindDirection(float directionDegrees);
public void ClearWindDirectionOverride();
public void SetAdditiveCurrent(Vector3 velocity);
public void SetWaveAmplitudeMultiplier(float multiplier);
public void SetWaterVisibility(float visibilityMeters, bool enableOverride = true);
public void SetWaterColors(Color shallow, Color deep, Color subsurface, bool enableOverride = true);
public void SetSceneDepthSource(WaterDepthSourceMode mode, Terrain terrain = null, SeabedHeightmapAsset bakedAsset = null);
public void SetSceneFlowMap(Texture2D flowMap, Rect worldBounds, float strengthSpeed = 4f, bool enable = true);
public void SetPlanarReflectionEnabled(bool enabled);
public void SetRenderQualityTier(WaterRenderQualityTier tier);
public void SetRainIntensity(float intensity01);
public void SetWaterLevel(float targetWaterLevelY, float transitionDuration = 0f);
public string ExportStateToJson(bool prettyPrint = true);
public void ImportStateFromJson(string json);

// IWaterSurface 采样接口
public bool ContainsXZ(Vector3 worldPos);
public WaterSample SampleWater(Vector3 worldPos);
public WaterPointSample3D SamplePoint3D(Vector3 worldPos);
public void SampleWaterBatch(NativeArray<Vector3> worldPositions, NativeArray<WaterSample> results);
public void SamplePoint3DBatch(NativeArray<Vector3> worldPositions, NativeArray<WaterPointSample3D> results);
```

---

### 2. `WaterSystemManager`（`MonoBehaviour` 单例）
全局水域、流场区与降雨区注册调度中心（支持按 `Priority` 多水域重叠路由）。
- `public static WaterSystemManager Instance { get; }` / `public static WaterSystemManager GetOrCreate();`
- 事件：`OnSurfaceRegistered`、`OnSurfaceUnregistered`
- 属性：`Clock`, `Surfaces`, `FlowZones`, `PackedFlowZones`, `RainZones`, `PackedRainZones`, `TimeScale`, `PauseSimulation`, `AnimateInEditMode`
- 常用查询：
  ```csharp
  public IWaterSurface FindSurfaceAt(Vector3 worldPos);
  public bool TrySampleWater(Vector3 worldPos, out WaterSample sample);
  public bool TrySamplePoint3D(Vector3 worldPos, out WaterPointSample3D sample);
  public void SampleWaterBatch(NativeArray<Vector3> worldPositions, NativeArray<WaterSample> results);
  public void SamplePoint3DBatch(NativeArray<Vector3> worldPositions, NativeArray<WaterPointSample3D> results);
  ```

---

### 3. `WaterProfile`（`ScriptableObject`）
完整海域预设资产，内含 `physics`（`WaterPhysicsConfig`）、`waves`（`WaterWaveConfig`）、`current`（`WaterCurrentConfig`）、`domain`（`WaterDomainConfig`）、`visual`（`WaterVisualConfig`）与事件 `OnProfileChanged`。
提供 7 个运行时工厂预设：`CreateRuntimePresetOcean()`, `CreateRuntimePresetCalmLake()`, `CreateRuntimePresetCoastalReef()`, `CreateRuntimePresetRapidRiver()`, `CreateRuntimePresetTurbidHarbor()`, `CreateRuntimePresetStormySea()`, `CreateRuntimePresetTestBasin()`。

---

### 4. 场景交互、流场、降雨、船舱挖空与水下渲染组件
- **`WaterFlowZone`**：场景实时流场区（最多 32 个叠加），支持 `ZoneType` = `Vortex`（涡流）/ `DirectionalCurrent`（定向洋流）/ `RadialSourceSink`（涌泉排水）/ `PathRibbon`（曲线河道，`SetPathWaypointsLocal/World`）；关键属性 `Radius`, `ChannelSize`, `FlowSpeed`, `InwardSuction`, `VortexCoreRadius`, `FalloffPower`, `PathWidth`。
- **`WaterRainZone`**：局部降雨水面涟漪区（最多 8 个），支持 `Shape` = `Circle` / `OrientedBox`、`Radius`, `BoxSize`, `EdgeFeather`, `Intensity`。
- **`WaterInteractionSystem`**：挂于 `WaterBody` 同物体，512×512 2D SDF 交互波纹与尾迹模拟；提供静态全局发射口 `EmitWorldSplash(...)`, `EmitWorldStamp(...)`, `EmitWorldShapeStamp(...)` 与实例 `EnqueueStamp`/`EnqueueShapeStamp`/`ClearSimulation`/`ApplyRealisticDefaults`。
- **`WaterInteractor`**：挂于任意与水面交互的物体，自动拟合碰撞体形状（`AutoFromCollider`, `Circle`, `OrientedBox`, `TaperedHull`），支持 `EmitSplash(float, float)`。
- **`WaterHullMask`**：挂于船体内部挖空子网格，`CutoutMode` 支持 `DepthOvertopping`（常规干舱 + 风暴巨浪自动逐像素越浪）与 `StrictStencilCutout`（潜艇严格封闭挖空），属性 `MaskActive`, `StencilReferenceBit`。
- **`SeabedHeightmapAsset`**（`ScriptableObject`）：烘焙海底高度图资产（`TrySample`, `ContainsXZ`, `GetOrCreateHeightTexture`, `SetData`）。
- **`WaterUnderwaterRendererFeature`**（URP 17 `ScriptableRendererFeature`）：挂载在 URP Renderer 上实现 RenderGraph 水下能见度随深度衰减、焦散、分屏水线与斯涅尔窗。
- **`WaterPlanarReflection`**：实时镜面平面反射相机（枚举 `ResolutionScale`：`Quarter`, `Half`, `Full`）。
- **`WaterBuoyancyProbe`**：轻量浮标/浮箱测试浮体（枚举 `ProbeMode`：`KinematicSurfaceLock`, `PhysicsBuoyancy`；方法 `ConfigurePhysicsMode`）。
- **`WaterRuntimeControlHUD`**：零依赖运行态海况调试控制台。

---

## 二、🔵 L2 扩展接口、数据结构体、配置类与枚举

- **4 大解耦接口**：
  - `IWaterSurface`（`Priority`, `BaseWaterLevel`, `FluidDensity`, `ContainsXZ`, `SampleWater`, `SamplePoint3D`, `SampleWaterBatch`, `SamplePoint3DBatch`）
  - `IWaterDepthProvider`（`DepthSample SampleSeabed(float worldX, float worldZ, float baseWaterLevel)`）
  - `IWaterFlowProvider`（`Configure`, `SampleFlowVelocity`）
  - `IWaveModel`（`ActiveWaveCount`, `PackedWaveA`, `PackedWaveB`, `Configure`, `EvaluateSurface`, `EvaluateOrbitalVelocity3D`）
- **核心采样结构体**：
  - `WaterSample`（`surfaceHeight`, `surfaceNormal`, `flowVelocity`, `seabedHeight`, `seabedNormal`, `waterDepth`, `foamFactor`, `steepness`, `fluidDensity`, `isInsideWaterBody`）
  - `WaterPointSample3D`（`surface`, `submersionDepth`, `isSubmerged`, `fluidVelocity3D`, `hydrostaticPressure`, `underKeelClearance`, `isGrounded`）
  - `DepthSample`、`WaveEvaluationResult`、`GerstnerWaveLayer`、`WaterRuntimeModifiers`
- **子配置与状态类**：`WaterRuntimeState`、`WaterTransitionController`、`WaterPhysicsConfig`、`WaterWaveConfig`、`WaterCurrentConfig`、`WaterDomainConfig`、`WaterVisualConfig`。
- **全部枚举（11 个）**：`WaterWaveModelType`（`Calm`, `Gerstner`, `SpectralFFT`）、`WaterDomainMode`（`InfiniteClipmap`, `BoundedRect`, `CustomMesh`）、`WaterDepthSourceMode`（`ConstantDepth`, `Terrain`, `BakedHeightmap`, `PhysicsRaycast`）、`WaterFlowMode`（`Uniform`, `FlowMap`）、`WaterRenderQualityTier`（`Ultra`, `High120FPS`, `VRFast`）、`WaterFlowZoneType`（`Vortex`, `DirectionalCurrent`, `RadialSourceSink`, `PathRibbon`）、`WaterRainZoneShape`（`Circle`, `OrientedBox`）、`WaterInteractorShape`、`WaterHullMaskMode`、`ProbeMode`、`ResolutionScale`。

---

## 三、⚪ L3 底层求解器、渲染绑定与辅助类

- 波浪与批采样：`WaterBurstBatchSampler`, `GerstnerWaveModel`, `CalmWaveModel`
- 内置深度提供器：`BakedHeightmapDepthProvider`, `TerrainDepthProvider`, `ConstantDepthProvider`, `PhysicsRaycastDepthProvider`
- 内置流场提供器：`UniformFlowProvider`, `FlowMapFlowProvider`
- 打包与发射：`PackedFlowZone`, `PackedRainZone`, `WaterSurfaceDisturbanceEmitter`
- 渲染与工具：`WaterClock`, `WaterMeshBuilder`, `WaterShaderBinder`, `WaterProceduralTextures`, `WaterEditorHooks`

---

## 四、Editor 菜单速查

- `Tools > HydroCraft Water > Setup Terrain Coastal Demo`（海湾岛屿完整演示）
- `Tools > HydroCraft Water > Seabed Heightmap Baker`（海底高度图一键烘焙器）
- `Tools > HydroCraft Water > Setup Validator`（URP 管线一键诊断修复）
- `Tools > HydroCraft Water > Create Flow Zone (Vortex / Directional Current)`
- `Tools > HydroCraft Water > Advanced > Run Self-Diagnostics`（13 项全量自检）
