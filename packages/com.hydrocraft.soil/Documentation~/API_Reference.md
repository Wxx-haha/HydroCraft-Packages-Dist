# HydroCraft Deformable Soil 完整 API 参考手册（22 个公开类型）

命名空间：`HydroCraft.Soil`（核心包 `com.hydrocraft.soil` 及 4 个可选桥接包 `soil.landcraft` / `soil.machinery` / `soil.water` / `soil.puddles`）。

---

## 一、🟢 L1 核心地面组件与配置资产

### 1. `MeshSoilSurface`（`DeformableSoilSurface` · `com.hydrocraft.soil`）
分块可形变网格地面（`OverlapPriority = 10`，重叠时自动优先于原生 `TerrainSoilSurface`）。

**关键公开字段与方法**：
- `Vector2 size = (24, 36)`、`int resolutionX / resolutionZ`、`int chunkCells = 32`
- `float hillAmplitude = 1.2f`、`int landscapeSeed = 17`（无源 Terrain 时的示例起伏）
- `TerrainData sourceTerrain`、`bool sampleSourceTerrainByWorldBounds`、`Vector3 sourceTerrainOriginWS`（精确采样超大 Unity Terrain 局部子矩形起伏）
- `float terrainCollarBiasMeters` / `terrainCollarWidthMeters`（与周边 Terrain 搭接裙边防 Z-Fighting）
- `Material groundMaterial`
- `public override void Initialize();` / `public override void Flush(bool force = false);` / `public void RebuildPreview();`
- `public static float LandscapeHeight(float x, float z, float amplitude, int seed);`

---

### 2. `TerrainSoilSurface`（`DeformableSoilSurface` · `com.hydrocraft.soil`）
原生 Unity `Terrain` 土壤包装组件（`OverlapPriority = 0`）。

**关键公开字段与属性**：
| 字段 / 属性 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `allowEarthworksExcavation` | `bool` | `false` | 默认关闭重型挖掘以避免 Unity `SyncHeightmap` 卡顿；大地形请改用 `TerrainExcavationPatch` |
| `wheelPhysicsOnly` | `bool` | `false` | 置 `true` 时零高度图/贴图写入（零卡顿），仅提供车轮松土抓地、滚阻与黏滞阻力 |
| `immediateVisualSync` | `bool` | `true` | 置 `true` 时使用 `SetHeights` + 同帧锁定 `SetAlphamaps` 立即提交车辙、法线与碰撞，消除车轮驶过后延迟刷新；仅超大 `≥ 2049` 地形建议关闭以启用分帧延迟同步 |
| `syncInterval` | `float` | `0.033f` | 高度图车辙刷写间隔（秒，约 30 Hz 实时响应） |
| `colliderSyncInterval` | `float` | `0.15f` | 延迟模式下 `SyncHeightmap` 重建间隔（仅 `immediateVisualSync = false` 时生效） |
| `alphaSyncInterval` | `float` | `0.04f` | 压痕/堆土 Splatmap 涂绘间隔（`immediateVisualSync = true` 时随高度块同帧提交） |
| `rutLayerIndex` / `pileLayerIndex` | `int` | `-1` | 可选压痕/堆土 `TerrainLayer` Splatmap 索引 |
| `SupportsEarthworksExcavation` | `bool` | `allowEarthworksExcavation && !wheelPhysicsOnly` | 向 `EarthworksWorldCoordinator` 声明是否参与重型土方挖掘 |

**关键公开方法**：
- `public TerrainData GetOrCreateWorkingTerrainData();`：获取与 `TerrainExcavationPatch` 共享的无损运行时 `TerrainData` 克隆体。
- `public override void Initialize();` / `public override void Flush(bool force = false);`

---

### 3. `TerrainExcavationPatch`（`MonoBehaviour` · `com.hydrocraft.soil`）
将高精分块 `MeshSoilSurface`（及可选 `SoilLayeredSurface`）无缝嵌合至任意 Unity `Terrain` 的纯 Runtime 组件（支持同地形多工地共存，退出 Play Mode 100% 还原原 `TerrainData` 资产）。

**Inspector 字段与公开 API**：
- `Terrain targetTerrain`：宿主原生 Unity Terrain
- `Vector2 patchSize = (20, 28)`：工地世界尺寸（m）
- `bool punchTerrainHolesOnPlay = true`：Play Mode 自动通过 `SetHoles` 精准挖空重合区域
- 只读属性：`bool HolesPunched`, `RectInt PunchedHoleRect`, `MeshSoilSurface MeshSurface`, `Bounds PatchWorldBounds`, `Bounds HoleWorldBounds`
- 方法：
  - `public bool ApplyConfigurationToMeshSurface();`（同步世界坐标与 Terrain 局部采样范围至 `MeshSoilSurface`）
  - `public bool PunchTerrainHolesNow();` / `public void RestoreTerrainHolesNow();`

