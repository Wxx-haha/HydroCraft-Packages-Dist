# HydroCraft Landcraft 完整 API 参考手册（65 个公开类型）

命名空间：`HydroCraft.Landcraft`（核心包 `com.hydrocraft.landcraft` 及可选桥接包 `landcraft.water` / `landcraft.watercraft`）。

---

## 一、🟢 L1 核心控制器与底盘组件

### 1. `LandVehicleController`（`MonoBehaviour`）
陆上载具总控制器。

**静态成员与事件**：
- `public static event Action<LandVehicleController> OnActiveVehicleChanged;`
- `public static IReadOnlyList<LandVehicleController> AllVehicles { get; }`
- `public static LandVehicleController ActivePlayerVehicle { get; }`
- `public static void SetActivePlayerVehicle(LandVehicleController target);`
- `public static bool SwitchToVehicleSlot(int slotIndex);`
- 实例事件：`public event Action<VehicleCollisionEvent> OnVehicleCollision;`, `public event Action OnCameraToggleRequested;`

**关键属性与方法**：
- 配置属性：`DisplayName`, `IsDrivable`, `IsTowableTrailer`, `FleetSlotOrder`, `IsPlayerControlled`, `AutoAddDefaultKeyboardInput`, `PhysicsSubsteps = 6`, `CenterOfMassOffset`, `WheelbaseMeters`, `Axles`, `SurfaceRegistry`, `CockpitCameraAnchor`, `OrbitCameraDistance`, `OrbitCameraHeight`, `EnableBuiltInFleetSwitchHotkeys`, `DiffLocked`, `ExternalLandDriveSuppressed`, `RemoteVisualProxyMode`。
- 模块只读访问：`AttachedRigidbody`, `Engine`, `Transmission`, `Assists`, `Aerodynamics`, `Lights`, `TrackedChassis`, `AllWheels`, `Subsystems`, `CurrentInput`, `Telemetry`, `WheelTelemetries`, `EffectiveLinearVelocityWS`。
- 业务接入方法：
  ```csharp
  public void SetCustomInputProvider(IVehicleInput provider);
  public void InjectControlInput(in VehicleControlInput input);
  public void ClearInjectedInput();
  public void RegisterControlModifier(IVehicleControlModifier modifier); // UnregisterControlModifier
  public void RegisterSubsystem(IVehicleSubsystem subsystem);            // UnregisterSubsystem
  public void RegisterAudioSink(IVehicleAudioSink sink);
  public void SetExternalOutriggerLock(bool locked);
  public void RefreshModules();
  public void ApplyRemoteState(...); // 联机视觉代理
  public void ResetUpright(float liftMeters = 0.8f);
  public void StepVehicle(float dt);
  ```

---

### 2. `VehicleWheelUnit` & `VehicleAxleGroup`
- **`VehicleWheelUnit`**：单轮悬架与 Pacejka 轮胎物理；关键字段 `contactMode = SphereCast`, `groundLayerMask`, `wheelRadius`, `wheelWidth`, `wheelMassKg`, `suspensionRestLength`, `springRateNm`, `bumpDamperNsM`, `reboundDamperNsM`, `tirePreset`, `gripMultiplier`, `maxBrakeTorqueNm`, `hasHandbrake`, `visualWheelTransform`, `visualKnuckleTransform`, `invertVisualSpin`；只读状态 `IsGrounded`, `Compression`, `CompressionRatio`, `NormalLoadN`, `Rpm`, `SteerAngleDeg`, `LongitudinalSlip`, `LateralSlipAngleDeg`, `SelfAlignTorqueNm`, `WadingDepthM`, `SurfaceType`, `ContactPointWS`, `ContactNormalWS`, `HasDeformableGround`；方法 `AutoTuneSuspension(...)`, `SetExternalWadingState(...)`, `SetExternalSoilState(...)`, `ReleaseStaticParkingAnchor()`, `ApplyRemoteVisualState(...)`, `BuildTelemetry()`, `EvaluatePacejka(...)`。
- **`VehicleAxleGroup`**：按轴配对左右轮；字段 `axleName`, `leftWheel`, `rightWheel`, `overrideChassisRigidbody`, `isDriven`, `isSteerable`, `maxSteerAngleDeg`, `steerScale`, `antiRollStiffnessNm`, `swayBarDisconnected`, `differentialMode`, `lsdLockStrength`, `brakeBias`；方法 `ApplyAckermannSteering`, `ApplyAntiRollBar`, `SplitDifferentialTorque`。

