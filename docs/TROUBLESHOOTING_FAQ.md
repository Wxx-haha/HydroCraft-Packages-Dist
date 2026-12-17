# 常见问题与故障排查手册（Troubleshooting & FAQ）

---

## 一、安装与闭源 Dist 分发相关

### Q1：安装了闭源 Dist 仓库的 `earthworks` 和 `machinery`，但挖掘机/推土机完全挖不动土？
**原因**：闭源 Dist 模式下不支持 `.asmdef` 条件编译自动激活桥接，必须显式安装桥接包！
**解决**：
1. 在 `Packages/manifest.json` 补充 `com.hydrocraft.earthworks.machinery`、`com.hydrocraft.machinery.landcraft` 与 `com.hydrocraft.soil.landcraft`；
2. 确保场景中存在一个挂载了 `EarthworksWorldCoordinator` 与 **`MachineryEarthworksBridge`** 的物体（缺一不可）。

### Q2：用 Package Manager GUI 通过 Git URL 逐个安装 `watercraft` 或 `earthworks` 时报找不到依赖包？
**原因**：Unity UPM 规范不支持在子包的 `package.json` 里写 Git URL 自动传递拉取非官方包。
**解决**：
- 方式 A（推荐）：直接将所有需要的包一次性写入 `Packages/manifest.json` 的 `"dependencies"` 中，保存后切回 Unity 原子解析；
- 方式 B：按顺序先装 `com.hydrocraft.water` 再装 `com.hydrocraft.watercraft`；先装 `com.hydrocraft.soil` 再装 `com.hydrocraft.earthworks`；先装核心包再装桥接包。

### Q3：国内拉取 GitHub 仓库超时或私有仓库认证失败？
**解决**：
- 闭源 Dist 包请优先使用 Gitee 国内镜像：`https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/<包名>#v1.2.2`；
- 私有仓库拉取前先在终端运行 `git ls-remote <仓库URL>` 完成 Git Credential Manager 登录缓存，并用 `$env:GIT_TERMINAL_PROMPT="0"; git ls-remote <仓库URL>` 确认无交互模式下可通畅拉取。

---

## 二、地形与土方作业相关

