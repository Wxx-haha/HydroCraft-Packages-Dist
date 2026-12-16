# HydroCraft Landcraft (`com.hydrocraft.landcraft`) 使用手册

可选的真实车辙、雪/沙/泥变形网格与 Unity Terrain 支持已接入：[HydroCraft Soil 使用说明](../com.hydrocraft.soil/README.md)。演示场景为 `Assets/Scenes/SoilDeformationShowcase.unity`，在编辑器预先搭建并保存。

面向 **Unity 6 + URP 17** 的独立、零强制依赖陆上载具动力学插件（轮式 / 多轴重卡 / 履带车 / 摩托车 / 工程吊车与支腿 / 铰接挂车 / 越野绞盘），并支持条件编译可选接入 `com.hydrocraft.water` 与 `com.hydrocraft.watercraft`。

---

## 一、快速体验与试车场操作

1. 菜单提供两套一键示例场景：
   - **综合试车场**：**`Tools > HydroCraft Landcraft > Create Proving Ground Demo Scene`**（`Assets/Scenes/LandVehicleProvingGround.unity`，含沥青/冰面/泥潭/沙地/陡坡/炮弹坑/阶梯）
   - **Unity Terrain 野外地形示例**：**`Tools > HydroCraft Landcraft > Create Terrain Off-Road Demo Scene`**（`Assets/Scenes/LandVehicleTerrainDemo.unity`，512×512m 真实 `Terrain` 含 6 层自动识别地貌贴图：`Grass / Gravel / Mud / Sand / Rock / Snow`，零额外配置自动切换抓地力、沉陷阻力与扬尘特效）
2. 进入 Play Mode 后，默认按键操作：
   - **`1` ~ `6`**：切换 6 类原型载具（1: 4×4 SUV，2: 6×6 重卡+挂车，3: 后驱纯电轿车，4: 12 轮履带车，5: 两轮摩托车，6: 6×6 工程吊车+4支腿）
   - **`W / S`（或 ↑ / ↓）**：加速 / 刹车与倒车
   - **`A / D`（或 ← / →）**：阿克曼转向（履带车静止时按 A/D 原地中心转向；摩托车高速转向自动向心压弯）
   - **`Space`**：手刹（仅锁止后轴，高速转弯轻点即可触发后轮甩尾漂移）
   - **`I`（或 HUD 点火按钮）**：拟真点火启停状态机（燃油机 `Off → Cranking 起动机盘车 0.8s → 点火轰鸣回落怠速 → Running`；纯电车瞬间就绪）
   - **自动挡 `P/R/N/D/L` 与怠速蠕行**：HUD 可一键切换 `P/R/N/D/L` 挡位并开关 **`Creep`**（松刹车自动 6~7 km/h 怠速蠕行；挂 `P` 挡驻车棘爪锁止、挂 `N` 挡空挡可空踩油门轰油）
   - **手动挡自由直选挡位**：HUD 切到 **`Trans: MT`** 后可直接点击 **`[R] [N] [1] [2] [3] [4] [5] [6]`** 任意跳挡，或通过 `VehicleControlInput.hasDirectGearRequest / directGear`（或 `transmission.ShiftToGear(gear)`）对接实体 H 型换挡器；`Q / E` 支持顺序升降挡
   - **`K`**：切换分动箱 `2H / 4H / 4L`（`4L` 低速四驱扭矩放大 2.55×，适合陡坡/泥潭脱困）
   - **`L`**：开关机械差速锁（单侧悬空/打滑时把扭矩 100% 导给接地轮）
   - **`U`**：重卡挂接 / 摘挂附近挂车（`IsTowableTrailer == true`）
   - **`Z / X`**：收紧 / 放出越野绞盘钢缆（可在 HUD 一键锚定前方或用 API 挂接目标）
   - **`O`**：工程吊车展开 / 收起 4 支液压支腿（先水平外伸、后垂直顶升锁止底盘）
   - **`J / ;`、`T / G`、`Y / H`、`N / M`**：工程吊车回转、大臂俯仰、伸缩臂伸出/缩回、吊钩钢缆升降
   - **`F` / `B` / `V`**：前大灯 / 应急爆闪灯 / 驾驶舱与第三人称视角切换
   - **漂移技巧**：高速入弯时轻点 **`Space` 手刹**即可甩尾起漂；也可点击 HUD 的 **`Drift Mode`** 关闭 TCS/ESC，用后驱油门持续动力漂移。

---

## 二、如何用自己的 3D 车辆模型装配载具

