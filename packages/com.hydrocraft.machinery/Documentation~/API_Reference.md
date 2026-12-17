# HydroCraft Machinery 完整 API 参考手册（75 个公开类型）

命名空间：`HydroCraft.Machinery`（核心包 `com.hydrocraft.machinery` 及可选桥接包 `machinery.landcraft` / `machinery.watercraft`）。

---

## 一、🟢 L1 核心控制器与液压执行链

### 1. `MachineryRig`（`MonoBehaviour`）
工程机械顶层调度中心，每帧执行 `Input → ControlModifiers → HPU → LMI → ValveBank → Actuators → Outriggers → Attachments → Subsystems → Telemetry`。

**静态成员**：
- `public static event Action<MachineryRig> OnActiveRigChanged;`
- `public static IReadOnlyList<MachineryRig> AllRigs { get; }`
- `public static MachineryRig ActiveRig { get; }`
- `public static void SetActiveRig(MachineryRig rig);`

**关键属性与方法**：
- `DisplayName`, `IsActiveOperatorControlled`, `AutoAddKeyboardInput`, `RemoteVisualProxyMode`, `IMachineryInput InputProvider { get; set; }`
- 子组件快捷只读引用：`PowerUnit`, `ValveBank`, `Outriggers`, `WinchHoist`, `SafetyLmi`, `ConcretePump`, `Actuators`, `Attachments`
- 遥测与指令读取：`MachineryControlInput CurrentInput`, `MachineryTelemetry Telemetry`, `float GetChannelCommand(string channelId)`
- 控制注入与生命周期：
  ```csharp
  public void InjectControlInput(in MachineryControlInput input);
  public void ClearInjectedControlInput();
  public void InjectChannelHold(string channelId, float value, float holdSeconds = 0.09f);
  public void SetExternalLmiOverride(bool enabled);
  public void RefreshComponents();
  public void StepMachinery(float dt);
  public void ResetMachinery();
  ```

---

### 2. `HydraulicPowerUnit`（`MonoBehaviour`）
真实物理液压泵站（HPU）：支持独立电机或外部发动机 PTO 驱动，输出流量、系统油压、溢流阀事件与油温。
- 关键序列化字段：`powerSourceMode`（`StandaloneMotor`/`ExternalPto`）、`standaloneMotorRpm = 1800`、`ptoGearRatio = 1.15`、`pumpEnabled = true`、`pumpDisplacementCcPerRev = 110`、`maxReliefPressureBar = 320`、`standbyPressureBar = 24`、`volumetricEfficiency = 0.91`、`mechanicalEfficiency = 0.87`。
- 事件：`public event Action<float> OnReliefValveTriggered;`
- 只读状态：`CurrentPumpRpm`, `AvailableFlowLpm`, `DemandedFlowLpm`, `DeliveredFlowLpm`, `SystemPressureBar`, `PtoLoadTorqueNm`, `HydraulicPowerKw`, `OilTemperatureC`, `ReliefValveActive`。
- 方法：`SetExternalPtoState(float engineRpm, bool isRunning)`, `BeginHydraulicStep`, `FinalizeHydraulicStep`, `ResetHpu()`。

---

### 3. `HydraulicValveBank`（`MonoBehaviour`）
负载敏感多路阀组，按 `IMachineryActuator.PriorityOrder` 优先分配泵流量并输出各通道遥测。
- 只读属性：`Actuators`, `ChannelTelemetries`, `LastAllocationRatio`, `LastTotalDemandLpm`, `LastTotalDeliveredLpm`。
- 方法：`RegisterActuators(IEnumerable<IMachineryActuator>)`, `AddActuator(IMachineryActuator)`, `StepValveBank(...)`。

---

### 4. `HydraulicCylinderActuator`（`MonoBehaviour, IMachineryActuator`）
受力受限液压油缸/铰链关节执行器（支持旋转关节 `RevoluteLocalX/Y/Z` 与伸缩关节 `PrismaticLocalX/Y/Z`）。

