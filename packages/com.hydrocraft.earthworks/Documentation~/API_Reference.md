# HydroCraft Earthworks 完整 API 参考手册（25 个公开类型）

命名空间：`HydroCraft.Earthworks`（核心包 `com.hydrocraft.earthworks`）与 `HydroCraft.Earthworks.Machinery`（桥接包 `com.hydrocraft.earthworks.machinery`）。

---

## 一、🟢 L1 日常高频组件与配置资产

### 1. `EarthworksWorldCoordinator`（`MonoBehaviour` · `HydroCraft.Earthworks`）
场景单实例土方总协调器，负责自动发现可挖掘 `DeformableSoilSurface`、维护工具与地面碰撞过滤、调度 `EarthworksPourStreamSystem` 以及执行全场质量守恒审计。

**Inspector 序列化字段**：
| 字段 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `config` | `EarthworksConfig` | `null`（自动生成默认） | 全局土方参数、粒子开关与覆写材质资产 |
| `autoDiscoverSurfaces` | `bool` | `true` | 启动时自动扫描并注册所有 `SupportsEarthworksExcavation == true` 的土面 |

**核心公开属性与方法**：
```csharp
public static EarthworksWorldCoordinator Instance { get; }
public static EarthworksWorldCoordinator EnsureInstance();

public EarthworksConfig ActiveConfig { get; }
public EarthworksPourStreamSystem PourSystem { get; }
public EarthworksPourVfxPool VfxPool { get; }
public EarthworksSoilCollisionFilter CollisionFilter { get; }
public IReadOnlyList<EarthworksBucketAgent> Buckets { get; }
public IReadOnlyList<EarthworksBladeAgent> Blades { get; }
public IReadOnlyList<EarthworksRipperAgent> Rippers { get; }
public IReadOnlyList<EarthworksHaulBedAgent> HaulBeds { get; }

public void RefreshSurfaces(); // 动态加载/烘焙新土面后调用
public EarthworksSoilAdapter GetOrCreateAdapter(DeformableSoilSurface surface);
public bool TryFindSoilAt(Vector3 worldPos, out EarthworksSoilAdapter adapter, out SoilColumnMechanicsSample mechanics);
public bool TryFindHaulBedContaining(Vector3 worldPos, out EarthworksHaulBedAgent bed);
public void RegisterBucket(EarthworksBucketAgent agent);   // UnregisterBucket 同理
public void RegisterBlade(EarthworksBladeAgent agent);     // UnregisterBlade 同理
public void RegisterRipper(EarthworksRipperAgent agent);   // UnregisterRipper 同理
public void RegisterHaulBed(EarthworksHaulBedAgent agent); // UnregisterHaulBed 同理
public void RegisterExtraToolBody(Rigidbody rb);           // 额外忽略特定连杆刚体与土面碰撞
public void UnregisterExtraToolBody(Rigidbody rb);
public void ResetAllEarthworks();                          // 一键还原所有土面、清空斗/铲/货箱与空中土包
public EarthworksWorldMassAudit AuditWorldMass();          // 严格全场质量守恒核算
```

---

### 2. `EarthworksConfig`（`ScriptableObject` · `HydroCraft.Earthworks`）
创建路径：右键 `Create > HydroCraft Earthworks > Config`（或代码调用 `EarthworksConfig.CreateRuntimeDefault()`）。

**关键公开字段**：
- `Material looseSoilMaterialOverride`：全局覆写斗内土堆、推土波浪、自卸堆土的松土材质（默认使用内置 `HydroCraft/Earthworks/LooseSoil` 着色器）。
- `bool enablePourParticles = true` / `enableBladeSpillParticles = true` / `enableRipperParticles = true`：三类粒子开关。
- 物理与阻尼标定参数（含推土滚堆容量上限 `bladeActivePocketM3`、支起倾角与阻尼参数、松土与原状土切削缩放）。

---

