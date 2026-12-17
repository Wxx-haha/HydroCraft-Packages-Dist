# 7 大端到端实战装配配方（Scenario Recipes）

本文直接回答 **“拿到美术模型或地形后，按什么层级挂哪些组件、填哪些关键参数、写哪几行代码就能跑起来”**。所有类与接口均已与 `v1.2.2` 源码逐一核对。

---

## 配方 1：自定义 FBX 履带推土机（真实履带 + 多连杆 + 推土/松土）

**所需包**：`landcraft` + `machinery` + `soil` + `earthworks`（Dist 模式另加 `machinery.landcraft`、`soil.landcraft`、`earthworks.machinery`）。

### 1. 推荐节点层级（Hierarchy）

```text
MyBulldozer (Root)
├─ [Rigidbody (22000 kg), BoxCollider (底盘高出轮底), LandVehicleController, EngineModule, TransmissionModule]
├─ [TrackedChassisModule, VehicleKeyboardInput, VehicleTelemetryHUD]
├─ [MachineryRig, HydraulicPowerUnit, HydraulicValveBank, LandcraftMachineryBridge]
├─ [MachineryKeyboardInput, MachineryTelemetryHUD, MachineryEarthworksRigBinder (可选调优)]
├─ Wheels/
│  ├─ Wheel_L0..L5  -> VehicleWheelUnit (TirePreset = SteelTrack)
│  └─ Wheel_R0..R5  -> VehicleWheelUnit (TirePreset = SteelTrack)
├─ TrackBelts/
│  ├─ TrackBelt_L   -> ArticulatedMeshTrackBelt (Side = Left, 拖入美术履带板与导轮/驱动轮/支重轮)
│  └─ TrackBelt_R   -> ArticulatedMeshTrackBelt (Side = Right)
├─ PushBeam (Rigidbody + ConfigurableJoint 绕 X 轴俯仰 + HydraulicCylinderActuator[ChannelId="primary_boom"])
│  └─ BladeBody (Rigidbody + ConfigurableJoint 绕 Z 轴侧倾 + HydraulicCylinderActuator[ChannelId="tool_tilt"])
│     └─ [DozerBladeTool (宽/高/刀刃偏移/localWidthAxis/localAttackAxis)]
├─ RearRipper (Rigidbody + ConfigurableJoint + HydraulicCylinderActuator[ChannelId="rear_ripper"])
│  └─ [RipperTool + 1~3 个齿尖子 Transform]
├─ VisualRig/
│  ├─ MechanicalLinkageSolver (驱动美术推杆/摇臂/双举升油缸防穿模同步)
│  ├─ VisualHydraulicCylinderLink (×N：自动瞄准基座与推臂锚点)
│  └─ CabVisuals -> VehicleCockpitControlDriver (行走手柄/踏板) + MachineryCabLeverDriver (铲刀/松土手柄)
└─ Scene 全局单实例:
   └─ EarthworksWorld -> [EarthworksWorldCoordinator, MachineryEarthworksBridge, EarthworksTelemetryHUD]
```

### 2. 关键配置要点
1. **双履带独立控制**：在 `TrackedChassisModule` 中按需设置 `ControlMode = TrackedControlMode.IndependentDualTrack`（或运行时按 **`Tab`** 键在 `WASD` 与 `DualTrack` 间无缝切换），开启 `LockIdleTrackOnSingleSideDrive = true` 实现现代推土机单边驱动自动锁止另一侧履带。
2. **自定义 FBX 朝向**：若你的推土铲模型并非 `+X` 宽 / `+Z` 朝前，直接在 `DozerBladeTool` 上配置 `localWidthAxis`、`localAttackAxis`、`localUpAxis`——`EarthworksBladeAgent` 与 `EarthworksBladeWaveVisual` 会自动按你的局部轴生成滚动土浪与切削刃。
3. **单机覆写调优**：在根节点加挂 `MachineryEarthworksRigBinder`，可独立覆写 `overrideBladeWedgeCapacityM3`、`bladeSideCastSensitivity`、`overrideMaxTrackJackUpTiltDeg`（如 13.5° 支起倾角上限）。

### 3. 最小 C# 驱动示例（代码直控前进 + 落铲）

