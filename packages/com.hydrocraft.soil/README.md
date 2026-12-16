# HydroCraft 可形变土壤

Unity 6000.0.48f1 / URP 17。新增独立包 `com.hydrocraft.soil`，以可选桥接程序集接入现有的 Landcraft、Machinery、Water 和 Watercraft。

## 直接体验

打开 **`Assets/Scenes/SoilDeformationShowcase.unity`**，点击 Play，再点击左侧 **自动行驶全部场地**。当前场景有八个场地；左侧面板可滚动。

场景、车辆、地面网格、TerrainData、材质和初始高度数据都已在编辑器中创建并保存。**没有运行时场景生成器**。运行时只复制可变数据、计算物理并更新已有网格及碰撞体。

| 场地 | 后端 | 车辆 | 路面 |
|---|---|---|---|
| 1 / 4 | Mesh / Unity Terrain | 4×4 SUV | 起伏雪坡 |
| 2 / 5 | Mesh / Unity Terrain | 履带车 | 沙丘、横坡 |
| 3 / 6 | Mesh / Unity Terrain | 4×4 SUV | 起伏泥路、浅积水 |
| 7 / 8 | Mesh / Unity Terrain | 4×4 SUV | 起伏草地、可剪切破坏的草皮 |

- **过水坑 · Mesh 网格 / Unity Terrain**：将对应车辆和地面重置到入口，由实际车辆动力驶入、压过软泥坑底并驶出。可勾选“在水坑中停车观察”，取消后继续；面板显示浸水车轮数与深度。
- **W/S**：油门、制动与倒车；**A/D**：转向；**Space**：手刹；**I**：点火。
- 场地按钮：切换车辆。右键拖动、滚轮：观察车辙。自动演示时先点“停止自动演示”再手动驾驶。
- 默认只推进当前车辆的物理，其他车辆与履带保持显示，切换时恢复；面板顶部显示帧率和帧耗时。“自动行驶全部场地”仍会启用全部车辆，开销更高。需要后台车辆继续活动时，可启用演示控制器的 `simulateInactiveVehicles`。
- **原地刨土试验（当前车辆）**：固定车身水平位置，允许重力使车身下沉；由真实发动机和轮胎解算驱动车轮空转。试验临时关闭 TCS，结束后恢复约束和 TCS。可切换正反转，观察堆土方向变化。该固定仅用于演示；正常驾驶遇到陷车或障碍时也使用同一剪切挖土算法。
- **重置全部车辙和车辆**：恢复初始坡面和车辆位置。
- 自动演示按真实车辆动力行驶约 22 米后停车。雪/泥 SUV 预设为低速四驱并关闭 TCS；演示参数调整了承载力与有效抓地，便于完成路线，同时保留深软土层与原地刨土。降低承载力或抓地力可测试更容易陷车的地面。
- 切换或退出 Play Mode 不会永久改写原始地形。车辙默认仅在本次运行内保留。

再次生成完整场景：选择配置资产，在 Inspector 点击 **Build and Save Configured Showcase**。生成器使用新路径，不覆盖已有演示资源。旧的 `Create Snow Sand Mud Showcase` 菜单仍可用，现在默认包含草地。

## 增加草地、黏土或任意新场地

材质类型不限定在四种预设。`SoilKind` 只是预设/粒子效果分类，受压与剪切计算读取配置数值，不按枚举决定模型。

1. 在 Project 中复制一个 `SoilMaterialProfile` 资产，或选择 `Create > HydroCraft Soil > Material Profile`。修改 `displayName`，选择 `Custom`，调整参数与颜色。Custom 保留已配置数值。内置 Grass 按钮提供带草皮抗剪阈值的起点。
2. 自己的已有场地：把新资产赋给 `MeshSoilSurface` / `TerrainSoilSurface.materialProfile`。每个场地可引用不同资产；引用同一个资产的场地会共享参数。地表视觉材质/纹理可以保留原有美术资源。
3. 要生成完整演示场地：打开 `Assets/Scenes/SoilShowcaseAssets/ShowcaseConfiguration.asset`，在 `entries` 增加一项，拖入材质资产，选择 SUV/履带车、地形起伏、随机种子与积水，再点击 **Build and Save Configured Showcase**。每项生成一对 Mesh / Terrain，数量与名称由列表决定，不需要改代码。新场地的地面、凹槽和堆土颜色都从材质配置生成。

也可以通过 `Create > HydroCraft Soil > Showcase Configuration` 新建独立配置。所有场景对象与网格都在编辑模式生成并保存。

## 已实现的物理闭环