### 3. `EarthworksBucketAgent`（`EarthworksToolAgentBase` · `HydroCraft.Earthworks`）
挂载位置：挖斗刚体所在 GameObject（使用 `MachineryEarthworksBridge` 时会自动创建并由 `ExcavatorBucketTool` 配置）。

**Inspector 序列化字段**：
| 字段 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `localCuttingEdgeStart` / `End` | `Vector3` | `(-0.65,-0.72,-0.62)` ~ `(0.65,-0.72,-0.62)` | 斗齿切削刃两端局部坐标（决定宽度轴 `axisWidth`） |
| `localAttackAxis` | `Vector3` | `Vector3.back` | 切土/斗口朝向（支持任意正交轴） |
| `localOpeningAxis` | `Vector3` | `Vector3.up` | 挖斗开口朝向（决定倾倒角度与自然土堆法线） |
| `localDumpLip` | `Vector3` | `(0,-0.66,-0.60)` | 倾倒出料唇口局部坐标 |
| `localInterior` | `Bounds` | center`(0,-0.38,-0.18)` size`(1.12,0.62,0.78)` | 斗膛局部包围盒（驱动土堆尺寸与自动 9 点钢背探针） |
| `maxCapacityM3` | `float` | `1.45` | 额定松方斗容（m³） |
| `customHullProbes` | `Transform[]` | 空（自动推导 9 点） | 可选自定义钢背/斗底承压探针节点 |
| `hullSkinThicknessOverrideM` | `float` | `-1`（自动按尺寸缩放） | 自动钢背探针外壳偏置厚度（m） |
| `pourRateMultiplier` | `float` | `1.0` | 倾倒孔口流速倍率（`0.2–3.0`） |
| `createFillMeshVisual` | `bool` | `true` | 是否自动创建 15×15 动态有机土堆网格 |
| `looseSoilMaterialOverride` | `Material` | `null` | 单斗覆写松土材质 |

**公开属性与方法**：
```csharp
public float MaxCapacityM3 { get; set; }
public float PourRateMultiplier { get; set; }
public Material LooseSoilMaterialOverride { get; set; }
public EarthworksBucketFillVisual FillVisual { get; }
public float FillFraction { get; }                // 0..1 满斗率
public Vector3 CuttingEdgeStartWS { get; }
public Vector3 CuttingEdgeEndWS { get; }
public Vector3 AttackDirectionWS { get; }
public Vector3 OpeningDirectionWS { get; }
public Vector3 DumpLipCenterWS { get; }
public float OpeningTiltFromUpDeg { get; }
public bool IsDumpingPose { get; }
public override Vector3 ForceFeedbackReferencePointWS { get; }

public void ConfigureGeometry(Rigidbody rb, Transform frame,
    Vector3 edgeStartLocal, Vector3 edgeEndLocal, Vector3 attackAxisLocal,
    Vector3 openingAxisLocal, Bounds interiorLocal, Vector3 dumpLipLocal, float capacityM3);
public override EarthworksToolStepResult StepTool(float dt);
public override void ResetTool();
```

---

### 4. `EarthworksBladeAgent`（`EarthworksToolAgentBase` · `HydroCraft.Earthworks`）
推土机铲刀求解器：实现挡土防倒灌、正前方滚动土堆携带、侧倾定向侧排与抬铲自然脱土。

**Inspector 序列化字段**：
| 字段 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `localCuttingEdgeStart` / `End` | `Vector3` | `(-1.90,-0.52,0.24)` ~ `(1.90,-0.52,0.24)` | 铲刀底刃两端局部坐标 |
| `localAttackAxis` | `Vector3` | `Vector3.forward` | 铲刀推土正前方局部轴（支持任意正交轴） |
| `bladeHeightMeters` | `float` | `1.15` | 铲板有效高度（m） |
| `maxWedgeCapacityM3` | `float` | `0.85`（上限 `18.0`） | 最大滚动土棱携带容积（m³） |
| `windrowReachMeters` | `float` | `1.75` | 铲前土堆波及前伸距离（m） |
| `sideCastSensitivity` | `float` | `1.0` | 铲刀侧倾/斜角分土灵敏度 |
| `maxTrackJackUpTiltDeg` | `float` | `13.5` | 铲刀强压地面时允许支起底盘的安全最大倾角（°） |
| `createWaveVisual` | `bool` | `true` | 是否自动创建铲前动态滚动土浪网格 |
| `looseSoilMaterialOverride` | `Material` | `null` | 单铲覆写松土材质 |