**关键 Inspector 字段**：
| 字段 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `channelId` | `"primary_boom"` | 任意字符串通道 ID（可用 `HydraulicChannelIds` 或业务自定义名） |
| `priorityOrder` / `managedByValveBank` | `10` / `true` | 多路阀流量分配优先级 |
| `blockPositiveOnLmiOverload` / `blockNegative...` | `false` | LMI 超载时阻断的危险动作方向 |
| `targetJoint` / `axisMode` | `RevoluteLocalX` | 关联的 `ConfigurableJoint` 及自由度轴向 |
| `minLimit` / `maxLimit` / `initialPosition` | `-10` / `72` / `12` | 旋转角（°）或伸缩位移（m）限位与初始位姿 |
| `boreDiameterMm` / `rodDiameterMm` / `cylinderCount` | `125` / `70` / `1` | 真实缸径/杆径/并联缸数（决定最大推拉力） |
| `nominalMomentArmM` / `leverGeometryPinA` / `leverGeometryPinB` | `0.72` / 可选 | 标称力臂或真实几何销轴实时力臂 |
| `maxPistonSpeedMps` / `positionSpring` / `positionDamper` | `0.24` / `450000` / `95000` | 活塞极速与关节伺服刚度阻尼 |

**关键方法与属性**：
- `TargetValue`, `ActualValue`, `NormalizedPosition`, `ExtensionProgress`, `CurrentMomentArmMeters`, `CurrentMaxOutputForceOrTorque`, `CurrentPressureBar`, `LastCommand`, `CurrentExternalLoadRatio`, `IsStalled`, `JointAxisWorld`, `JointPivotWorld`, `CapAreaM2`, `RodAnnulusAreaM2`
- `public void BakeInitialPose();` / `public void SetLeverGeometryPins(Transform pinA, Transform pinB);`
- `public void SetExternalReactionLoad(float signedJointReaction, bool hardStopNegative = false, bool hardStopPositive = false);`（外部土壤阻力与硬止注入接口）
- `public void SetTargetDirect(float value, float maxPressureBar = -1f);` / `InitializeActuator()` / `ResetActuator()`

---

### 5. `HydraulicMotorActuator`、`PhysicalWinchHoist`、`PhysicalOutriggerSystem`、`PhysicalOutriggerLeg`、`LoadMomentIndicator`、`ConcretePumpUnit`
- **`HydraulicMotorActuator`**（`IMachineryActuator`）：360° 过阻尼连续回转马达；字段 `motorDisplacementCcPerRev`, `gearReduction`, `maxOutputDegPerSec`, `holdingSpringNm`, `dampingNmS`；属性 `AzimuthDeg`, `CurrentPressureBar`, `CurrentMaxTorqueNm`。
- **`PhysicalWinchHoist`**（`IMachineryActuator`）：多倍率物理钢缆卷扬；字段 `boomTipAnchor`, `boomTipRigidbody`, `hookBlockRigidbody`, `sheaveReevingFalls`, `minCableLengthM/maxCableLengthM`, `activeHeaveCompensationEnabled`, `ahcCompensationGain`；方法 `SetExternalCarrierHeaveVelocity(float)`, `TryHookNearestPayload(float)`, `AttachPayload(Rigidbody)`, `DetachPayload()`。
- **`PhysicalOutriggerSystem` & `PhysicalOutriggerLeg`**：碰撞实体支腿总控与单腿配置（`beamActuator`, `jackActuator`, `padBottomTransform`, `padRadius`）；方法 `Deploy()`, `Retract()`, `ToggleDeployment()`, `TriggerAutoLevel()`, `InjectManualJackCommand(float)`, `InjectManualBeamCommand(float)`, `GetSupportHalfExtentsMeters(Vector2)`；只读 `State`, `GroundedLegCount`, `TotalPadLoadN`, `IsDeployed`, `PadTelemetries`。
- **`LoadMomentIndicator`**：实时倾覆力矩限制器；事件 `OnSafetyLevelChanged`；字段 `warningThresholdPct = 75`, `cutoutThresholdPct = 95`, `enableAutomaticCutout = true`, `marineStabilityMode`；方法 `EvaluateStability(float, Vector3)`, `IsActuatorCommandBlocked(IMachineryActuator, float)`。
- **`ConcretePumpUnit`**（`IMachineryActuator, IMachineryAttachment`）：混凝土泵送单元；属性 `PumpRunning`, `CurrentOutputM3PerHour`, `TotalPouredM3`, `StrokePulseThisTick`。