1. 现有 `VehicleWheelUnit` 进行碰撞查询。
2. `SoilVehicleSurface` 用当前 CPU 高度场修正接触点、法线和摩擦属性。已有地形沉陷不再叠加原插件的固定“视觉下沉”。
3. 车辆完成悬架、轮胎子步和载荷分配后，每轮每个物理步提交一次轮载及滑移。
4. 压力近似 `p = F / (b × l)`；Bekker 形式 `p = (kc/b + kφ) × z^n` 估计平衡沉陷。代码中的压力以 kPa、长度以米计。压实增加承载能力，湿度降低承载能力，滑移增大扰动。
5. 单独计算有符号滑动速度 `ω × radius − chassisContactSpeed`，积分轮胎滑过土体的距离。超过表层抗剪阈值后持续挖土，可继续低于受压平衡高度，直到软土层底部或堆土空间不足。低速数值抖动不会启动挖掘。
6. 压力排土分配到两侧，剪切排土主要分配到胎面运动方向一侧：正向空转向车后堆积，反转时方向相反。扫掠轮迹连接相邻物理步的位置。切土前检查堆土容量；没有足够空间时减小本次挖掘量，未接纳的排土不会凭空消失。另行记录可配置的体积压缩。
7. 新高度继续参与下一步车辆接触。车身和其他刚体通过更新后的真实 Collider 接触地面。草皮剪切破坏和翻出的新土会改变颜色；隆起有独立的松土颜色，使用同一套真实高度数据。

两个后端共用 `SoilHeightfield`，没有仅改变贴图、车辆仍然跑在平面上的情况。履带采用现有负重轮的分布载荷和较长接触区域，属于等效履带接触。

## 接入自己的场景

### 原生 Unity Terrain

1. 保留原来的 Terrain、TerrainCollider 和起伏高度图。
2. 添加 `TerrainSoilSurface`，指定 `SoilMaterialProfile`。
3. 在同一个物体添加 `SoilVehicleSurface`。使用 Landcraft 的 SUV、重卡、履带车、工程车或两栖车即可压出车辙，不需要修改车辆预制体。
4. 默认 `rutLayerIndex = -1`，保留原有贴图。需要压实/破土颜色时，添加专用 TerrainLayer 并填写索引；需要堆土颜色时，再添加一层并设置 `pileLayerIndex`。初始贴图权重会保留，重置时恢复。

URP Terrain 的漫反射纹理带 Alpha 时，Alpha 会用于光滑度。生成器已将 Alpha 写为配置中的 `smoothness`，避免普通土层被当作镜面；泥地仍保留低强度湿润光泽，积水由独立水面表现。

运行时克隆 TerrainData，局部调用 `SetHeightsDelayLOD`，再执行 `SyncHeightmap`。关闭组件或退出运行会恢复原始 Terrain/TerrainCollider 引用。

分辨率比总面积更重要：512 米宽的 257 高度图每格约 2 米，无法表现 28 厘米宽车轮。推荐细节场地采用 **约 0.05–0.15 米/格**，更大的世界需要另行做活动区域分页。

### 可形变 Mesh

1. 新建空物体，保持世界旋转为零、缩放为一；可以平移。
2. 添加 `MeshSoilSurface`，设置尺寸、分辨率、材质配置。
3. 可在 `sourceTerrain` 指定现有 TerrainData，将其起伏采样为细分网格；不指定时使用可调的示例丘陵。
4. 点击 Inspector 的 **Build and Bake Mesh Assets**，在编辑模式生成并保存分块 Mesh。
5. 添加 `SoilVehicleSurface`，保存场景。

未预构建的 Mesh 场地会在 Play Mode 给出明确错误，而不会临时生成场景。修改尺寸、分辨率或源高度图后，需要重新烘焙。

此后端使用规则高度网格，不是任意拓扑模型的通用软体解算器。洞穴、悬挑、车辆车身变形不在它的范围内。

### 材料参数

通过 `Create > HydroCraft Soil > Material Profile` 创建配置，在 Inspector 点击 **Apply Snow / Sand / Mud / Grass** 后调整，或从已有资产复制为 Custom。出厂配置可用于较软、容易陷车的材料；已保存的演示配置另行调整了雪和泥的承载系数。

最常用参数：`frictionModulus`（承载能力）、`softLayerDepth`（可变形层厚度）、`deformationSpeed`（沉陷速度）、`displacedFraction`（两侧排土比例）、`compactionHardening`（压实硬化）、`looseGrip`、`viscousDrag`。不要只改 `kind` 期待其他数值自动变化，应使用预设按钮。