```csharp
using HydroCraft.Landcraft;
using HydroCraft.Machinery;
using UnityEngine;

public sealed class AutoDozerPass : MonoBehaviour
{
    public LandVehicleController vehicle;
    public MachineryRig rig;

    private void FixedUpdate()
    {
        var vCmd = VehicleControlInput.Zero;
        vCmd.signedDrive = 0.75f;
        vCmd.throttle = 0.75f;
        vehicle.InjectControlInput(in vCmd);

        var mCmd = MachineryControlInput.Zero;
        mCmd.SetChannel(HydraulicChannelIds.PrimaryBoom, -0.35f); // 下压推土铲
        rig.InjectControlInput(in mCmd);
    }
}
```

---

## 配方 2：自定义 FBX 履带挖掘机（挖土 + 倒土 + 硬度支起履带）

**所需包**：同配方 1。

### 1. 推荐节点层级

```text
MyExcavator (Root)
├─ [Rigidbody, LandVehicleController, TrackedChassisModule, MachineryRig, HydraulicPowerUnit, HydraulicValveBank, LandcraftMachineryBridge]
├─ UpperHouse (Rigidbody + ConfigurableJoint 绕 Y 轴 + HydraulicMotorActuator[ChannelId="slew"])
│  └─ Boom (Rigidbody + ConfigurableJoint + HydraulicCylinderActuator[ChannelId="primary_boom"])
│     └─ Stick (Rigidbody + ConfigurableJoint + HydraulicCylinderActuator[ChannelId="secondary_stick"])
│        ├─ VisualFourBarLinkage (H 型摇杆 + 狗骨连杆实时解算 KnucklePinTransform)
│        └─ Bucket (Rigidbody + ConfigurableJoint + HydraulicCylinderActuator[ChannelId="tool_tilt"])
│           └─ [ExcavatorBucketTool (bladeWidth/maxCapacityM3/localWidthAxis/localAttackAxis/localOpeningAxis/localInterior/fillVisualTransform)]
└─ Scene 全局: EarthworksWorld -> [EarthworksWorldCoordinator, MachineryEarthworksBridge]
```

### 2. 关键配置要点
1. **显式隐藏静态占位土**：如果你的 FBX 挖斗自带静态占位土块，把它拖到 `ExcavatorBucketTool` 的 `fillVisualTransform` 字段——`MachineryEarthworksBridge` 绑定时会自动隐藏该占位网格，改由 `EarthworksBucketFillVisual` 的 15×15 动态有机土堆接管，不依赖任何节点命名！
2. **完全收斗防穿地与支起履带**：`EarthworksBucketAgent` 默认根据 `localInterior` 自动在任意局部轴推导 9 个全钢背/斗底探针（亦可手动拖入 `customHullProbes` 或覆写 `hullSkinThicknessOverrideM`）；遇到高硬度黏土或基岩时自动通过雅可比转置向动臂/斗杆油缸回灌压力并在下压时平稳支起前履带。
3. **一键参考样板**：执行菜单 **`Tools > HydroCraft Earthworks > Create Joint Earthworks Site Demo Scene`** 可生成完整物理联动的挖掘机 + 自卸车 + 推土机参考场景。

---

## 配方 3：自定义 FBX 自卸卡车（后翻与左右侧翻）

**所需包**：同配方 1。

### 1. 推荐节点层级

```text
MyDumpTruck (Root: 6x6 重卡)
├─ [Rigidbody, LandVehicleController (3轴 6轮), EngineModule, TransmissionModule]
├─ [MachineryRig, HydraulicPowerUnit, HydraulicValveBank, LandcraftMachineryBridge]
├─ DumpBed (Rigidbody + ConfigurableJoint 绕货箱铰链轴 + HydraulicCylinderActuator[ChannelId="dump_bed"])
│  ├─ [DumpBedTool (localInterior, localTailgateLip, tailgateWidthMeters, localUpAxis, localDischargeAxis)]
│  ├─ [BulkMaterialReceiver (maxVolumeM3, fillVisualTransform)]
│  └─ [BoxCollider 围板碰撞体]
└─ FrontHoist -> VisualTelescopicCylinderLink (多节伸缩前顶油缸，0mm 穿模自动随举升伸展)
```

