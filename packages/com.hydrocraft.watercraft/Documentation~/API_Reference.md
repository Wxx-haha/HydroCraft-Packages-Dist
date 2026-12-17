# HydroCraft Watercraft 完整 API 参考手册（38 个公开类型）

命名空间：`HydroCraft.Watercraft`（核心包 `com.hydrocraft.watercraft`，强依赖 `com.hydrocraft.water`）。

---

## 一、🟢 L1 核心载具、船体与推进组件

### 1. `WatercraftController`（`MonoBehaviour`）
水上/两栖/水下载具四层开闭总控制器（`IWatercraftInput → IWatercraftControlModifier[] → IWatercraftSubsystem[] → IWatercraftPropulsor[] & RudderSurface[]`）。

**静态成员与事件**：
- `public static event Action<WatercraftController> OnActiveVehicleChanged;`
- `public static IReadOnlyList<WatercraftController> AllVehicles { get; }`
- `public static WatercraftController ActivePlayerVehicle { get; }`
- `public static void SetActivePlayerVehicle(WatercraftController target);`
- `public static bool SwitchToVehicleSlot(int slotIndex);`
- 实例事件：`OnCameraToggleRequested`、`OnBilgePumpToggleRequested`

**关键属性与方法**：
- `DisplayName`, `FleetSlotOrder`, `IsPlayerControlled`, `AutoAddDefaultKeyboardInput`, `EnableBuiltInFleetSwitchHotkeys`, `TurnBankStrength`, `AccelerationBowTrim`, `CockpitCameraAnchor`, `OrbitCameraDistance`, `OrbitCameraHeight`
- 子组件只读访问：`Hull`, `AttachedRigidbody`, `WaterCoupler`, `ControlModifiers`, `Subsystems`, `Propulsors`, `Rudders`, `CurrentInput`, `TotalThrustN`, `AverageNormalizedRpm`, `AverageRudderAngleDeg`, `AnyPropulsorSubmerged`
- 控制接入：
  ```csharp
  public void SetCustomInputProvider(IWatercraftInput provider);
  public void InjectControlInput(in WatercraftControlInput input);
  public void ClearInjectedInput();
  public void RegisterControlModifier(IWatercraftControlModifier modifier); // UnregisterControlModifier
  public void RegisterSubsystem(IWatercraftSubsystem subsystem);            // UnregisterSubsystem
  public void RefreshModules();
  public void ResetUpright();
  public void StepControlAndPropulsion(WaterSystemManager waterManager, in WatercraftControlInput input, float dt);
  ```

---

### 2. `WatercraftHull`（`MonoBehaviour`）
Burst 加速船体静水浮力、水动力阻尼、滑行升力、气动风阻与浅滩搁浅求解核心。
- 事件：`public event Action<float, Vector3> OnGrounded;`、`public event Action<WatercraftCollisionEvent> OnHullCollision;`
- 关键配置：`Category`, `HullMode`（`ExactMeshBuoyancy`/`PontoonGridBuoyancy`）, `BuoyancyMesh`, `Pontoons`（`WatercraftPontoon[]`）, `LocalCenterOfMass`, `EnableAerodynamicWind`, `WindageAreaSqM`, `RemoteVisualProxyMode`
- 关键状态：`TotalHullVolume`, `SolverTriangleCount`, `IsBurstActive`, `Telemetry`（`WatercraftHullTelemetry`）, `EffectiveLinearVelocityWS`, `EffectiveAngularVelocityWS`
- 核心方法：
  ```csharp
  public void ApplyCategoryPreset(WatercraftCategory targetCategory);
  public float AutoCalibrateMassForDraft(float targetSubmergedFraction = 0.45f, float waterDensity = 1025f);
  public void SetExternalBuoyancyScale(float scale);
  public void SetDynamicLoad(float addedMassKg, Vector3 addedCoMShiftLocal);
  public void SetExternalWindVelocity(Vector3 windVelocityWS);
  public void AddExternalAerodynamicForce(Vector3 worldForceN, Vector3 worldApplicationPoint);
  public void ApplyRemoteState(...); // 联机视觉代理
  public HullHydroResult EvaluateInstantaneous(WaterSystemManager waterManager);
  public void RebuildSolverIfNeeded(bool force);
  ```