原地刨土参数：`slipExcavationPerMeter`（每米胎面滑移的挖掘量）、`maxSlipDigSpeed`（最大下挖速度）、`slipSpeedThreshold`（忽略低速抖动）、`surfaceShearResistance`（草皮/结壳破坏前的累计滑移距离）、`shearMobilizationDistance`（破坏发展距离）、`slipDisplacedFraction`（挖出体积中排出的比例）、`rearDisplacementFraction`（后向堆土占比）、`rearThrowDistance`（堆土分布长度）、`maxPileHeight`（隆起上限）。更长的堆土距离产生更宽缓的土堆。`displacedColor` 为松土颜色。

### 与其余插件协作

| 插件 | 接入方式 |
|---|---|
| Landcraft | 新增可选 `IVehicleDeformableSurface` 契约；地面组件实现采样与受载，原有硬地车辆逻辑保持可用。软地关闭悬浮的平面胎痕条，仍保留粒子特效。 |
| Machinery | 场景放一个 `SoilEarthworksBridge`，通过原有 `EarthworksBackendRegistry` 接入铲斗/推土铲。铲斗载荷来自实际挖除体积；卸料先检查接收器，然后才向地面沉积。无法接受的料留在斗内。 |
| Water | 地面添加 `SoilWaterWetness`；WaterBody 添加 `SoilWaterDepthBridge`。水柱高度影响接触点湿度；CPU 水深与运行时 GPU 水底高度图跟随车辙变化。 |
| Watercraft | 保留原有浮力和两栖桥接，通过 WaterBody 自动读取新水深。设置外部深度提供器时，批量查询也走实时地面路径。 |

土方后端需显式放入场景才会替换原后端；停用时恢复原后端。原有四包不依赖 Soil；卸载 Soil 后只留下通用扩展契约。

### 水坑与轮胎压水

当前泥地的两种后端都保存了有缓坡岸的凹地，静水最大深度约 **24 厘米**，轮胎压软泥后局部水深会增加。`SoilPuddleBasin` 只保存编辑器造型与演示路线参数；运行时不创建水坑、车辆或水花对象。

- 配置场地时勾选 `shallowPuddle`，设置 `puddleCenter`、`puddleRadii`、`puddleDepth`。修改已保存场地上的 `SoilPuddleBasin` 后，在编辑模式执行 **Tools > HydroCraft Soil > Prepare Saved Puddle Crossings**，会重新烘焙坑形与水底并保存。Terrain 原始高度资产保留在 `terrainBeforeBasin`，重复烘焙不会不断加深。
- `VehicleWaterFordingCoupler` 根据每轮浸水深度反馈阻力与部分浮力卸载；`SoilWheelWaterInteraction` 根据轮胎与水面的交线、速度、滑移和入水速度驱动涟漪。每车预存 24 个水膜对象，离开轮胎后按世界空间抛物线运动，在 0.16–0.29 秒内破碎；水滴继承水膜的瞬时位置和速度继续下落。前轴向侧前方挤水，后轴向侧后方甩水，倒车时相应反转。使用透明水膜纹理、随视角变化的反射、不规则短寿命水团和较小水滴，最多 640 粒；落水泡沫最多 128 粒，禁止在干岸生成泡沫。停车后余水自然落回；切换车辆或重置时清空残留。
- 自己的车辆需要上述两个组件，并为 `SoilWheelWaterInteraction.spray` 指定预先创建的粒子系统；水面需有 `WaterInteractionSystem`。自己的软土地面添加 `SoilWaterWetness`，水面上的 `SoilWaterDepthBridge.soilSurface` 指向该地面。水面原有 `SeabedHeightmapAsset` 用来确定采样范围，运行时复制后更新，退出时恢复保存的引用。
- CPU 水深每次查询读取实时地面；GPU 水底默认最多约每 0.12 秒更新一次。它独立订阅土壤修改区域，只重采样受影响的高度，不计算整张图的法线、压实度和材质；水坑外的车辙不触发上传。Mesh 渲染器清理自己的更新范围不会丢失水底更新，重置时仍进行完整同步。高度纹理复用，轮迹、碰撞、湿度和水下透明度由一致的坑底高度驱动。
- 已有演示场景可在编辑模式运行 **Tools > HydroCraft Soil > Upgrade Puddle Performance and Splash**，保存水膜池、水滴、泡沫与单车模拟设置；无需重新生成地形。场景中的 Mesh / Terrain 水坑演示目标速度现为 6 m/s（21.6 km/h），可在各自 `SoilPuddleBasin.crossingSpeed` 调整；实际速度由车辆动力与阻力决定。水膜纹理使用内置 image_gen 生成，完整提示词保存在 `Documentation~/SplashTexturePrompt.txt`。

## 性能与准确性边界