### 2. 后翻 vs 侧翻自卸车关键配置
- **常规后翻自卸车**：`DumpBedTool.localUpAxis = Vector3.up`，`localDischargeAxis = Vector3.back`（`-Z`），`localTailgateLip` 指向后尾门唇口。
- **右侧翻自卸车**：`DumpBedTool.localUpAxis = Vector3.up`，`localDischargeAxis = Vector3.right`（`+X`），`localTailgateLip` 指向右侧门唇口，铰链绕 `Z` 轴倾翻——`EarthworksHaulBedAgent` 与 `EarthworksHaulBedVisual` 会自动沿 `+X` 滑落卸土并保证外法线与质量守恒！
- **单机卸料摩擦角**：在根节点 `MachineryEarthworksRigBinder.dumpBedSlidingAngleDeg` 调整开始滑落倾角（默认 `20°`）。

---

## 配方 4：超大 Unity Terrain 无缝嵌入高精可挖掘工地

> [!WARNING]
> **切勿对大型原生 Unity `Terrain` 开启直接高频挖掘！** Unity C++ 底层 `TerrainData.SyncHeightmap()` 每帧重建整块 PhysX HeightField 必然导致帧率骤降。请严格采用下述混合架构。

### 1. 一键搭建步骤（30 秒完成）
1. **外围大地形（零卡顿车轮松土交互）**：在原有 `Terrain` 上挂载 `TerrainSoilSurface` + `SoilVehicleSurface`，保持默认的 `allowEarthworksExcavation = false`，并将 **`wheelPhysicsOnly = true`**（零 `SetHeights`/`SyncHeightmap` 卡顿，同时完整保留车轮抓地、滚阻与泥泞阻力）。
2. **嵌入高精多地层可挖掘工地**：选中该 `Terrain`，点击菜单 **`Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain`**。
3. 将新生成的 `TerrainExcavationPatch` 移动到工地位置，在 Inspector 设置 `patchSize`（如 `20m × 28m`）、分辨率（如 `161 × 225`，约 `0.125 m/格`），点击 **`Bake Patch Mesh & Sync To Terrain`** 烘焙分块网格资产并自动采样该区域真实 Terrain 起伏。
4. （推荐）在同一物体上添加 `SoilLayeredSurface` 并指定 `SoilStratigraphyProfile`（如表土 0.35m + 红黏土 0.60m + 基岩），再加挂 `SoilVehicleSurface`。
5. **自动打洞与无损还原**：进入 Play Mode 时 `TerrainExcavationPatch` 自动克隆 `TerrainData` 并调用 `SetHoles` 精准打洞且支持多工地共存；退出 Play Mode 自动 100% 无损恢复原 `TerrainData` 资产（`residualHoles = 0`）。

---

## 配方 5：自定义轮式车、重卡挂车、支腿吊车与两栖涉水

1. **普通轮式车 / 6×6 重卡**：根节点挂 `Rigidbody` + `LandVehicleController` + `EngineModule` + `TransmissionModule` + `VehicleElectronicAssists`；每轮子节点挂 `VehicleWheelUnit`；在 Inspector 点击 **`Auto-Tune Wheel Suspensions`** 即可开跑。
2. **重卡 + 挂车**：挂车设置 `LandVehicleController.IsDrivable = false`、`IsTowableTrailer = true`；牵引车挂 `TrailerHitchSubsystem` 并设置挂钩局部坐标，按 **`U`** 或调用 `ToggleAttachNearestTrailer()` 挂摘。
3. **普通车涉水（加装 `water` + Dist `landcraft.water`）**：挂 `VehicleWaterFordingCoupler`，设置进气口 `AirIntakeLocalPos`，淹没自动触发 `EngineModule.OnEngineHydroLocked`。
4. **水陆两栖全物理升级（加装 `watercraft` + Dist `landcraft.watercraft`）**：同车挂载 `LandVehicleController` + `WatercraftHull` + `WaterjetThruster` + `AmphibiousLandWaterBridge`（或用菜单 `Tools > HydroCraft Landcraft > Upgrade Coastal Amphibious Vehicles`）。

---

## 配方 6：自定义海域、船舶、进水潜艇与海上 AHC 浮吊