---

### 3. `EngineModule` & `TransmissionModule`
- **`EngineModule`**：支持燃油机（`InternalCombustion`）与纯电直驱（`ElectricMotor`）；事件 `OnEngineHydroLocked`、`OnIgnitionStateChanged`；状态 `IgnitionState`, `IsRunning`, `IsCranking`, `CrankProgress`, `IsHydroLocked`, `CurrentRpm`, `NormalizedRpm`, `CurrentBoostBar`, `LastOutputTorqueNm`, `FuelFraction`, `ExternalPtoLoadTorqueNm`；方法 `StartIgnition()`, `StopIgnition()`, `SetAccessoryPower()`, `ToggleIgnition()`, `SetRunning(bool)`, `TriggerHydroLock()`, `ClearHydroLockAndRestart()`, `AddExternalPtoLoadTorque(float)`, `ResetEngine()`。
- **`TransmissionModule`**：支持 `Automatic`/`Manual`/`Sequential`/`ElectricSingleSpeed`；字段 `automaticSelector`, `transferCase`, `enableAutomaticIdleCreep`, `idleCreepTargetSpeedMs`, `forwardGearRatios`, `reverseGearRatio`, `finalDriveRatio`, `lowRangeMultiplier`；方法 `SetAutomaticSelector(AutomaticSelectorMode)`, `ShiftToGear(int targetGear, float forwardSpeedMs = 0f, bool enforceSafetyGuard = false)`, `SetGear(int)`, `SetAutomaticForward()`, `SetAutomaticReverse()`, `CycleTransferCase()`, `ResetTransmission()`。

---

### 4. 履带底盘、FBX 铰接履带与驾驶室驱动
- **`TrackedChassisModule`**：差速履带与**独立双履带控制**核心；字段 `leftTrackWheels`, `rightTrackWheels`, `pivotTurnTorqueNm`, `skidSteerYawTorqueNm`, `maxTrackedSpeedMs`, **`lockIdleTrackOnSingleSideDrive = true`**, **`holdTracksWhenNeutral = true`**, `reverseTrackSpeedFactor`, `idleTrackLockBrakeMultiplier`；只读状态 `LeftTrackSpeedMs`, `RightTrackSpeedMs`, `IsIndependentTrackDriveActive`, `IsLeftTrackLocked`, `IsRightTrackLocked`；方法 `ConfigureTracks(...)`, `StepTrackedDrive(...)`。
- **`ArticulatedMeshTrackBelt`**（`ITrackVisualBelt`）：驱动美术 FBX 铰接履带板与驱动轮/引导轮/支重轮/托带轮；字段 `trackedChassis`, `trackSide`, `vehicleForwardReference`, `linksContainer`, `explicitLinks`, `orderingMode`（`ChildOrder`/`AutoNearestNeighborLoop`）, `directionMode`（`AutoDetect`/`Forward`/`Reverse`）, `lateralAxis`, `wheels`（`TrackWheelVisual[]`）, `conformBottomRunToRoadwheels`, `roadWheels`, `roadwheelInfluenceRadiusM`；方法 `Configure(...)`, `ConfigureExplicitLinks(...)`, `AdvanceTrack(float, float)`, `RebuildLoopCache()`, `ApplyTrackVisualsNow()`, `ResetTrackPose()`, `AutoEstimateAllWheelRadii()`, `EstimateWheelRadiusFromBounds(...)`。
- **`ProceduralTrackBelt`**（`ITrackVisualBelt`）：56 节带防滑齿与顶部悬垂的程序化钢履带（`ConfigureTrack`, `AdvanceTrack`, `RebuildTrackMesh`）。
- **`VehicleCockpitControlDriver` & `VehicleCockpitBinding`**：驾驶室方向盘、踏板、换挡杆、双履带操纵杆与指针绑定器（支持 18 种 `VehicleControlSignal`）；方法 `AddBinding(...)`, `CaptureRestPoses()`, `RestoreRestPoses()`, `ApplyPreview(...)`, `EvaluateBindings(float)`。