---

### 3. 推进器与舵面
- **`PropellerThruster`**（`IWatercraftPropulsor`）：螺旋桨推进器，`MountMode` 支持 `FixedShaft` / `OutboardSteerable` / `BowSternThruster`；属性 `MaxForwardThrustN`, `MaxPitchSpeedMs`, `MaxSteerAngleDeg`, `VisualSteerPivot`, `VisualBladeHub`, `IsSubmerged`, `CurrentThrustN`, `NormalizedRpm`, `PropwashSpeedMs`。
- **`WaterjetThruster`**（`IWatercraftPropulsor`）：矢量喷水推进器与倒车斗；属性 `MaxThrustN`, `VisualNozzlePivot`, `IsSubmerged`, `CurrentThrustN`, `NormalizedRpm`, `PropwashSpeedMs`。
- **`RudderSurface`**：水动力舵面（关联上游 `LinkedPropeller` 获得零速桨洗转向能力）；属性 `RudderAreaSqM`, `VisualBladePivot`, `CurrentAngleDeg`, `LastForceWS`, `IsSubmerged`。

---

### 4. 进水沉没、潜艇、两栖、系泊与耦合组件
- **`WatercraftFloodingSystem`**：8 点舷墙越浪 + Torricelli 破口渗水（`HullBreach`）+ 自由液面晃动横倾 + 抽水泵；事件 `OnSunk`、`OnHullBreached`；只读状态 `MaxFloodVolumeM3`, `FloodedVolumeM3`, `FloodFraction`, `FloodedMassKg`, `NetIngressRateM3s`, `IsSunk`, `IsOvertopping`, `ActiveBreachCount`, `SloshAnglesDeg`；方法 `ConfigureCompartment(...)`, `AddBreach(Vector3, float)`, `TriggerTestWaterlineBreach(float)`, `RepairAllBreaches()`, `ToggleBilgePump()`, `RestoreAndDrain()`。
- **`BilgeWaterRenderer`**：半透明晃动舱底积水渲染器（`ConfigureSurface`, `SyncVisualNow`）。
- **`SubmersibleBallastModule`**（`IWatercraftSubsystem`）：潜艇压载舱与定深 PID 自动驾驶；事件 `OnCrushDepthExceeded`；属性 `NeutralBuoyancyScale`, `BallastFillFraction`, `CurrentDepthMeters`, `TargetDepthMeters`, `CrushDepthMeters`, `HullPressurePa`, `HullPressureAtm`, `HullPressureBar`, `IsNearCrushDepth`, `IsCrushDepthExceeded`, `EmergencyBlowActive`, `VisualDivePlanes`；方法 `CalibrateNeutralBuoyancy(float = 1025f)`, `TriggerEmergencySurfaceBlow()`, `ResetToSurface()`。
- **`AmphibiousDriveModule`**（`IWatercraftSubsystem`）：基于 `WheelCollider` 的独立式两栖驱动（`Wheels` 为 `AmphibiousWheelSlot[]`，状态 `CurrentMode`, `GroundedWheelCount`, `AverageWheelRpm`；如需与 `com.hydrocraft.landcraft` 深度联动请改用 `AmphibiousLandWaterBridge`）。
- **`MooringTetherSubsystem`、`MooringLine`、`MooringBollard`**：码头系泊缆绳子系统（事件 `OnLineAttached`/`OnLineDetached`/`OnLineSnapped`；方法 `AttachLine`, `AttachLineToTransform`, `AdjustLineLength`, `DetachLine`, `DetachAllLines`；`MooringBollard.FindNearest`）。
- **`WatercraftWaterCoupler`**：船体与 `WaterInteractionSystem` 的 SDF 尾浪与船首飞沫耦合器（属性 `HullMask`, `WakeShape`, `ResolvedHalfExtentsXZ`）。
- **`WatercraftCameraRig`**：`CameraMode`（`OrbitFollow`/`Cockpit`/`FreeInspect`）、`ExplicitTarget`, `ActiveTarget`, `ApplyOrbitInput`, `CycleCameraMode()`, `SnapToTarget()`。
- **`WatercraftKeyboardInput` & `WatercraftKeyBindings`**、`WatercraftTelemetryHUD`。