**公开属性与方法**：
```csharp
public float MaxWedgeCapacityM3 { get; set; }
public float SideCastSensitivity { get; set; }
public float MaxTrackJackUpTiltDeg { get; set; }
public Material LooseSoilMaterialOverride { get; set; }
public EarthworksBladeWaveVisual WaveVisual { get; }
public float ActivePocketCapacityM3 { get; }
public float WedgeFillFraction { get; }
public float CurrentLateralBias { get; }          // <0 左排, >0 右排
public Vector3 CuttingEdgeStartWS { get; }
public Vector3 CuttingEdgeEndWS { get; }
public Vector3 AttackDirectionWS { get; }
public override Vector3 ForceFeedbackReferencePointWS { get; }
public override float MaxJackUpTiltDegOverride { get; }

public void ConfigureGeometry(Rigidbody rb, Transform frame,
    Vector3 edgeStartLocal, Vector3 edgeEndLocal, Vector3 attackAxisLocal,
    float heightM, float maxCarryM3);
public override EarthworksToolStepResult StepTool(float dt);
public override void ResetTool();
```

---

### 5. `EarthworksRipperAgent`（`EarthworksToolAgentBase` · `HydroCraft.Earthworks`）
后置多齿松土器求解器：破松高硬度原状土并产生严格质量守恒的膨松隆起。

**关键序列化字段与成员**：
- `Transform[] shankTips`：松土齿尖 Transform 数组（空时使用 `fallbackLocalTipOffset`）。
- `Vector3 localAttackAxis = Vector3.forward`、`float shankWidthMeters = 0.18f`、`float maxRipDepthMeters = 0.55f`。
- `public double LastStepMassLoosenedKg { get; }`：上一步破松质量（kg）。
- `public void ConfigureRipper(Rigidbody rb, Transform frame, Transform[] tips, float shankWidthM, Vector3 fallbackTipLocal, Vector3 attackAxisLocal)`。

---

### 6. `EarthworksHaulBedAgent`（`MonoBehaviour` · `HydroCraft.Earthworks`）
自卸车货箱 / 料斗 2D 堆叠与任意方向倾翻卸土求解器。

**Inspector 序列化字段**：
| 字段 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `bedRigidbody` / `bedFrame` | `Rigidbody` / `Transform` | 自动解析父级/自身 | 货箱刚体与局部参考帧 |
| `localInterior` | `Bounds` | center`(0,0.62,2.25)` size`(2.22,1.02,4.22)` | 货箱内部有效容腔包围盒 |
| `localUpAxis` | `Vector3` | `Vector3.up` | 货箱开口朝上方向 |
| `localDischargeAxis` | `Vector3` | `Vector3.back` | 卸料口方向（后翻 `-Z`、前翻 `+Z`、右侧翻 `+X`、左侧翻 `-X`） |
| `localTailgateLip` | `Vector3` | `(0,0.22,0.08)` | 尾门/侧门出料唇口局部坐标 |
| `tailgateWidthMeters` | `float` | `2.20` | 出料口有效宽度（m） |
| `maxVolumeM3` | `float` | `14.0` | 最大松方装载容积（m³） |
| `slidingFrictionAngleDeg` | `float` | `20`（`12–40`） | 开始向卸料口滑落的临界倾角（°） |
| `dischargeSpeedScale` | `float` | `1.0` | 滑落出料速率倍率 |
| `createHeapVisual` | `bool` | `true` | 是否自动创建车厢内 2D 可形变堆土网格 |