- 水花重做后的复测：同机、同分辨率，原 2.4 m/s 路线平均 Terrain 12.6 ms、Mesh 12.2 ms；提高到目标 6 m/s 后，实际涉水约 19–20 km/h，仅统计涉水帧平均 Terrain 14.7 ms（P95 22.1 ms）、Mesh 13.3 ms（P95 17.6 ms）。每车水滴峰值 539 / 491，低于 640 的上限；高速驶出后水片、水滴、泡沫均归零。数据见 `Logs/SoilSplashBallisticPerformance.json`，录像开销未计入性能测量。

- 前一轮性能优化对照（i7-13700 / RTX 4060，1324×705 Game View，Scene View 同时可见，相同 8 秒路线、排除首秒）：Terrain 平均 **63.4 → 15.1 ms/帧**，P95 **86.5 → 23.1 ms**；当时 Mesh 平均 **13.0 ms/帧**。这是本机短时场景测量，不是其他机器或全部车辆同时运行的帧率保证。数据保存在 `Logs/SoilPuddleAblationBefore.json` 与 `Logs/SoilPuddlePerformanceAfter.json`。
- 这是 **实时高度场与半经验土壤模型**，不是 AGX 的完整三维土壤/颗粒、多体约束或流固耦合求解器。预设尚未用实测轮载—沉陷数据标定。
- 支持持久凹陷、压实、累计剪切挖掘、正反转定向堆土、草皮破坏阈值、地形碰撞、摩擦与阻力反馈；尚无独立土颗粒、土块破裂、自然塌落、雪融化或泥浆流动。
- 每块场地当前只有一种物理材料。原生 Terrain 可保留多层外观，但不会根据每个 splatmap 图层自动切换土壤力学参数。
- Mesh 只计算修改范围及相邻一圈顶点的高度、颜色与法线；Collider 默认约 0.06 秒同步一次。车辆采样 CPU 高度场无需等待碰撞体重建，其他刚体有这段同步延迟。Terrain 默认也是约 0.06 秒同步。
- 地面必须世界对齐、单位缩放；高度中可包含坡、丘陵和坑。每块外侧一圈固定，相邻块不交换土体。未提供大世界分页、联机同步或车辙存档。
- 湿度是接触点水深近似，不计算孔隙水、排水和吸力。水面使用二维 GPU 扰动加水滴粒子；水位固定，不计算轮胎排水引起的整体水位上升、溢流或守恒的三维泥水混合。
- 数值体积账本中的“压缩体积”表示体积缩小，不代表删除同等质量；当前不是严格质量守恒的多相土壤求解器。

## 验证与参考

通过 Unity MCP 执行核心与联动诊断：`Tools > HydroCraft Soil > Run Core Diagnostics / Run Integration Diagnostics`。

20 项土壤诊断覆盖压力响应、压实、非平坦基底、连续扫掠、深度上限、时间步收敛、移土体积、两类碰撞后端、TerrainData 保护、车辆接触、真实驱动、铲斗挖填，以及水/船体使用的单点与批量深度查询。新增原地渐进挖掘、正反转排土、堆土容量与体积守恒、低速抖动、草皮抗剪、Custom 配置保持，以及 Mesh/Terrain 两种地面上的真实发动机空转与车身下沉验证。结果保存在 `Logs/SoilIntegrationDiagnostics.txt`，截图位于 `Captures`。

**Run Puddle Diagnostics** 在上述测试上再验证 CPU/GPU 水底同步与资源保护、Mesh/Terrain 真实动力驶入水坑、四轮浸水、水下车辙和干地驶出，共 **23 项**，结果保存在 `Logs/SoilPuddleDiagnostics.txt`。

诊断包含手动推进 Unity Physics，应在空测试场景运行。已保存的正式演示场景用于 Play Mode 操作。项目 `Tools/UnityMcpClient.mjs` 是本次调试使用的本地 MCP stdio 客户端，调用已安装的离线 Coplay 服务，不修改全局 MCP 配置。

- [Algoryx 官方 AGX Terrain 文档](https://www.algoryx.se/documentation/complete/agx/tags/latest/doc/UserManual/source/agxTerrain.html)：三维土体、二维表面、压实、颗粒转换及 TerrainWheel。
- [Algoryx TerrainWheel 参数与压力沉陷模型](https://www.algoryx.se/documentation/complete/agx/html/doc/html/classagxTerrain_1_1TerrainWheelSettings.html)：Bekker/Reece 模型。
- [AGX Dynamics for Unity](https://www.algoryx.se/agx-unity/)：如需工程标定、多体和体积土壤能力，可考虑后续用 AGX 替换本包后端；当前工程不包含 AGX SDK。
- [Unity SetHeightsDelayLOD](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/TerrainData.SetHeightsDelayLOD.html)：高度图的局部交互式更新与 LOD 同步。