---

## 二、🔵 L2 扩展接口、遥测结构体与枚举

- **4 大开闭接口**：`IWatercraftInput`, `IWatercraftControlModifier`, `IWatercraftSubsystem`, `IWatercraftPropulsor`。
- **控制与遥测结构体**：
  - `WatercraftControlInput`（`throttle`, `steer`, `lateralThrust`, `verticalThrust`, `brake`, `toggleBilgePump`, `toggleCameraView`）
  - `WatercraftHullTelemetry`（`totalHullVolume`, `submergedVolume`, `submergedFraction`, `displacedMassKg`, `netBuoyancyForce`, `netHydroDragForce`, `netPlaningLiftForce`, `centerOfBuoyancyWS`, `minUnderKeelClearance`, `isGrounded`, `speedKnots`, `heelAngleDeg`, `trimAngleDeg`, `headingDeg`, `heaveDisplacementM`, `heaveVelocityMs`, `draftMeters`, `maxHydrostaticPressurePa`）
  - `WatercraftCollisionEvent`、`WatercraftPontoon`、`HullBreach`、`WatercraftKeyBindings`、`AmphibiousWheelSlot`
- **枚举（6 个）**：`WatercraftCategory`（`Speedboat`, `DisplacementShip`, `Amphibious`, `Submersible`, `Custom`）、`WatercraftHullMode`（`ExactMeshBuoyancy`, `PontoonGridBuoyancy`）、`PropellerMountMode`（`FixedShaft`, `OutboardSteerable`, `BowSternThruster`）、`AmphibiousDriveMode`（`Land`, `SurfTransition`, `Water`）、`WatercraftCameraMode`（`OrbitFollow`, `Cockpit`, `FreeInspect`）、`WatercraftCollisionZone`（`Bow`, `Stern`, `Port`, `Starboard`, `Keel`, `TopDeck`）。

---

## 三、⚪ L3 底层 Burst 求解器、特效与网格工具

- `WatercraftHullBurstSolver`、`HullHydroParams`、`HullHydroResult`：Burst 水线三角形裁剪静水压强积分内核。
- `WatercraftPropulsionVfx`：静态粒子发射器（`EmitWaterjetPlume`, `EmitPropellerBoil`, `EmitLateralThrusterWash`, `EmitSubmergedCavitationBubbles`）。
- `WatercraftHullMeshGenerator`：程序化封闭浮力网格生成器（`BuildVHullMesh`, `BuildOpenCockpitVHullMeshes`, `BuildBoxHullMesh`, `BuildSubmarineHullMesh`）。

---

## 四、Editor 菜单清单

| 菜单路径 | 功能 |
| :--- | :--- |
| `Tools > HydroCraft Watercraft > Setup 4-Vehicle Showcase Demo` | 生成快艇 + 巡逻舰 + 两栖车 + 潜艇 4 载具联合演示 |
| `Tools > HydroCraft Watercraft > Advanced > Setup M1 Buoyancy Test Bench` | 生成阿基米德浮力与稳心验证台 |
| `Tools > HydroCraft Watercraft > Advanced > Run All Self-Diagnostics (24 Tests)` | 运行 24 项水上与水下载具全量自检 |