---

### 4. `SoilLayeredSurface`（`MonoBehaviour` · `com.hydrocraft.soil`）
挂在 `MeshSoilSurface` 同一物体上启用多地层严格质量守恒土体求解与 GPU 分层着色。
- `public SoilStratigraphyProfile stratigraphy;`
- `public SoilLayeredField Field { get; }` / `public DeformableSoilSurface Surface { get; }` / `public int LastUploadCells { get; }`
- `public void EnsureInitialized();` / `public void Initialize();` / `public void Upload();`

---

### 5. `SoilMaterialProfile`（`ScriptableObject` · `com.hydrocraft.soil`）
创建路径：`Create > HydroCraft Soil > Material Profile`。调用 `SetPreset(SoilKind)` 可初始化雪/沙/泥/草参数。

**高频关键参数**：
- **标识与外观**：`SoilKind kind`, `string displayName`, `Color surfaceColor`, `Color rutColor`, `Color displacedColor`, `float smoothness`
- **Bekker 承压与压实**：`cohesionModulus`, `frictionModulus`（承载模量，重型履带建议 `900+`）, `sinkageExponent`, `softLayerDepth`, `deformationSpeed`, `displacedFraction`, `compactionHardening`, `looseGrip`, `compactedGrip`, `rollingResistance`, `viscousDrag`
- **滑移剪切刨土**：`slipExcavationPerMeter`, `maxSlipDigSpeed`, `slipSpeedThreshold`, `surfaceShearResistance`（草皮抗剪阈值）, `shearMobilizationDistance`, `slipDisplacedFraction`, `rearDisplacementFraction`, `rearThrowDistance`, `maxPileHeight`
- **土方力学（Earthworks 共用）**：`densityKgM3`, `looseDensityRatio`, `cohesionKpa`, `angleOfRepose`, `shearStrengthKpa`, `excavationHardness`（三维硬度倍率）, `penetrationResistanceKpa`, `initialWetness`

---

### 6. `SoilStratigraphyProfile`（`ScriptableObject` · `com.hydrocraft.soil`）& `SoilStratum`
创建路径：`Create > HydroCraft Soil > Stratigraphy`。
- `SoilStratum[] layers`：自上而下排列的地层数组（每层含 `name`, `sourceId`, `material`, `thickness`, `thicknessGradient`）。
- `SoilMaterialProfile bedrock`：底部不可穿透基岩材质。
- `int additionalDepositLayers`, `float maximumPileRise`, `int seed`。

---

### 7. 跨包可选桥接组件（闭源 Dist 中分属 4 个独立桥接包）

| 组件 | 闭源 Dist 桥接包 | 挂载位置与核心公开 API |
| :--- | :--- | :--- |
| **`SoilVehicleSurface`** | `com.hydrocraft.soil.landcraft` | 挂在 `MeshSoilSurface` / `TerrainSoilSurface` 同物体。实现 `IVehicleDeformableSurface`（`ResolveWheelContact`, `ApplyWheelLoad`）；自适应钢履带接地长度；可选 `overrideEffectType` / `effectType`。 |
| **`SoilEarthworksBridge`** | `com.hydrocraft.soil.machinery` | 挂在场景空物体（实现 `ISoilInteractionBackend`）。轻量单层挖填旧桥接；如使用完整土方系统请改用 `MachineryEarthworksBridge`。 |
| **`SoilWaterDepthBridge`** | `com.hydrocraft.soil.water` | 挂在 `WaterBody` 上并指定 `soilSurface`（实现 `IWaterDepthProvider`）。提供 `SampleSeabed` 与 `SyncVisualSeabed(bool force = false)` 实时同步变形河床至水体。 |
| **`SoilWaterWetness`** | `com.hydrocraft.soil.water` | 挂在土壤表面上（实现 `ISoilWetnessProvider`）。字段 `float saturationDepth = 0.15f`，方法 `SampleWetness(Vector3 point)`。 |
| **`SoilWheelWaterInteraction`** | `com.hydrocraft.soil.puddles` | 挂在车辆根节点（实现 `IVehicleSubsystem`）。绑定 `ParticleSystem spray/foam`、`MeshRenderer[] splashSheets`、`Color splashColor`；只读遥测 `WetWheels`, `PeakDepth`, `ActiveSplashSheets`, `EmittedParticles`。 |
| **`SoilDemoController`** | `com.hydrocraft.soil.landcraft` | 演示场景多车与自动行驶/原地刨土/过水坑控制器（`SetAutomaticDrive`, `SetWheelspinTest`, `StartPuddleCrossing`, `StopPuddleCrossing`, `ResetShowcase`）。 |