---

## 二、🟢 L1 作业属具、视觉机构、输入与跨包桥接

### 1. 土方与通用作业属具
- **`ExcavatorBucketTool`**（`IMachineryAttachment, IMachineryEarthworksPort`）：字段 `toolWidthMeters`, `maxCapacityM3`, `localCuttingEdgeOffset`, **`localWidthAxis`**, **`localAttackAxis`**, **`localUpOpeningAxis`**, **`fillVisualTransform`**, `localInterior`, `localDumpOrigin`, `teeth`；属性 `FillVisualTransform`, `BoundSoilBackend`, `Geometry`, `CurrentFillM3`, `PayloadMassKg`；方法 `ConfigureBucket(...)`, `ConfigureSoilGeometry(...)`。
- **`DozerBladeTool`**（`IMachineryAttachment, IMachineryEarthworksPort`）：字段 `bladeWidthMeters`, `bladeHeightMeters`, `moldboardDepthMeters`, `maxCarryCapacityM3`, `localBottomEdgeOffset`, **`localWidthAxis`**, **`localAttackAxis`**, **`localUpAxis`**；方法 `ConfigureBlade(...)`。
- **`RipperTool`**（`IMachineryAttachment, IMachineryEarthworksPort`）：字段 `ripperWidthMeters`, `shankWidthMeters`, `localTipCenterOffset`, `localWidthAxis`, `localAttackAxis`, `shankTips`；方法 `ConfigureRipper(...)`。
- **`DumpBedTool`**（`IMachineryAttachment`）：字段 `bedRigidbody`, `materialReceiver`, `localInterior`, **`localUpAxis`**, **`localDischargeAxis`**, `localTailgateLip`, `tailgateWidthMeters`, `tailgateTransform`；属性 `TipAngleDeg`, `DischargeDirectionWS`, `UpDirectionWS`；方法 `IsTippingDumpPose(float = 18f)`, `ConfigureDumpBed(...)`。
- **`BulkMaterialReceiver`**（`IExactBulkMaterialReceiver`）：字段 `maxVolumeM3`, `carrierRigidbody`, **`fillVisualTransform`**, `emptyLocalY`, `fullLocalY`；属性 `FillVisualTransform`, `ExternalPayloadOwner`, `FillFraction`, `CurrentVolumeM3`, `CurrentPayloadMassKg`；方法 `TryBindExternalPayload`, `SetExternalPayload`, `ReceiveMaterial`, `ClearContents()`。
- **`ForkliftCarriageTool`**（托盘感测稳态拾取）、**`HydraulicGrappleTool`**（双瓣抓爪：`ConfigureGrapple`, `IsGripping`, `GrippedPayload`, `ReleaseGrip()`）、**`EarthworksMaterialZone`**（显式材质区标注：`ResolveParameters`）。