---

### 5. 电子辅助、气动、特种扩展子系统、输入与桥接
- **`VehicleElectronicAssists`**：`EnableAbs`, `EnableTcs`, `EnableEsc`, `EnableHillHold`, `EnableRetarder` 与实时激活态 `AbsActive`/`TcsActive`/`EscActive`/`HillHoldActive`。
- **`VehicleAerodynamics`**：`DragCoefficient`, `FrontalAreaM2`, `SideAreaM2`, `DownforceCoefficient`, `AutoEstimateAreasFromBounds`；方法 `EstimateAreasFromBounds()`, `SetExternalWindVelocity(Vector3)`, `AddExternalAerodynamicForce(Vector3)`。
- **`MotorcycleBalanceModule`**：两轮逆转向倾角稳定（`TargetLeanAngleDeg`, `CurrentLeanAngleDeg`, `VisualForkPivot`）。
- **`OutriggerStabilizerSubsystem` & `OutriggerLegSlot`**：轻量支腿（`Deploy`, `Retract`, `ToggleDeployment`, `State`, `GroundedLegCount`）。
- **`ArticulatedCraneArmSubsystem`**：随车吊臂（`ConfigureRig`, `SetCranePose`, `AttachPayload`, `DetachPayload`, `TryHookNearestPayload`）。
- **`TrailerHitchSubsystem`**：重卡挂车牵引（事件 `OnTrailerAttached`/`OnTrailerDetached`；方法 `AttachTrailer`, `DetachTrailer`, `TryAttachNearestTrailer`；属性 `IsTrailerAttached`, `JackknifeAngleDeg`）。
- **`VehicleWinchSubsystem`**：越野绞盘（事件 `OnWinchCableSnapped`；方法 `AttachToWorldPoint`, `AttachToTransform`, `Detach`, `AdjustCableLength`；属性 `IsAttached`, `CurrentTensionN`）。
- **`VehicleCameraRig`**：`TargetVehicle`, `CockpitMode`, `EnableBuiltInMouseOrbit`, `ApplyOrbitInput`, `ToggleViewMode()`。
- **`VehicleKeyboardInput` & `VehicleKeyBindings`**：支持 `TrackControlMode`（`DriveAndSteer` / `IndependentDualTrack`）、`AllowRuntimeModeToggle = true`、事件 `OnTrackControlModeChanged`、方法 `SetTrackControlMode`, `ToggleTrackControlMode`, `IsUsingIndependentDualTrack`, `ResetState`, `PollVehicleSwitchSlotKey`。
- **`VehicleTelemetryHUD`**、**`VehicleLightController`**（`ConfigureLightGroups`, `ToggleHeadlights`, `ToggleEmergencyStrobes`）、**`VehicleSurfaceVfx`**、**`VehicleSurfaceOverride`**、**`VehicleSurfaceRegistry`**（`RuntimeDefault`, `GetProperties`, `ResolveSurface`, `InvalidateTerrainCache`）。
- **`VehicleWaterFordingCoupler`**（Dist 属 **`com.hydrocraft.landcraft.water`**）：`AirIntakeLocalPos`, `EnableSnorkelHydroLock`, `MaxWadingDepthM`, `IntakeSubmersionM`, `WadingDragMultiplier`。
- **`AmphibiousLandWaterBridge`**（Dist 属 **`com.hydrocraft.landcraft.watercraft`**）：`CurrentRegime`, `UpdateRegimeArbitration()`, `ClassifyRegime(...)`。

---

## 二、🔵 L2 接口、结构体与全部枚举