---

## 二、🔵 L2 基类、接口、结构体与枚举

### `DeformableSoilSurface`（`abstract MonoBehaviour`）
全部土壤表面的统一查询入口：
```csharp
public SoilMaterialProfile materialProfile;
public SoilHeightfield Grid { get; }
public virtual bool SupportsEarthworksExcavation { get; }
public virtual int OverlapPriority { get; }

public Vector2 LocalXZ(Vector3 world);
public SoilMaterialProfile MaterialAt(Vector3 world);
public bool TrySample(Vector3 world, out SoilSample sample);
public bool TrySampleGeometry(Vector3 world, out SoilSample sample);
public void ResetDeformation();

// 全局静态空间查找（重叠区域自动按 OverlapPriority 优先返回高精 MeshSoilSurface）
public static bool FindAt(Vector3 point, out DeformableSoilSurface surface, out SoilSample sample);
public static bool FindSurfaceAt(Vector3 point, out DeformableSoilSurface surface);
public static bool FindSurfaceAt(Vector3 point, out DeformableSoilSurface surface, bool requireEarthworksExcavation);
```

- **`ISoilWetnessProvider`**：`float SampleWetness(Vector3 point);`
- **`SoilSample`**（`struct`）：`Vector3 point, normal; float rutDepth, compaction, wetness, disturbance;`
- **`SoilMaterialParcel`**（`struct`）：`SoilMaterialProfile material; int sourceLayer; double massKg; float LooseVolumeM3 { get; }`
- **`SoilKind`**（`enum`）：`Snow`, `Sand`, `Mud`, `Grass`, `Custom`

---

## 三、⚪ L3 底层高度场、多层场与辅助类

| 类型 | 职责与核心公开入口 |
| :--- | :--- |
| `SoilHeightfield` | CPU 规则高度场内核（`Width`, `Height`, `Size`, `Heights`, `InitialHeights`, `Compaction`, `Disturbance`, `RemovedVolumeM3`, `DepositedVolumeM3`, `DirtyRegion`, `RegionChanged`, `ApplyWheel`, `Excavate`, `ExcavateSegment`, `Deposit`, `DepositWindrow`, `RipSegment`, `Reset`） |
| `SoilLayeredField` | 多地层质量守恒堆栈柱内核（`InitialMassKg`, `CurrentMassKg`, `ExtractedMassKg`, `DepositedMassKg`, `SampleColumnMechanics`, `Excavate`, `Deposit`, `DepositWindrow`, `AdvanceWindrow`, `SupportBlade`, `SupportBucket`, `RipSegment`, `Relax`, `ApplyWheel`, `AuditColumns`, `Reset`） |
| `SoilPuddleBasin` | 编辑器水洼凹地造型与演示路线保存组件（`center`, `radii`, `localWaterLevel`, `EvaluateHeight`, `CenterWorld`） |
| `SoilEditorHooks` | Runtime 与 Editor 零条件编译解耦钩子（`IsAssetInDatabase`, `SetDirty`） |

---

## 四、Editor 菜单清单（10 项）

| 菜单路径 | 功能 |
| :--- | :--- |
| `Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain` | 在选中的 Unity Terrain 上创建并配置无缝 `TerrainExcavationPatch` |
| `Tools > HydroCraft Soil > Create Snow Sand Mud Showcase` | 创建 8 场地雪/沙/泥/草综合演示场景 |
| `Tools > HydroCraft Soil > Save Showcase With Baked Visuals` | 烘焙并保存当前演示场地的视觉网格资产 |
| `Tools > HydroCraft Soil > Prepare Saved Puddle Crossings` | 烘焙水洼凹地与水底资产并保护原 Terrain 高度 |
| `Tools > HydroCraft Soil > Upgrade Puddle Performance and Splash` | 为既有演示场景升级水膜弹道水花与性能优化 |
| `Tools > HydroCraft Soil > Upgrade Showcase - Grass and Wheelspin` | 为既有演示场景升级草地场地与原地刨土 |
| `Tools > HydroCraft Soil > Apply Demo Driving Presets` | 应用演示驾驶参数预设 |
| `Tools > HydroCraft Soil > Run Core Diagnostics` | 运行土壤核心单元测试 |
| `Tools > HydroCraft Soil > Run Integration Diagnostics` | 运行 21 项土壤全量集成诊断（含 `TerrainExcavationPatch`） |
| `Tools > HydroCraft Soil > Run Puddle Diagnostics` | 运行 23 项涉水坑与水花全链路诊断 |