### 2. 视觉机械连杆与驾驶室联动
- **`MechanicalLinkageSolver`**（`DefaultExecutionOrder(-20)`）：有序多级连杆求解器，支持 `stages`（`MechanicalLinkageStage[]`）与零延迟后刷新 `postSolveCylinders`；方法 `AddParallelogramStage(...)`, `AddPlanarFourBarStage(...)`, `AddRatioStage(...)`, `CaptureRestPoses(bool autoMeasureLengths = true)`, `SolveNow()`, `TrySolveTwoCircleLocal(...)`。
- **`VisualHydraulicCylinderLink`**：单级液压油缸视觉同步（`Configure`, `AlignNow`, `ComputeAimRotation`；支持 6 个局部瞄准轴 `VisualAimAxis`）。
- **`VisualTelescopicCylinderLink`**：多节伸缩前顶油缸同步器（`baseAnchor`, `rodAnchor`, `stageTransforms`, `stageLengthMeters`, `aimAxis`；`Configure`, `AlignNow`）。
- **`VisualFourBarLinkage`**：平面余弦定理四杆连杆（解算 `KnucklePinTransform` 供油缸瞄准；`Configure`, `SolveNow`）。
- **`MachineryCabLeverDriver` & `MachineryLeverBinding`**：驾驶室单轴手柄、双轴先导摇杆与压力/LMI 指针驱动；方法 `AddLeverBinding(...)`, `AddDualAxisJoystick(...)`, `CaptureRestPoses()`, `RestoreRestPoses()`, `ApplyPreview(...)`, `EvaluateBindings(float)`。

### 3. 输入、HUD 与跨包桥接
- **`MachineryKeyboardInput`**（`IMachineryInput`）、**`MachineryInputBindingAsset`**（ScriptableObject）、**`MachineryKeyBindingSet`**、**`MachineryChannelKeyBinding`**：支持外部资产配置与运行时 `ApplyBindings` / `BindChannel` / `UnbindChannel` / `FormatChannelKeyHint`。
- **`MachineryTelemetryHUD`**：`visibleOnStart`, `dockTopLeft`, `HiddenChannelIds`。
- **`LandcraftMachineryBridge`**（Dist 属 **`com.hydrocraft.machinery.landcraft`**）：耦合底盘发动机 PTO 转速、支腿展收锁止行走与车队选中同步（`ptoWorkModeRpm`, `syncActiveFleetSelection`）。
- **`ArticulatedFrameSteering`**（Dist 属 **`com.hydrocraft.machinery.landcraft`**）：铰接车架折腰转向子系统（`maxArticulationAngleDeg`, `CurrentArticulationDeg`）。
- **`WatercraftMachineryBridge`**（Dist 属 **`com.hydrocraft.machinery.watercraft`**）：海上起重船与船体桥接，自动向 `PhysicalWinchHoist` 注入船体波浪升沉速度实现 AHC 主动波浪补偿。

---

## 三、🔵 L2 标准通道常量、接口、遥测与枚举

### `HydraulicChannelIds`（12 个预置通道常量，亦支持任意自定义字符串）

| 常量名 | 字符串值 | 典型用途 |
| :--- | :--- | :--- |
| `HydraulicChannelIds.Slew` | `"slew"` | 上车 360° 回转 |
| `HydraulicChannelIds.PrimaryBoom` | `"primary_boom"` | 主大臂 / 动臂 / 推土铲升降 / 叉车门架 |
| `HydraulicChannelIds.SecondaryStick` | `"secondary_stick"` | 斗杆 / 二节臂 |
| `HydraulicChannelIds.Telescopic` | `"telescopic"` | 伸缩臂伸出/缩回 |
| `HydraulicChannelIds.ToolTilt` | `"tool_tilt"` | 挖斗卷收 / 推土铲侧倾 / 门架前倾后仰 |
| `HydraulicChannelIds.Auxiliary` | `"auxiliary"` | 辅助属具通道（抓斗等） |
| `HydraulicChannelIds.HoistWinch` | `"hoist_winch"` | 卷扬吊钩收放 |
| `HydraulicChannelIds.Outriggers` | `"outriggers"` | 液压支腿 |
| `HydraulicChannelIds.ArticulatedSteer` | `"articulated_steer"` | 铰接车架转向 |
| `HydraulicChannelIds.ConcretePump` | `"concrete_pump"` | 混凝土泵送 |
| `HydraulicChannelIds.RearRipper` | `"rear_ripper"` | 后置松土器 |
| `HydraulicChannelIds.DumpBed` | `"dump_bed"` | 自卸货箱举升 |