**公开事件、属性与方法**：
```csharp
public event Action<EarthworksHaulBedAgent> PayloadChanged;

public Rigidbody BedRigidbody { get; }
public Transform BedFrame { get; }
public EarthworksParcelInventory Inventory { get; }
public double TotalMassKg { get; }
public float TotalMassKgF { get; }
public float TotalLooseVolumeM3F { get; }
public float MaxVolumeM3 { get; set; }
public float SlidingFrictionAngleDeg { get; set; }
public Material LooseSoilMaterialOverride { get; set; }
public EarthworksHaulBedVisual HeapVisual { get; }
public float FillFraction { get; }
public Vector3 CargoComLocal { get; }
public Bounds LocalInterior { get; }
public float TipAngleDeg { get; }            // 沿 localDischargeAxis 的实时倾角
public bool IsTippingDumpActive { get; }

public void ConfigureBed(Rigidbody rb, Transform frame, Bounds interiorLocal,
    Vector3 tailgateLipLocal, float tailgateWidthM, float capacityM3,
    Vector3? upAxis = null, Vector3? dischargeAxis = null);
public bool ContainsWorldDropPoint(Vector3 worldPos);
public double TryReceiveParcelAt(Vector3 worldDropPos, in SoilMaterialParcel parcel);
public void StepBed(float dt);
public void ClearCargo();
```

---

### 7. `EarthworksTelemetryHUD`（`MonoBehaviour` · `HydroCraft.Earthworks`）
零依赖运行时土方遥测面板（`visibleOnStart = true`, `dockBottomRight = true`），显示所有激活工具载重、土壤硬度、承载反力、按车重比判定的 `[支撑抬升]` 标志及质量守恒误差。

---

### 8. `MachineryEarthworksBridge`（`MonoBehaviour` · `HydroCraft.Earthworks.Machinery`）
> 闭源 Dist 模式位于独立桥接包 **`com.hydrocraft.earthworks.machinery`**。

零耦合连接 `com.hydrocraft.machinery` 与 `com.hydrocraft.earthworks`：自动绑定场景中全部 `IMachineryEarthworksPort`（挖斗/铲刀/松土器）与 `BulkMaterialReceiver`（自卸货箱），通过雅可比转置向液压缸回灌土壤硬度反力并施加过阻尼支起履带反力。

**Inspector 字段与公开 API**：
- `bool bindEntireScene = true`：是否扫描整个场景（设为 `false` 时仅绑定子物体）。
- `bool hideLegacyStaticFillMeshes = true`：绑定时是否自动隐藏旧版静态占位土块网格（优先隐藏显式 `FillVisualTransform`）。
```csharp
public int BoundToolCount { get; }
public int BoundReceiverCount { get; }
public void RebindAll();
public void UnbindAll();
public bool TryBindPort(IMachineryEarthworksPort port);
public bool TryBindReceiver(BulkMaterialReceiver receiver);
public bool TryGetToolAgent(IEarthworksTool tool, out EarthworksToolAgentBase agent);
public bool TryGetHaulBedAgent(BulkMaterialReceiver receiver, out EarthworksHaulBedAgent agent);
public void EvaluateToolInteraction(IEarthworksTool tool, Rigidbody toolRigidbody, float dt, out EarthworksInteractionResult result);
public void ResetTool(IEarthworksTool tool);
```

---

### 9. `MachineryEarthworksRigBinder`（`MonoBehaviour` · `HydroCraft.Earthworks.Machinery`）
挂载在任意 `MachineryRig` 根节点上的**单机级土方参数覆写器**，`MachineryEarthworksBridge` 绑定时自动发现并透传全部字段：

