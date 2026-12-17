# 液压多刚体装配、多连杆、多节伸缩缸与驾驶室指南

本文面向将外部美术 FBX 工程机械接入 `com.hydrocraft.machinery` 的开发者，详解 4 个最核心的装配模块。

---

## 一、物理关节与 `HydraulicCylinderActuator` 装配规范

1. **多刚体铰链结构**：每个可动节（上车转台、大臂、斗杆、挖斗、推土推臂、推土铲、自卸车厢）挂独立 `Rigidbody` 与 `ConfigurableJoint`（连接到父节刚体），将除目标自由度外的所有线性/旋转运动锁定。
2. **忽略相邻节自碰撞**：使用 `Physics.IgnoreCollision` 或 `MachineryProceduralFactory.IgnoreHierarchyCollisions` 防止同机相邻刚体内部互撞。
3. **挂载 `HydraulicCylinderActuator`**：
   - 指定 `ChannelId`（如 `HydraulicChannelIds.PrimaryBoom`）；
   - 设置 `AxisMode`（如绕局部 X 轴俯仰选 `RevoluteLocalX`；直推伸缩选 `PrismaticLocalZ`）；
   - 配置 `MinLimit` / `MaxLimit` / `InitialPosition`（可先在 Scene 摆好初始姿态再点 `BakeInitialPose`）；
   - **真实几何力臂（推荐）**：把油缸上下销轴 Transform 赋给 `leverGeometryPinA` / `leverGeometryPinB`，系统会实时按垂距计算变力臂力矩而非固定标称力臂。

---

## 二、多连杆防穿模求解（`MechanicalLinkageSolver`）

当推土机推臂斜撑、装载机 Z 型反转机构或挖机多连杆需要随物理主节精确同步、零穿模时，挂载 **`MechanicalLinkageSolver`**（`DefaultExecutionOrder(-20)`，保证在渲染前先解算连杆、再刷新所有油缸）：

| `LinkageTopologyMode` | 适用机械结构 | 关键配置 |
| :--- | :--- | :--- |
| **`Parallelogram4Bar`** | 平行四边形双杆举升（推土机/平地机/叉车防倾连杆） | 指定 `drivenArm` 与 `followerArms[]`，自动保持平行姿态 |
| **`PlanarFourBar`** | 平面闭环四杆机构（推土机斜撑摇臂、挖机 H 摇杆 + 狗骨） | 指定 `inputPinB`、`groundPivotD`、`followerBar`、`couplerBar`、`solvedKnuckleC` |
| **`TwoBarDyad`** | 二杆铰接点求解（双连杆交点驱动） | 同上，自动解算双圆交点 |
| **`AngularRatioMirror`** | 按比例镜像转动的连杆/副摇臂 | 设置 `ratio` 与 `planeAxis` |
| **`LinearRatioFollow`** | 随动线性平移机构（同步伸缩滑块） | 设置 `ratio` 与运动轴 |

**三步标定工作流**：
1. 在 Edit Mode 将美术模型保持在出厂原始无穿模姿态；
2. 填入各 `MechanicalLinkageStage` 的节点引用并把需要连动的 `VisualHydraulicCylinderLink` 放入 `postSolveCylinders`；
3. 点击 Inspector 的 **`Capture Rest Poses & Measure Lengths`** 自动记录初始姿态偏移并实测杆长与当前弯曲分支（`invertBranch`），无需手算长度！

---

## 三、单级与多节伸缩视觉油缸（0mm 防穿模）

- **单级油缸（`VisualHydraulicCylinderLink`）**：分别指定缸底销 `baseAnchor`、活塞杆销 `rodAnchor`、缸筒网格 `barrelTransform` 与活塞杆网格 `pistonRodTransform`，按美术网格朝向选择 `barrelAimAxis` / `rodAimAxis`（6 轴任选）。
- **多节前顶油缸（`VisualTelescopicCylinderLink`，自卸车必备）**：
  - 将外筒及所有内级柱塞按**从外到内（第 0 节外筒 → 第 N 节顶柱）**的顺序拖入 `stageTransforms[]`；
  - 设置单节参考长度 `stageLengthMeters` 与瞄准轴 `aimAxis`；
  - 货箱从 `0°` 举升至 `50°` 时，各节按伸缩行程自动均分并平滑逐级滑出，全程 0mm 穿模。

---

## 四、驾驶室操作杆与仪表盘联动（`MachineryCabLeverDriver`）

挂在驾驶室节点并关联 `MachineryRig`，无需写代码即可驱动所有室内可动件：
- **单轴操纵杆**（如推土铲升降、松土器手柄）：调用 `AddLeverBinding` 或在 Inspector 添加 `MachineryLeverBinding`，设 `primaryMode = OperatorCommand`、`primaryChannelId = "primary_boom"`、`primaryRange = 16°`。
- **双轴 ISO/SAE 先导摇杆**（如挖掘机左右十字手柄）：配置 `primaryChannelId`（前后推拉）+ `secondaryMode = OperatorCommand` + `secondaryChannelId`（左右掰动）。
- **仪表盘指针**：将 `primaryMode` 设为 `SystemPressureNormalized`（油压表）或 `LmiTippingNormalized`（力矩安全表）。
- 在 Inspector 点击 **`Capture Rest Poses`** 后可直接拖动预览滑条验证旋转轴与正反方向。