### Q4：在原生 Unity `Terrain` 上推土/挖土直接掉到 10 帧以下？
**原因**：原生 `TerrainData.SyncHeightmap()` 每次修改都会让 PhysX 在主线程重新烘焙整张高度图碰撞体，这是 Unity 引擎硬瓶颈。
**解决**：使用 **`TerrainExcavationPatch` 混合架构**（详见 [配方 4](SCENARIO_RECIPES.md#配方-4超大-unity-terrain-无缝嵌入高精可挖掘工地) 与 [Terrain 与多地层指南](../packages/com.hydrocraft.soil/Documentation~/Terrain_And_Stratigraphy_Guide.md)）：
- 外围大地形保留 `TerrainSoilSurface` 并设 `wheelPhysicsOnly = true`、`allowEarthworksExcavation = false`；
- 工地核心区域通过 `Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain` 嵌入分块 `MeshSoilSurface` 并在 Play Mode 自动 `SetHoles` 打洞。

### Q5：导入的 FBX 推土铲/挖斗/自卸车厢本地轴不是标准的 `+Z` 朝前 / `+Y` 朝上，土堆或土浪方向歪了怎么办？
**原因**：旧版或未指定局部轴时默认假定 `+X` 为宽、`+Y` 为上、`+Z` 为前。
**解决**：自 `v1.2.0` 起全部工具与视觉已支持任意 24 种 3D 正交局部朝向：
- **推土铲**：在 `DozerBladeTool` 设置 `localWidthAxis`、`localAttackAxis`、`localUpAxis`；
- **挖斗**：在 `ExcavatorBucketTool` 设置 `localWidthAxis`、`localAttackAxis`、`localOpeningAxis`；
- **自卸货箱（支持左右侧翻）**：在 `DumpBedTool` 设置 `localUpAxis` 与 `localDischargeAxis`（例如右侧翻设 `Vector3.right`）。

### Q6：挖掘机装满土后，原有静态占位土块和新的动态 15×15 土堆重叠穿模？
**解决**：把美术模型原有的静态土块 Transform 拖到 `ExcavatorBucketTool`（或 `BulkMaterialReceiver`）的 **`fillVisualTransform`** 字段中，`MachineryEarthworksBridge` 绑定时会自动隐藏该占位网格（不再依赖任何固定子节点名称）。

### Q7：推土机/挖掘机在软土里一停下来就卡死开不动？
**原因**：车辆自重较大或土壤承载模量过低时深陷软土，滚阻与黏滞阻力超过低挡驱动力。
**解决**：
- 确认 `SoilMaterialProfile.frictionModulus` 与 `softLayerDepth` 符合目标设备吨位（20 吨重型履带建议 `frictionModulus >= 900`、`viscousDrag <= 0.45`）；
- 检查 `LandVehicleController` 履带轮 `TirePreset = SteelTrack` 且 `TrackedChassisModule` 已挂载；
- 若使用 `TerrainSoilSurface` 外围行驶，开启 `wheelPhysicsOnly = true` 可避免静止沉陷锁死。

### Q8：退出 Play Mode 后会永久破坏我的 `TerrainData` 资产吗？
**不会**。`TerrainSoilSurface` 与 `TerrainExcavationPatch` 均在运行时克隆独立的 `WorkingData`（引用计数共享，支持同一地形多个工地共存），`OnDisable` / 退出 Play Mode 时自动 100% 恢复原始 `TerrainData` 与 `TerrainCollider` 引用，不污染磁盘资产。

### Q9：如何用 1–5 吨微型挖掘机触发 HUD 的 `[支撑抬升]` 反馈？
自 `v1.2.0` 起，`EarthworksTelemetryHUD` 已弃用绝对力（`42 kN`）判定，改为按整机总重归一化比例 **`carrierSupportWeightRatio > 0.24f`** 自动适配从 1 吨微挖到 400 吨矿用设备的全吨位区间。

---

## 三、载具与机械装配相关

### Q10：自定义 FBX 履带（`ArticulatedMeshTrackBelt`）运行方向反了或链节顺序错乱？
**解决**：
- 链节在 Hierarchy 中未按闭环顺序排列时，将 `OrderingMode` 设为 `TrackLinkOrderingMode.AutoNearestNeighborLoop`；
- 履带滚动方向与车体前进方向相反时，切换 `DirectionMode = TrackDirectionMode.Reverse`（默认 `AutoDetect`）；
- 在 `ArticulatedMeshTrackBelt` Inspector 点击 **`Rebuild Loop Cache`** 可在 Edit Mode 实时预览链节拓扑。

### Q11：多连杆机械臂或自卸车多节举升油缸在极限角度穿模？
**解决**：
- 推土铲多连杆/摇臂：使用 `MechanicalLinkageSolver`（`DefaultExecutionOrder(-20)`），并在 Edit Mode 点击 Inspector 的一键标定按钮自动测量 4 杆长度与当前分支；
- 自卸车多节前顶油缸：使用 **`VisualTelescopicCylinderLink`** 按顺序填入外筒与各节内柱塞 Transform 及行程，替代单节 `VisualHydraulicCylinderLink`。

### Q12：多个载具/机械同场景时，键盘同时控制了好几台车？
**解决**：使用 `LandVehicleController.SetActivePlayerVehicle(target)` 与 `MachineryRig.SetActiveRig(targetRig)` 切换当前激活设备；如需代码/AI/外设独立接管，务必设 `vehicle.AutoAddDefaultKeyboardInput = false` 与 `rig.AutoAddKeyboardInput = false` 并通过 `InjectControlInput` 驱动。

---

## 四、水体与 URP 渲染相关

### Q13：水面折射发黑、水下后处理无效果或看不到岸线泡沫？
**解决**：打开菜单 **`Tools > HydroCraft Water > Setup Validator`**，对检测到的缺失项（URP Asset `Depth Texture`、`Opaque Texture` 或 Renderer 上的 `WaterUnderwaterRendererFeature`）直接点击 **`Fix Now`** 一键修复。

### Q14：船体内部进水视觉穿帮（开放式甲板被海面贯穿）？
**解决**：在船舱内部放置与船体内部轮廓匹配的子网格，挂载 **`WaterHullMask`**（默认 `DepthOvertopping` 模式：浪低于船舷时完全干舱，风暴巨浪超过船舷时逐像素自然越浪）。

### Q15：为什么在闭源 Dist 模式下自定义脚本不能反射访问插件的 `private` 成员？
**原因**：闭源 Dist 包经过 Obfuscar IL 混淆，所有非公开实现细节已重命名保护；而全部 `public` API、`[SerializeField]` 字段、Unity 生命周期回调及 Burst 结构体均受严格白名单保护。请始终基于 [全套件公开 API 总目录](API_CATALOG.md) 中的公开接口进行开发。