| 字段 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `overrideBladeWedgeCapacityM3` | `float` | `-1`（沿用默认） | 覆写推土铲滚堆容积上限（m³） |
| `bladeSideCastSensitivity` | `float` | `1.0`（`0.2–2.5`） | 推土铲侧倾分土灵敏度 |
| `bucketPourRateMultiplier` | `float` | `1.0`（`0.2–2.5`） | 挖斗倾倒流速倍率 |
| `dumpBedSlidingAngleDeg` | `float` | `20`（`12–40`） | 自卸货箱开始滑落卸土倾角（°） |
| `overrideMaxTrackJackUpTiltDeg` | `float` | `-1`（沿用工具默认） | 单机允许支起履带的最大安全车身倾角（°） |
| `hideLegacyStaticFillVisuals` | `bool` | `true` | 是否自动隐藏该机械静态占位土块 |
| `legacyFillVisualNames` | `string[]` | `{"SoilFillVisual",...}` | 未设置 `FillVisualTransform` 时的兜底占位子物体名称列表 |
| `looseSoilMaterialOverride` | `Material` | `null` | 单机覆写松土渲染材质 |

---

## 二、🔵 L2 扩展基类、力学求解器与数据结构

### 1. `EarthworksToolAgentBase`（`abstract MonoBehaviour`）
全部土方工具代理的统一基类：
- `public bool ExternallyStepped { get; set; }`：桥接接管时置 `true`，禁用自身 `FixedUpdate` 重复步进。
- `public bool IsPressingDownCommanded { get; set; }`：指示上游液压链是否正主动向下加压。
- `public Rigidbody ToolRigidbody { get; }` / `public Transform ToolFrame { get; }`
- `public virtual Vector3 ForceFeedbackReferencePointWS { get; }`：供桥接层计算液压雅可比力臂的多态受力锚点。
- `public virtual float MaxJackUpTiltDegOverride { get; }`：单工具支起倾角上限覆写（`<= 0` 用全局默认）。
- `public EarthworksParcelInventory Inventory { get; }` / `public EarthworksToolStepResult LastStepResult { get; }`
- `public abstract EarthworksToolStepResult StepTool(float dt);` / `public abstract void ResetTool();`

### 2. `EarthworksToolStepResult`（`struct`）
单步作业交互返回结构：
- `bool inContactWithSoil`、`SoilMaterialProfile dominantMaterial`、`float cuttingDepthMeters`
- `Vector3 resistanceForceWS` / `resistancePointWS` / `resistanceTorqueWS`
- `Vector3 hydraulicReactionForceWS`（回灌给液压缸链的 3D 反力）
- `Vector3 carrierDragForceWS`（施加给车体底盘的推土水平拖拽阻力）
- `float carrierSupportForceY`（垂向支起履带反力，N）
- `float carrierSupportWeightRatio`（归一化车重比：`carrierSupportForceY / (rigMassKg * 9.81)`，用于跨吨位支起判定）
- `float bearingResistanceN`、`float effectiveHardness`、`float scoopedVolumeM3`、`float dumpedVolumeM3`
- `bool hitBedrock`、`bool hardStopDownward`

### 3. `EarthworksWorldMassAudit`（`struct`）
`EarthworksWorldCoordinator.AuditWorldMass()` 返回的全场质量守恒审计报告：
- `double initialGroundMassKg`, `currentGroundMassKg`, `inBucketsMassKg`, `inBladesMassKg`, `inPourStreamsMassKg`, `inHaulBedsMassKg`, `totalCurrentMassKg`, `conservationErrorKg`
- `int layeredSurfaceCount`, `activePourPacketCount`

### 4. `EarthworksParcelInventory`（`class`）
多地层质量包账本容器：
- 属性：`Parcels`, `ParcelCount`, `TotalMassKg`, `TotalLooseVolumeM3`, `TotalMassKgF`, `TotalLooseVolumeM3F`, `IsEmpty`, `EffectiveLooseDensity`, `DominantMaterial`, `DominantAngleOfReposeDeg`, `WeightedDisplacedColor`。
- 方法：`Add(in SoilMaterialParcel)`, `AddRange(...)`, `ExtractMass(double, List<SoilMaterialParcel>)`, `ExtractLooseVolume(double, List<SoilMaterialParcel>, out double)`, `Clear()`, `RecalculateTotals()`, `FormatCompositionSummary(int maxEntries = 3)`。