### 全部扩展接口（11 个）
- 控制与子系统：`IMachineryInput`, `IMachineryControlModifier`, `IMachinerySubsystem`, `IMachineryActuator`, `IMachineryAttachment`, `IMachineryAudioSink`
- 土方解耦契约：`IEarthworksTool`, `IMachineryEarthworksPort`, `ISoilInteractionBackend`, `IEarthworksBackendLifecycle`, `IBulkMaterialReceiver`, `IExactBulkMaterialReceiver`, `IExternalBulkPayloadOwner`

### 全部核心结构体与枚举
- 指令与遥测：`MachineryControlInput`（`SetChannel`, `AddChannel`, `GetChannel`, `ClearChannels`, `CloneChannels` + 7 项功能布尔开关）、`MachineryTelemetry`、`HydraulicChannelTelemetry`、`OutriggerPadTelemetry`、`MachineryAudioTelemetry`、`MachineryEarthworksGeometry`、`EarthworksInteractionResult`、`BulkMaterialTransfer`、`BulkMaterialReceipt`
- 枚举：`HydraulicPowerSourceMode`、`CylinderJointAxisMode`、`PhysicalOutriggerState`、`LmiSafetyLevel`、`EarthworksMaterialKind`、`LinkageTopologyMode`（`Parallelogram4Bar`, `PlanarFourBar`, `TwoBarDyad`, `AngularRatioMirror`, `LinearRatioFollow`）、`LinkagePlaneNormal`（`LocalX/Y/Z`）、`VisualAimAxis`（`PositiveZ` ~ `NegativeX`）、`MachineryLeverSignalMode`（`None` ~ `ConcretePumpRunning`）、`MachineryControlMotionMode`（`Rotate`, `Translate`）

---

## 四、⚪ L3 底层回退后端、工厂与实验台工具

- `DiscreteEarthworksBackend`、`EarthworksBackendRegistry`、`MachinerySoilBinding`：未安装 `Soil`/`Earthworks` 时的轻量离散土方默认实现与注册表。
- `MachineryProceduralFactory`、`LandcraftMachineryFactory`（7 类工程车原型工厂，属 `machinery.landcraft`）、`WatercraftMachineryFactory`（海上浮吊原型工厂，属 `machinery.watercraft`）。
- `LeverArmDemoController`、`LeverArmGeometryVisualizer`、`LeverArmBenchEntry`：力臂销轴几何验证实验台组件。

---

## 五、Editor 菜单清单（6 项）

| 菜单路径 | 功能 |
| :--- | :--- |
| `Tools > HydroCraft Machinery > Create Land Engineering Site Demo Scene` | 生成 7 类陆地工程机械综合演示场 |
| `Tools > HydroCraft Machinery > Create Offshore Floating Crane Demo Scene` | 生成海上 AHC 波浪补偿浮吊演示场 |
| `Tools > HydroCraft Machinery > Create Lever-Arm Geometry Pin Demo Scene` | 生成销轴动态力臂对比实验台 |
| `Tools > HydroCraft Machinery > Advanced > Run All Core Self-Diagnostics (20 Tests)` | 运行 20 项机械核心物理自检 |
| `Tools > HydroCraft Machinery > Advanced > Run Landcraft Bridge Diagnostics (4 Tests)` | 运行 4 项陆上桥接自检 |
| `Tools > HydroCraft Machinery > Advanced > Run Watercraft Bridge Diagnostics (2 Tests)` | 运行 2 项海上桥接自检 |