- **接口（6 个）**：`IVehicleInput`, `IVehicleControlModifier`, `IVehicleSubsystem`, `IVehicleAudioSink`, `IVehicleDeformableSurface`, `ITrackVisualBelt`。
- **结构体（6 个）**：
  - `VehicleControlInput`（`throttle`, `brake`, `signedDrive`, `steer`, **`useIndependentTracks`**, **`leftTrack`**, **`rightTrack`**, **`leftTrackBrake`**, **`rightTrackBrake`**, `clutch`, `handbrake`, `shiftUp`, `shiftDown`, `hasDirectGearRequest`, `directGear`, `toggleIgnition`, `toggleLowRange`, `toggleDiffLock`, `toggleTrailerHitch`, `toggleOutriggers`, `toggleHeadlights`, `toggleEmergencyLights`, `toggleCameraView`, `winchAxis`, `craneSlew/Boom/Extend/Hoist`）
  - `VehicleTelemetry`（6-DOF 位姿、`localGForce`、`localAngularVelocityDegS`、引擎/涡轮/挡位、`steeringSelfAlignTorqueNm`、ABS/TCS/ESC、涉水深与主导地表）
  - `VehicleWheelTelemetry`、`VehicleAudioTelemetry`、`VehicleCollisionEvent`、`TrackWheelVisual`、`VehicleSurfaceProperties`、`SurfaceKeywordMapping`
- **枚举（21 个）**：
  - 履带与驾驶室：`TrackedControlMode`（`DriveAndSteer`, `IndependentDualTrack`）、`TrackBeltSide`（`Left`, `Right`, `Manual`）、`TrackLinkOrderingMode`（`ChildOrder`, `AutoNearestNeighborLoop`）、`TrackDirectionMode`（`AutoDetect`, `Forward`, `Reverse`）、`TrackLocalAxis`（`LocalX/Y/Z`）、`CockpitLocalAxis`、`CockpitMotionMode`（`Rotate`, `Translate`）、`VehicleControlSignal`（19 项：`None` ~ `RightTrackCommand`）
  - 动力与底盘：`WheelContactMode`（`SingleRay`, `SphereCast`, `MultiRayArc`）、`TireCompoundPreset`（`Street`, `AllTerrain`, `MudTerrain`, `SportSlick`, `SnowIce`, `SteelTrack`, `MotorcycleTouring`, `Custom`）、`PowerSourceType`、`EngineIgnitionState`（`Off`, `Accessory`, `Cranking`, `Running`, `Stalled`）、`AutomaticSelectorMode`（`Park`, `Reverse`, `Neutral`, `Drive`, `Low`）、`TransmissionMode`、`TransferCaseMode`（`High2WD`, `High4WD`, `Low4WD`）、`DifferentialMode`、`SurfaceMaterialType`（`Asphalt` ~ `WaterShallow`）、`VehicleCollisionZone`、`OutriggerState`、`OutriggerLegSlot`、`AmphibiousRegime`（`Land`, `SurfTransition`, `Water`）

---

## 三、⚪ L3 底层池、原型工厂与钩子

- `VehicleSkidmarkPool`（硬地胎痕对象池：`GetOrCreate`, `AddSkidMark`）
- `VehicleProceduralFactory`（7 类演示陆车快速生成器）
- `LandcraftEditorHooks`（Runtime 与 Editor 解耦钩子）

---

## 四、Editor 菜单清单（5 项）

| 菜单路径 | 功能 |
| :--- | :--- |
| `Tools > HydroCraft Landcraft > Create Proving Ground Demo Scene` | 生成 6 车综合试车场演示 |
| `Tools > HydroCraft Landcraft > Create Terrain Off-Road Demo Scene` | 生成 512×512m Terrain 6 层地貌越野演示 |
| `Tools > HydroCraft Landcraft > Upgrade Coastal Amphibious Vehicles` | 一键为两栖车升级 `AmphibiousLandWaterBridge` |
| `Tools > HydroCraft Landcraft > Advanced > Run All Self-Diagnostics (32 Tests)` | 运行 32 项载具与双履带全量自检 |
| `Tools > HydroCraft Landcraft > Advanced > Run Water & Amphibious Bridge Diagnostics (2 Tests)` | 运行涉水与两栖桥接自检 |