1. **搭建海域**：点击 **`Tools > HydroCraft Water > Setup Validator`** 一键修复 URP `DepthTexture` / `OpaqueTexture` / `WaterUnderwaterRendererFeature`；创建空物体挂 `WaterBody` 并指定 `WaterProfile`；若有地形，打开 **`Tools > HydroCraft Water > Seabed Heightmap Baker`** 烘焙海底高度图。
2. **装配船舶**：船体挂 `Rigidbody` + `WatercraftHull`（指定 80–400 面封闭 `BuoyancyMesh`，点 **`Auto-Calibrate Mass for Draft`** 自动标定吃水质量）+ `WatercraftController` + `WatercraftWaterCoupler`，船尾子节点挂 `PropellerThruster` / `WaterjetThruster` / `RudderSurface`。
3. **开放甲板干舱与越浪进水**：船舱内部子物体挂 `WaterHullMask`（`DepthOvertopping` 模式），船体加挂 `WatercraftFloodingSystem` + `BilgeWaterRenderer`。
4. **海上浮吊 AHC 波浪补偿**：在船体上挂 `MachineryRig` + `PhysicalWinchHoist` + `WatercraftMachineryBridge`（Dist 需装 `com.hydrocraft.machinery.watercraft`），开启 `toggleActiveHeaveComp` 即可自动抵消海浪升沉。

---

## 配方 7：业务层深度集成（外设 / AI / 遥测 / 联机代理）

HydroCraft 全部载具与机械系统严格遵循 **输入解耦 + 中间件拦截 + 遥测只读输出**：

### 1. 彻底替换键盘输入（对接方向盘 / 双摇杆 / CAN 总线 / AI）

```csharp
using HydroCraft.Landcraft;
using HydroCraft.Machinery;
using UnityEngine;

public sealed class HardwareBusBridge : MonoBehaviour, IVehicleInput, IMachineryInput
{
    public LandVehicleController vehicle;
    public MachineryRig rig;

    private void Awake()
    {
        vehicle.AutoAddDefaultKeyboardInput = false;
        vehicle.SetCustomInputProvider(this);

        rig.AutoAddKeyboardInput = false;
        rig.InputProvider = this;
    }

    public VehicleControlInput SampleInput(LandVehicleController ctrl, float dt)
    {
        var cmd = VehicleControlInput.Zero;
        // 示例：接入双操纵杆直控左右履带
        cmd.useIndependentTracks = true;
        cmd.leftTrack = ReadHardwareAxis("StickLeftY");
        cmd.rightTrack = ReadHardwareAxis("StickRightY");
        return cmd;
    }

    public MachineryControlInput SampleInput(MachineryRig targetRig, float dt)
    {
        var cmd = MachineryControlInput.Zero;
        cmd.SetChannel(HydraulicChannelIds.PrimaryBoom, ReadHardwareAxis("BoomLever"));
        cmd.SetChannel(HydraulicChannelIds.ToolTilt, ReadHardwareAxis("BucketLever"));
        return cmd;
    }

    private float ReadHardwareAxis(string id) => 0f; // 替换为真实硬件总线/AI读取
}
```

### 2. 中间件拦截（钥匙门断电 / 教员接管 / 限速 / 故障注入）
- 陆地载具实现 `IVehicleControlModifier`、工程机械实现 `IMachineryControlModifier`、船舶实现 `IWatercraftControlModifier`，挂载到同物体即可按 `ModifierPriority` 自动生效，无需改控制器代码。

### 3. 读取 6-DOF 平台遥测 & 质量守恒审计

```csharp
// 6-DOF 动感平台与仪表数据
VehicleTelemetry vt = vehicle.Telemetry;           // vt.localGForce, vt.speedKmh, vt.pitchDeg, vt.rollDeg, vt.steeringSelfAlignTorqueNm
MachineryTelemetry mt = rig.Telemetry;             // mt.systemPressureBar, mt.lmiTippingPercent, mt.earthworksPayloadMassKg

// 土方质量守恒审计（教学考核 / 挖方计量）
var audit = EarthworksWorldCoordinator.Instance.AuditWorldMass();
Debug.Log($"装斗:{audit.inBucketsMassKg:F0}kg | 装车:{audit.inHaulBedsMassKg:F0}kg | 误差:{audit.conservationErrorKg:F4}kg");
```

### 4. 多机联机 / 双主机视觉代理
将远端同步车辆设置为 `vehicle.RemoteVisualProxyMode = true`，在网络收包后调用 `vehicle.ApplyRemoteState(...)`，即可零物理冲突地驱动远端车体位姿、车轮旋转、转向与悬架压缩。