### 5. `SoilCuttingMechanics`、`CuttingQuery`、`CuttingForces`、`SoilColumnMechanicsSample`
无状态三维土力学解析求解器：
- `SoilCuttingMechanics.EvaluateCuttingResistance(in CuttingQuery q, Rigidbody body, float dt)` 返回 `CuttingForces`（包含 `forceWS`, `hydraulicReactionForceWS`, `carrierDragForceWS`, `carrierSupportForceY`, `magnitudeN`, `bearingResistanceN`, `tangentialResistanceN`, `effectiveHardness`, `hitBedrock`, `bedrockHardStop`, `cohesionTermN`, `gravitySurchargeTermN`, `dynamicTermN`）。
- `SoilColumnMechanicsSample`：单点土柱采样（`valid`, `surfaceHeightWS`, `floorHeightWS`, `looseThicknessM`, `intactThicknessM`, `compaction`, `wetness`, `material`, `isLayered`）。

---

## 三、⚪ L3 底层适配器、抛土流与程序化视觉（通常无需手动挂载）

| 类型 | 职责与核心公开入口 |
| :--- | :--- |
| `EarthworksSoilAdapter` | 统一桥接多层 `SoilLayeredSurface` 与单层 `DeformableSoilSurface`（`TrySampleMechanics`, `ExcavateSegment`, `DepositPoint`, `DepositWindrow`, `AdvanceWindrow`, `SupportBlade`, `SupportBucket`, `RipSegment`, `RelaxImmediate`） |
| `EarthworksSoilCollisionFilter` | 管理注册土面与工具刚体的 `Physics.IgnoreCollision`（`RegisterSurface`, `RegisterToolBody`, `EnsureSurfacesSynced`, `ClearAll`） |
| `EarthworksPourStreamSystem` | 弹道抛土包物理步进器（`ActivePacketCount`, `TotalAirborneMassKg`, `SettledOffSoilMassKg`, `SpawnPacket`, `SpawnParcelsAlongSegment`, `StepSimulation`, `ClearAllPackets`） |
| `EarthworksPourVfxPool` | 土块与扬尘零 GC 粒子池（`EmitClumps`, `EmitDust`, `ClearAll`） |
| `EarthworksRigidBodyMassController` | 刚体动态载荷质量/偏心质心/惯量控制器（`Attach`, `ApplyPayload`, `RestoreDryProperties`, `Detach`） |
| `EarthworksBladeWaveVisual` | 铲前任意正交轴向滚动土浪网格（`LocalForwardAxis`, `LocalUpAxis`, `LocalRightAxis`, `VisualMesh`, `Initialize`, `UpdateVisual`） |
| `EarthworksBucketFillVisual` | 斗内 15×15 任意朝向有机土堆网格（`LocalUpAxis`, `LocalMouthAxis`, `VisualMesh`, `Initialize`, `UpdateVisual`） |
| `EarthworksHaulBedVisual` | 自卸货箱 2D 任意朝向非均匀堆土网格（`LocalUpAxis`, `LocalDischargeAxis`, `VisualMesh`, `Initialize`, `SyncFromHeightGrid`） |

---

## 四、Editor 菜单项

| 菜单路径 | 功能 |
| :--- | :--- |
| `Tools > HydroCraft Earthworks > Create Joint Earthworks Site Demo Scene` | 一键创建多地层挖掘机 + 自卸车 + 推土机联合演示场景 |
| `Tools > HydroCraft Earthworks > Run Core Self-Test` | 运行 8 项核心土方单元测试（`T01`–`T08`） |
| `Tools > HydroCraft Earthworks > Run Machinery Bridge Integration Test` | 运行 6 项全物理液压机械-土方联调测试（`I01`–`I06`） |