### 2.1 标准轮式车（轿车 / SUV / 6×6 / 8×8 重卡）
1. 在车辆根节点挂载：`Rigidbody`（填真实整备质量 kg） + `LandVehicleController` + `BoxCollider`（车身碰撞体，底面高于轮胎接地点）。
2. 为每个车轮在悬架上支点位置创建空子节点（如 `Wheel_FL / FR / RL / RR`），挂载 **`VehicleWheelUnit`**，填入 `WheelRadius`、`WheelWidth`、`SuspensionRestLength`、`TirePreset`，并把车轮 3D 网格拖给 `VisualWheelTransform`（后轮勾选 `HasHandbrake = true`，前转向轮取消勾选）。
3. 在 `LandVehicleController.Axles` 中按轴配对左右 `VehicleWheelUnit`，勾选每轴的 `isDriven` / `isSteerable` 与 `maxSteerAngleDeg`。
4. 在根节点按需挂载动力与辅助模块：
   - `EngineModule`（切换 `InternalCombustion` 燃油机或 `ElectricMotor` 纯电驱）
   - `TransmissionModule`（`Automatic` / `Manual` / `Sequential` / `ElectricSingleSpeed`）
   - `VehicleElectronicAssists`（ABS / TCS / ESC / HillHold / Retarder）
   - `VehicleAerodynamics`（勾选 `AutoEstimateAreasFromBounds` 或在 Inspector 点 **`Auto-Calc Aero Areas`** 自动按碰撞体计算迎风/侧风面积）
   - `VehicleSurfaceVfx`（胎痕与扬尘/泥浆/烟雾）与 `VehicleLightController`（灯光组）
5. 在 `LandVehicleController` Inspector 点击 **`Auto-Tune Wheel Suspensions`** 自动按车重标定弹簧刚度与压缩/回弹阻尼，再点 **`Refresh Modules`** 即可驾驶。

### 2.2 扩展特种载具（纯组件组合，零硬编码枚举）
- **履带车**：每侧创建 4–8 个 `VehicleWheelUnit` 负重轮（`TirePreset = SteelTrack`），在根节点加挂 `TrackedChassisModule` 与左右 **`ProceduralTrackBelt`**（56 节带防滑齿、外侧履带销耳与内侧导向齿的独立铰接钢履带，配合 12 齿主动轮、诱导轮与托带轮，实时贴合每个负重轮上下跳动并带顶部悬垂弧度）。
- **两轮摩托车**：配置前后单轮轴（`rightWheel = null`），加挂 `MotorcycleBalanceModule` 并绑定前叉转向节点 `VisualForkPivot`。
- **工程吊车与支腿**：加挂 `OutriggerStabilizerSubsystem`（配置各支腿外伸梁与顶升缸 Transform）与 `ArticulatedCraneArmSubsystem`（绑定回转台/大臂/伸缩节/吊钩尖端 Transform）。
- **挂车与牵引车**：挂车将 `LandVehicleController.IsDrivable = false`、`IsTowableTrailer = true`；牵引车加挂 `TrailerHitchSubsystem` 设置牵引钩局部坐标即可。
- **越野绞盘**：加挂 `VehicleWinchSubsystem`，通过 `AttachToWorldPoint` / `AttachToTransform` 挂接锚点，`AdjustCableLength` 或 `winchAxis` 收放缆。

---

## 三、地表材质、可选水域涉水与水陆两栖桥接

- **地表材质识别**：给道路/泥潭/沙地/冰面/坡道碰撞体挂载 **`VehicleSurfaceOverride`** 即可指定 `SurfaceMaterialType`（若使用 Unity `Terrain`，自动读取落点主 Splatmap 贴图层名关键词）。
- **普通车涉水（`com.hydrocraft.water` 共存时自动启用）**：挂载 **`VehicleWaterFordingCoupler`**，自动采样轮下水深、发射涉水涟漪、施加涉水阻力，并在进气喉 `AirIntakeLocalPos` 淹没时触发 `EngineModule.OnEngineHydroLocked` 进水熄火事件。
- **水陆两栖全物理升级（`com.hydrocraft.watercraft` 共存时自动启用）**：同物体挂载 `LandVehicleController` + `WatercraftHull` + 水上推进器 + **`AmphibiousLandWaterBridge`**（或直接运行菜单 **`Tools > HydroCraft Landcraft > Upgrade Coastal Amphibious Vehicles`** 一键升级旧两栖车）。

---

## 四、业务层对接接口（完全解耦）

- **自定义输入（方向盘外设 / AI）**：实现 `IVehicleInput` 或调用 `controller.InjectControlInput(in cmd)`。
- **业务中间件（点火钥匙门 / 故障注入 / 限速 / 教员接管）**：实现 `IVehicleControlModifier` 挂在车上，`LandVehicleController` 自动按 `ModifierPriority` 拦截处理。
- **6-DOF 运动平台 / 方向盘力反馈 / 考核评分**：每帧读取 `controller.Telemetry`（含三轴局部 G 值 `localGForce`、俯仰/横滚/航向与角速度、方向盘自回正力矩 `steeringSelfAlignTorqueNm`、逐轮载荷/滑移/地表），订阅 `controller.OnVehicleCollision` 获取碰撞分区与冲量。
- **双主机视觉代理**：设置 `controller.RemoteVisualProxyMode = true`，每帧调用 `controller.ApplyRemoteState(...)` 驱动远端车辆位姿、车轮旋转、转向与悬架压缩。
- **自检菜单**：`Tools > HydroCraft Landcraft > Advanced > Run All Self-Diagnostics (29 Tests)` 与 `Run Water & Amphibious Bridge Diagnostics (2 Tests)`。
