# 自定义车辆、FBX 铰接履带、双履带独控与驾驶室装配指南

---

## 一、自定义 FBX 铰接履带装配（`ArticulatedMeshTrackBelt`）

拿到美术已建模的履带板（如 36–64 节独立履带块）与驱动轮/引导轮/支重轮/托带轮后，只需 4 步即可让履带沿闭环精确滚动并随悬架跳动：

1. 在左侧/右侧履带父节点挂载 **`ArticulatedMeshTrackBelt`**，关联车辆的 `TrackedChassisModule` 并设置 `TrackSide = Left / Right`。
2. 填入 `LinksContainer`（履带板统一父节点）或手动数组 `ExplicitLinks`：
   - 若履带板在 Hierarchy 中不是严格按闭环相邻顺序排列，将 **`OrderingMode = TrackLinkOrderingMode.AutoNearestNeighborLoop`**（自动按空间最近邻重建平滑闭环）；
   - 设置 **`DirectionMode = TrackDirectionMode.AutoDetect`**（自动依据车辆前向判断正反滚动方向；若仍反向可显式切 `Reverse`）。
3. 将驱动轮、引导轮、托带轮和支重轮填入 `Wheels[]`（`TrackWheelVisual`），点击 Inspector 的 **`Auto-Estimate Wheel Radii`** 自动按网格包围盒估算全部车轮半径，保证线速度与转速 1:1 匹配不打滑！
4. 如需履带底边随地面起伏实时贴合支重轮上下跳动，勾选 **`ConformBottomRunToRoadwheels = true`** 并把该侧物理 `VehicleWheelUnit[]` 拖入 `RoadWheels`。

---

## 二、双履带独立控制与现代单边自动锁止

`TrackedChassisModule` 原生支持两种工业操纵模式，可在运行时按 **`Tab`** 或点击 `VehicleTelemetryHUD` 按钮实时切换：

1. **`TrackedControlMode.DriveAndSteer`（传统 WASD 差速模式）**：`W/S` 前进倒车、`A/D` 差速转向（静止按 `A/D` 原地双履带反向中心转向）。
2. **`TrackedControlMode.IndependentDualTrack`（双履带独立操纵模式）**：
   - 默认键位：`W / S` 控制左履带，`E / D`（或 `↑ / ↓`）控制右履带；
   - **单边自动锁止（`LockIdleTrackOnSingleSideDrive = true`）**：当仅推单侧履带而另一侧归零时，现代静液压马达自动抱死空闲侧履带（`IsLeftTrackLocked` / `IsRightTrackLocked` 置 `true`），且视觉履带零蠕动完全冻结，实现干脆精准的单边原地枢轴转向；
   - **中位驻车保持（`HoldTracksWhenNeutral = true`）**：双杆同时回中后自动保持坡道防溜车。

---

## 三、驾驶室操纵件与仪表盘联动（`VehicleCockpitControlDriver`）

挂在驾驶室节点，关联 `LandVehicleController`（与可选 `TrackedChassisModule`），添加 `VehicleCockpitBinding` 即可零代码驱动：
- **方向盘**：`primarySignal = VehicleControlSignal.Steer`, `primaryAxis = LocalZ`, `primaryRange = 450°`
- **油门/刹车踏板**：`Throttle` / `Brake`, `LocalX`, `primaryRange = 18°`
- **左/右履带双操纵杆**：分别绑定 **`LeftTrackCommand`** 与 **`RightTrackCommand`**（支持 `WASD` 与双履带模式双态实时反馈）
- **车速/转速指针**：绑定 `VehicleSpeedNormalized`（参考 `referenceMaxSpeedKmh`）与 `EngineRpmNormalized`

在 Inspector 中点击 **`Capture Rest Poses`** 后可直接拖动预览条检查旋转方向与极限行程。
