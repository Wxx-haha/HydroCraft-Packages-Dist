# HydroCraft 全套件公开 API 总目录（API Catalog）

本目录穷举 HydroCraft 6 个核心包及 10 个可选桥接包的全部公开运行时与桥接 API 类型，并按使用频率分为三级：
- 🟢 **L1 日常高频**：业务开发直接挂载的组件、配置资产与核心入口。
- 🔵 **L2 扩展与遥测**：对接外设/AI/UI/联机/自定义后端的接口、数据结构、事件与枚举。
- ⚪ **L3 底层与内部**：求解器、视觉渲染辅助器、工厂与框架钩子（通常无需手动挂载）。

---

## 一、`com.hydrocraft.earthworks`（真实土方作业，25 个类型）

详细字段表、方法签名与代码范例见 [Earthworks API Reference](../packages/com.hydrocraft.earthworks/Documentation~/API_Reference.md) · [多轴装配与调参指南](../packages/com.hydrocraft.earthworks/Documentation~/Setup_And_Tuning_Guide.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `EarthworksWorldCoordinator` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 场景土方总协调器（注册地表/工具/货箱、碰撞过滤、全局复位与质量守恒审计） |
| 🟢 L1 | `EarthworksConfig` | ScriptableObject | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 土方全局物理参数、粒子开关、覆写材质与滚堆容量配置资产 |
| 🟢 L1 | `EarthworksBucketAgent` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 挖掘机/装载机挖斗求解器（扫掠挖土、9 点钢背探针、动态质心、孔口倾倒） |
| 🟢 L1 | `EarthworksBladeAgent` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 推土机铲刀求解器（前推滚动土堆、挡土防倒灌、侧倾定向排土、抬铲自然脱土） |
| 🟢 L1 | `EarthworksRipperAgent` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 后置松土器求解器（多齿扫掠原地破松粘聚原状土并产生守恒膨松隆起） |
| 🟢 L1 | `EarthworksHaulBedAgent` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 自卸货箱/料斗 2D 堆叠求解器（偏心加载质心、支持后翻/前翻/左右侧翻卸土） |
| 🟢 L1 | `EarthworksTelemetryHUD` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 零依赖运行时土方遥测面板（载荷、按车重比判定的 `[支撑抬升]` 与质量审计） |
| 🟢 L1 | `MachineryEarthworksBridge` | MonoBehaviour | `HydroCraft.Earthworks.Machinery` | **`com.hydrocraft.earthworks.machinery`** | 液压机械与土方系统零耦合桥接器（绑定工具/货箱、雅可比回灌油压与支起履带） |
| 🟢 L1 | `MachineryEarthworksRigBinder` | MonoBehaviour | `HydroCraft.Earthworks.Machinery` | **`com.hydrocraft.earthworks.machinery`** | 单机级土方参数覆写器（挂于机械根节点，覆写铲容、侧排灵敏度、倾角上限、材质等） |
| 🔵 L2 | `EarthworksToolAgentBase` | Abstract MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 全部土方工具代理基类（统一 `StepTool`、库存、多态受力锚点与 24 朝向基底工具） |
| 🔵 L2 | `EarthworksToolStepResult` | Struct | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 单步土方交互结果（接触标志、切深、3D 阻力/支反力、车重比、基岩硬止） |
| 🔵 L2 | `EarthworksWorldMassAudit` | Struct | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 全场质量守恒审计报告（地表、挖斗、推土铲、空中土流、货箱质量与守恒误差） |
| 🔵 L2 | `EarthworksParcelInventory` | Class | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 多地层土方质量包容器（按比例提取、松散容重、主导休止角与混合土色计算） |
| 🔵 L2 | `SoilCuttingMechanics` | Static Class | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | McKyes 被动土压力 + Terzaghi 三维承载力 + 基岩刚性硬止解析求解器 |
| 🔵 L2 | `CuttingQuery` | Struct | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 传给 `SoilCuttingMechanics.EvaluateCuttingResistance` 的切削/承载查询参数 |
| 🔵 L2 | `CuttingForces` | Struct | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 切削与承载力求解输出（世界阻力、液压反力、底盘拖拽、垂向支反力、基岩标记） |
| 🔵 L2 | `SoilColumnMechanicsSample` | Struct | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 某世界坐标下土柱力学采样（表面/基岩高程、松土/原状土厚度、压实、湿度、材质） |
| ⚪ L3 | `EarthworksSoilAdapter` | Class | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 统一封装多层 `SoilLayeredSurface` 与单层 `DeformableSoilSurface` 的读写适配器 |
| ⚪ L3 | `EarthworksSoilCollisionFilter` | Class | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 仅对注册工具刚体与可挖掘土面执行碰撞忽略过滤（保留车轮/底盘正常碰撞） |
| ⚪ L3 | `EarthworksPourStreamSystem` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 弹道抛土质量包物理系统（空中抛物线轨迹、命中货箱接收或回填地面、零质量漂移） |
| ⚪ L3 | `EarthworksPourVfxPool` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 抛土土块与扬尘零 GC 粒子对象池 |
| ⚪ L3 | `EarthworksRigidBodyMassController` | Class | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 动态向刚体注入载荷质量、偏心质心与平行轴转动惯量（卸载自动还原干重） |
| ⚪ L3 | `EarthworksBladeWaveVisual` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 推土铲前方任意轴向程序化动态滚动土浪网格 |
| ⚪ L3 | `EarthworksBucketFillVisual` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 挖斗内 15×15 有机隆起自然休止角碎土堆网格（支持全部 24 种局部朝向） |
| ⚪ L3 | `EarthworksHaulBedVisual` | MonoBehaviour | `HydroCraft.Earthworks` | `com.hydrocraft.earthworks` | 自卸货箱内 2D 可形变非均匀堆土网格（支持后翻/前翻/左右侧翻朝向） |

---

## 二、`com.hydrocraft.soil`（可形变土壤与地形，22 个类型）

详细字段表与用法见 [Soil API Reference](../packages/com.hydrocraft.soil/Documentation~/API_Reference.md) · [Terrain 无缝工地与多地层指南](../packages/com.hydrocraft.soil/Documentation~/Terrain_And_Stratigraphy_Guide.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `MeshSoilSurface` | MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 分块可形变网格土壤地面（支持采样 Terrain 起伏、异步碰撞体更新，重叠优先级 10） |
| 🟢 L1 | `TerrainSoilSurface` | MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 原生 Unity Terrain 土壤表面（默认禁用重型挖掘、支持零卡顿 `wheelPhysicsOnly` 模式） |
| 🟢 L1 | `TerrainExcavationPatch` | MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 在超大 Unity Terrain 内无缝嵌合高精可挖掘工地（Play Mode 自动 `SetHoles`、退出无损还原） |
| 🟢 L1 | `SoilLayeredSurface` | MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 多地层土体组件（挂在 `MeshSoilSurface` 上，启用严格质量守恒分层挖填与着色） |
| 🟢 L1 | `SoilMaterialProfile` | ScriptableObject | `HydroCraft.Soil` | `com.hydrocraft.soil` | 土壤力学与外观资产（雪/沙/泥/草/自定义、Bekker 承载、剪切挖土、`excavationHardness`） |
| 🟢 L1 | `SoilStratigraphyProfile` | ScriptableObject | `HydroCraft.Soil` | `com.hydrocraft.soil` | 多地层剖面配置资产（定义表土/黏土/砂砾多层厚度梯度与底部基岩） |
| 🟢 L1 | `SoilVehicleSurface` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.landcraft`** | 车轮/履带与土壤交互桥接（挂在土壤表面上，自适应钢履带印记长度、实时压痕与沉陷反馈） |
| 🟢 L1 | `SoilEarthworksBridge` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.machinery`** | 轻量级旧土方桥接（基于 `ISoilInteractionBackend`；复杂工程机械建议用 `MachineryEarthworksBridge`） |
| 🟢 L1 | `SoilWaterDepthBridge` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.water`** | 将变形土壤实时同步为 `WaterBody` 外部水底深度提供器（CPU + GPU 高度图同步） |
| 🟢 L1 | `SoilWaterWetness` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.water`** | 根据水面淹没深度为土壤表面实时提供局部湿度（软化泥土承载力） |
| 🟢 L1 | `SoilWheelWaterInteraction` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.puddles`** | 轮胎涉水涟漪、弹道水膜飞溅与水花/泡沫粒子子系统 |
| 🔵 L2 | `DeformableSoilSurface` | Abstract MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 可形变土壤统一基类（`FindAt` / `FindSurfaceAt`、`SupportsEarthworksExcavation`、`OverlapPriority`） |
| 🔵 L2 | `SoilStratum` | Class | `HydroCraft.Soil` | `com.hydrocraft.soil` | `SoilStratigraphyProfile` 中的单层地层描述（名称、源 ID、材质、厚度与空间梯度） |
| 🔵 L2 | `SoilMaterialParcel` | Struct | `HydroCraft.Soil` | `com.hydrocraft.soil` | 携带材质、源层编号与精确千克质量的不可变土壤质量包 |
| 🔵 L2 | `SoilSample` | Struct | `HydroCraft.Soil` | `com.hydrocraft.soil` | 土壤单点采样结果（世界坐标、法线、车辙深、压实度、湿度、扰动度） |
| 🔵 L2 | `SoilKind` | Enum | `HydroCraft.Soil` | `com.hydrocraft.soil` | 土壤预设分类（`Snow`, `Sand`, `Mud`, `Grass`, `Custom`） |
| 🔵 L2 | `ISoilWetnessProvider` | Interface | `HydroCraft.Soil` | `com.hydrocraft.soil` | 自定义土壤湿度数据源接口 |
| ⚪ L3 | `SoilHeightfield` | Class | `HydroCraft.Soil` | `com.hydrocraft.soil` | CPU 规则高度场网格求解核心（车轮压痕、剪切排土、体积账本与脏区跟踪） |
| ⚪ L3 | `SoilLayeredField` | Partial Class | `HydroCraft.Soil` | `com.hydrocraft.soil` | 多地层堆栈柱求解核心（分层挖除、松土膨松、休止角滑塌、挡板/挖斗防倒灌与账本审计） |
| ⚪ L3 | `SoilPuddleBasin` | MonoBehaviour | `HydroCraft.Soil` | `com.hydrocraft.soil` | 编辑器浅水洼凹地造型与演示路线参数保存器 |
| ⚪ L3 | `SoilDemoController` | MonoBehaviour | `HydroCraft.Soil` | **`com.hydrocraft.soil.landcraft`** | 土壤演示场景自动行驶、原地刨土与过水坑控制面板 |
| ⚪ L3 | `SoilEditorHooks` | Static Class | `HydroCraft.Soil` | `com.hydrocraft.soil` | Runtime 与 Editor 零条件编译解耦钩子 |

---

## 三、`com.hydrocraft.machinery`（液压工程机械，75 个类型）

详细字段表与用法见 [Machinery API Reference](../packages/com.hydrocraft.machinery/Documentation~/API_Reference.md) · [液压装配、多连杆与驾驶室指南](../packages/com.hydrocraft.machinery/Documentation~/Rigging_And_Linkages_Guide.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `MachineryRig` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 液压工程机械总控制器（管线调度、输入注入、外部键位与遥测汇总） |
| 🟢 L1 | `HydraulicPowerUnit` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 真实物理液压泵站 HPU（转速→排量/流量/溢流压力、独立电机或底盘 PTO 驱动） |
| 🟢 L1 | `HydraulicValveBank` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 负载敏感多路阀组（按 `PriorityOrder` 与负载压力动态分配泵流量） |
| 🟢 L1 | `HydraulicCylinderActuator` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 受力限制液压油缸/回转铰链执行器（支持旋转/伸缩关节、土壤反力注入与溢流憋压） |
| 🟢 L1 | `HydraulicMotorActuator` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 360° 连续回转液压马达执行器（挖机/吊车上车回转平台，无回弹过阻尼） |
| 🟢 L1 | `PhysicalWinchHoist` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 多倍率物理钢缆卷扬与吊钩（支持海上波浪主动升沉补偿 AHC 与挂摘负载） |
| 🟢 L1 | `PhysicalOutriggerSystem` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 物理碰撞液压支腿总控（一键展收、自动调平与防侧翻支撑） |
| 🟢 L1 | `PhysicalOutriggerLeg` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单条支腿实体组件（水平外伸梁 + 垂直顶升油缸 + 接地脚盘载荷监测） |
| 🟢 L1 | `LoadMomentIndicator` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 力矩限制器 LMI（实时计算倾覆力矩比，超载自动切断危险方向液压动作） |
| 🟢 L1 | `ConcretePumpUnit` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 混凝土泵车泵送与布料流量子系统 |
| 🟢 L1 | `ExcavatorBucketTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 挖掘机/装载机挖斗作业工具（支持任意局部轴配置与显式 `FillVisualTransform`） |
| 🟢 L1 | `DozerBladeTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 推土机铲刀作业工具（支持任意 `localWidthAxis`/`localAttackAxis`/`localUpAxis`） |
| 🟢 L1 | `RipperTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 推土机后置多齿松土器工具 |
| 🟢 L1 | `DumpBedTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 自卸车货箱几何与卸料方向描述符（支持后翻、前翻与左右侧翻） |
| 🟢 L1 | `BulkMaterialReceiver` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 散料接收容器组件（接管质量/体积遥测，并支持 `Earthworks` 外部权威载荷接管） |
| 🟢 L1 | `ForkliftCarriageTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 叉车货叉与门架附件（托盘拾取、锁定与堆垛） |
| 🟢 L1 | `HydraulicGrappleTool` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 液压抓斗/双瓣抓爪附件（抓取与释放刚体货件） |
| 🟢 L1 | `EarthworksMaterialZone` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 显式土方材质标记区（为旧版离散土方后端指定地面材质/强度/容重） |
| 🟢 L1 | `MechanicalLinkageSolver` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 通用多级工业机械连杆求解器（支持 5 种拓扑、初始姿态保持与零延迟油缸刷新） |
| 🟢 L1 | `VisualHydraulicCylinderLink` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 自由挂载单级液压缸视觉同步器（缸筒/活塞杆自动对准任意美术局部轴） |
| 🟢 L1 | `VisualTelescopicCylinderLink` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 多节伸缩前顶油缸视觉同步器（自卸车/伸缩臂 0mm 防穿模逐节伸展） |
| 🟢 L1 | `VisualFourBarLinkage` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 平面余弦定理四杆连杆视觉器（挖机铲斗 H 摇杆 + 狗骨连杆实时铰点解算） |
| 🟢 L1 | `MachineryCabLeverDriver` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 驾驶室液压操纵杆、双轴先导摇杆与压力/LMI 仪表指针数据驱动器 |
| 🟢 L1 | `MachineryKeyboardInput` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 可外部重映射的机械键盘输入组件 |
| 🟢 L1 | `MachineryInputBindingAsset` | ScriptableObject | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 可复用外部键位映射配置表资产 |
| 🟢 L1 | `MachineryTelemetryHUD` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 零键盘耦合全中文液压与操作按钮 HUD 面板 |
| 🟢 L1 | `LandcraftMachineryBridge` | MonoBehaviour | `HydroCraft.Machinery` | **`com.hydrocraft.machinery.landcraft`** | 工程机械与陆上底盘桥接（发动机 PTO 耦合、支腿展开自动锁止行走传动） |
| 🟢 L1 | `ArticulatedFrameSteering` | MonoBehaviour | `HydroCraft.Machinery` | **`com.hydrocraft.machinery.landcraft`** | 铰接式车架转向子系统（装载机/平地机/铰接矿卡液压折腰转向） |
| 🟢 L1 | `WatercraftMachineryBridge` | MonoBehaviour | `HydroCraft.Machinery` | **`com.hydrocraft.machinery.watercraft`** | 海上工程机械与船体桥接（向 AHC 卷扬注入实时波浪升沉速度与稳性联动） |
| 🔵 L2 | `HydraulicChannelIds` | Static Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 12 个标准液压通道字符串常量（亦支持任意自定义字符串通道 ID） |
| 🔵 L2 | `MachineryControlInput` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 扩展式字典驱动的机械操作指令帧（`SetChannel` / `GetChannel` + 功能开关） |
| 🔵 L2 | `MachineryTelemetry` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 机械总遥测快照（系统油压、流量、LMI、支腿状态、土方载荷与各通道明细） |
| 🔵 L2 | `HydraulicChannelTelemetry` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单通道实时遥测（指令、归一化位置、压力、受力与堵转状态） |
| 🔵 L2 | `OutriggerPadTelemetry` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单支腿脚盘接地状态与支撑力遥测 |
| 🔵 L2 | `MachineryAudioTelemetry` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 供外部音频系统使用的液压泵啸叫、溢流阀嘶鸣与卷扬音效遥测 |
| 🔵 L2 | `IMachineryInput` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 自定义机械输入源接口（外设摇杆/CAN 总线/VR/AI） |
| 🔵 L2 | `IMachineryControlModifier` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 机械控制中间件拦截接口（安全互锁/教员接管/故障注入） |
| 🔵 L2 | `IMachinerySubsystem` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 机械物理子系统扩展接口 |
| 🔵 L2 | `IMachineryActuator` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 自定义液压执行器接口 |
| 🔵 L2 | `IMachineryAttachment` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 自定义末端作业属具接口 |
| 🔵 L2 | `IMachineryEarthworksPort` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 零耦合土方工具绑定端口（供 `MachineryEarthworksBridge` 接管） |
| 🔵 L2 | `IEarthworksTool` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 土方工具通用几何与载荷查询契约 |
| 🔵 L2 | `ISoilInteractionBackend` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 可插拔土方物理后端接口 |
| 🔵 L2 | `IEarthworksBackendLifecycle` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 后端重置生命周期扩展契约 |
| 🔵 L2 | `IBulkMaterialReceiver` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 散料接收器基础契约 |
| 🔵 L2 | `IExactBulkMaterialReceiver` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 带精确实际接收量回执的散料接收契约 |
| 🔵 L2 | `IExternalBulkPayloadOwner` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 外部权威载荷所有权接管契约（防止重复计重） |
| 🔵 L2 | `IMachineryAudioSink` | Interface | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 外部音频系统订阅接口 |
| 🔵 L2 | `MachineryEarthworksGeometry` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 局部空间土方切削刃/攻击轴/开口轴/斗膛包围盒几何包 |
| 🔵 L2 | `EarthworksInteractionResult` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单步土方后端交互回传结果 |
| 🔵 L2 | `BulkMaterialTransfer` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 散料倾倒传输数据包 |
| 🔵 L2 | `BulkMaterialReceipt` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 散料实际接收回执 |
| 🔵 L2 | `MechanicalLinkageStage` | Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | `MechanicalLinkageSolver` 单级连杆配置项 |
| 🔵 L2 | `MachineryLeverBinding` | Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | `MachineryCabLeverDriver` 单根操纵杆/仪表指针绑定项 |
| 🔵 L2 | `MachineryChannelKeyBinding` | Struct | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单个通道正反向快捷键绑定条目 |
| 🔵 L2 | `MachineryKeyBindingSet` | Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 可序列化机械整套键位集合 |
| 🔵 L2 | `HydraulicPowerSourceMode` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 泵站动力源（`StandaloneMotor`, `ExternalPto`） |
| 🔵 L2 | `CylinderJointAxisMode` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 油缸关节自由度轴向（`RevoluteLocalX/Y/Z`, `PrismaticLocalX/Y/Z`） |
| 🔵 L2 | `PhysicalOutriggerState` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 支腿状态机（`Stowed` ~ `RetractingBeams`） |
| 🔵 L2 | `LmiSafetyLevel` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 力矩安全等级（`Safe`, `Warning`, `OverloadCutout`） |
| 🔵 L2 | `EarthworksMaterialKind` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 土方材质种类（`Soil`, `Mud`, `Sand`, `Gravel`, `Snow`, `Rock`, `Concrete`） |
| 🔵 L2 | `LinkageTopologyMode` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 5 种工业连杆求解拓扑（`Parallelogram4Bar`, `PlanarFourBar`, `TwoBarDyad`, `AngularRatioMirror`, `LinearRatioFollow`） |
| 🔵 L2 | `LinkagePlaneNormal` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 平面连杆求解法线轴（`LocalX`, `LocalY`, `LocalZ`） |
| 🔵 L2 | `VisualAimAxis` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 视觉油缸/连杆网格局部瞄准轴（`PositiveZ` ~ `NegativeX`） |
| 🔵 L2 | `MachineryLeverSignalMode` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 驾驶室控制件驱动信号类型（单轴/双轴通道、系统油压、LMI 比、PTO 等） |
| 🔵 L2 | `MachineryControlMotionMode` | Enum | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 驾驶室控制件运动模式（单轴旋转、双轴摇杆倾斜、线性平动） |
| ⚪ L3 | `DiscreteEarthworksBackend` | Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 未装 `Soil`/`Earthworks` 时的内置轻量离散挖填回退后端 |
| ⚪ L3 | `EarthworksBackendRegistry` | Static Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 全局默认土方后端注册表 |
| ⚪ L3 | `MachinerySoilBinding` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 单机显式指定土方后端的绑定组件 |
| ⚪ L3 | `MachineryProceduralFactory` | Static Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 静态测试/演示原型机械生成器 |
| ⚪ L3 | `LandcraftMachineryFactory` | Static Class | `HydroCraft.Machinery` | **`com.hydrocraft.machinery.landcraft`** | 完整带底盘原型工程车工厂（挖机/推土机/自卸车/装载机/叉车/泵车/汽车吊） |
| ⚪ L3 | `WatercraftMachineryFactory` | Static Class | `HydroCraft.Machinery` | **`com.hydrocraft.machinery.watercraft`** | 海上浮吊与抓斗工程船原型工厂 |
| ⚪ L3 | `LeverArmDemoController` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 力臂几何验证实验台控制器 |
| ⚪ L3 | `LeverArmGeometryVisualizer` | MonoBehaviour | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 力臂几何可视化绘制器 |
| ⚪ L3 | `LeverArmBenchEntry` | Class | `HydroCraft.Machinery` | `com.hydrocraft.machinery` | 力臂实验台条目数据 |

---

## 四、`com.hydrocraft.landcraft`（陆上载具动力学，65 个类型）

详细字段表与用法见 [Landcraft API Reference](../packages/com.hydrocraft.landcraft/Documentation~/API_Reference.md) · [载具与 FBX 履带装配指南](../packages/com.hydrocraft.landcraft/Documentation~/Vehicle_And_Track_Rigging_Guide.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `LandVehicleController` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 陆上载具核心控制器（多子步悬架/轮胎、模块调度、遥测、碰撞与联机代理） |
| 🟢 L1 | `VehicleWheelUnit` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 单轮物理单元（SphereCast 悬架、Pacejka 摩擦圆、软地接口查询与视觉车轮同步） |
| 🟢 L1 | `VehicleAxleGroup` | Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 车轴配对组（左右轮引用、驱动/转向标志、最大转向角与阿克曼几何） |
| 🟢 L1 | `EngineModule` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 动力源模块（燃油机点火状态机/扭矩曲线/进水熄火 或 纯电直驱电机） |
| 🟢 L1 | `TransmissionModule` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 变速箱与分动箱模块（AT `P/R/N/D/L`+蠕行、MT 自由直选挡、顺序挡、2H/4H/4L、差速锁） |
| 🟢 L1 | `TrackedChassisModule` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带差速行走模块（支持 `WASD` 与 `IndependentDualTrack` 双履带独立控制 + 单边自动锁止） |
| 🟢 L1 | `ArticulatedMeshTrackBelt` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 美术 FBX 铰接履带板与多轮系驱动器（支持闭环自动重建、支重轮跳动贴合与防蠕动冻结） |
| 🟢 L1 | `ProceduralTrackBelt` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 56 节程序化钢履带与轮系视觉组件（无外部模型快速原型用） |
| 🟢 L1 | `VehicleCockpitControlDriver` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 驾驶室方向盘、踏板、换挡杆、双履带手柄与 16 项仪表指针数据驱动器 |
| 🟢 L1 | `VehicleElectronicAssists` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 电子辅助系统（ABS 防抱死、TCS 牵引力控制、ESC 车身稳定、坡道起步与缓速器） |
| 🟢 L1 | `VehicleAerodynamics` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 空气阻力、下压力与侧风力矩模块（支持按碰撞体自动估算迎风面积） |
| 🟢 L1 | `MotorcycleBalanceModule` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 两轮摩托车逆转向倾角平衡与前叉视觉驱动模块 |
| 🟢 L1 | `OutriggerStabilizerSubsystem` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 轻量级载具液压支腿稳定子系统（自带吊车原型用） |
| 🟢 L1 | `ArticulatedCraneArmSubsystem` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 轻量级车载随车吊臂子系统 |
| 🟢 L1 | `TrailerHitchSubsystem` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 重卡与半挂/全挂车物理牵引铰接挂摘子系统 |
| 🟢 L1 | `VehicleWinchSubsystem` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 越野电动绞盘钢缆锚定与牵引子系统 |
| 🟢 L1 | `VehicleCameraRig` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 第三人称环绕/驾驶舱第一人称/自由视角载具相机 |
| 🟢 L1 | `VehicleKeyboardInput` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 载具键盘输入（支持 `Tab` 键实时切换 `WASD` 与双履带独控，可外部重映射） |
| 🟢 L1 | `VehicleTelemetryHUD` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 零依赖中文载具仪表盘（挡位、点火、分动箱、双履带模式与单边锁止切换） |
| 🟢 L1 | `VehicleLightController` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 前大灯、刹车灯、倒车灯、转向灯与警示爆闪灯控制器 |
| 🟢 L1 | `VehicleSurfaceVfx` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 按地表材质触发的胎痕、扬尘、泥浆、雪花与轮胎烧胎白烟特效 |
| 🟢 L1 | `VehicleSurfaceOverride` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 挂在任意地面碰撞体上显式指定 `SurfaceMaterialType` |
| 🟢 L1 | `VehicleSurfaceRegistry` | ScriptableObject | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 各类地表抓地力/滚阻/关键词映射注册表资产 |
| 🟢 L1 | `VehicleWaterFordingCoupler` | MonoBehaviour | `HydroCraft.Landcraft` | **`com.hydrocraft.landcraft.water`** | 普通陆车涉水耦合器（水深采样、浮力减载、水阻、涟漪与进气喉淹没熄火） |
| 🟢 L1 | `AmphibiousLandWaterBridge` | MonoBehaviour | `HydroCraft.Landcraft` | **`com.hydrocraft.landcraft.watercraft`** | 陆上底盘与水上船体全物理两栖过渡桥接器 |
| 🔵 L2 | `IVehicleInput` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 自定义载具输入源接口（方向盘/踏板/手柄/AI） |
| 🔵 L2 | `IVehicleControlModifier` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 载具控制拦截中间件接口（限速/钥匙门/防撞/教员接管） |
| 🔵 L2 | `IVehicleSubsystem` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 载具物理子系统扩展接口 |
| 🔵 L2 | `IVehicleAudioSink` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 外部发动机/胎噪/刹车音频订阅接口 |
| 🔵 L2 | `IVehicleDeformableSurface` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 可形变软地接触与轮载反馈契约（由 `SoilVehicleSurface` 实现） |
| 🔵 L2 | `ITrackVisualBelt` | Interface | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 通用履带视觉同步接口（由 `ArticulatedMeshTrackBelt` 与 `ProceduralTrackBelt` 实现） |
| 🔵 L2 | `VehicleControlInput` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 载具控制指令帧（含 `useIndependentTracks`/`leftTrack`/`rightTrack` 与直选挡位） |
| 🔵 L2 | `VehicleTelemetry` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 载具完整 6-DOF 遥测快照（速度、RPM、挡位、三轴 G 值、自回正力矩与逐轮数据） |
| 🔵 L2 | `VehicleWheelTelemetry` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 单轮实时载荷、压缩、滑移率、角速度与地表材质遥测 |
| 🔵 L2 | `VehicleAudioTelemetry` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 引擎负载、转速、胎啸与风噪音频驱动参数 |
| 🔵 L2 | `VehicleCollisionEvent` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 碰撞事件数据（撞击分区、冲量、相对速度与接触点） |
| 🔵 L2 | `VehicleKeyBindings` | Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 可持久化 JSON 键位配置（v2 含双履带独控键与 `Tab` 切换键） |
| 🔵 L2 | `VehicleCockpitBinding` | Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | `VehicleCockpitControlDriver` 单个操纵件/指针绑定条目 |
| 🔵 L2 | `TrackWheelVisual` | Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | `ArticulatedMeshTrackBelt` 单轮（驱动轮/导轮/支重轮/托带轮）旋转与跳动配置 |
| 🔵 L2 | `VehicleSurfaceProperties` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 单种地表的纵向/侧向摩擦、滚阻与沉陷系数 |
| 🔵 L2 | `SurfaceKeywordMapping` | Struct | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | Terrain 图层名/材质名到 `SurfaceMaterialType` 的关键词映射 |
| 🔵 L2 | `TrackedControlMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带控制模式（`DriveAndSteer`, `IndependentDualTrack`） |
| 🔵 L2 | `TrackBeltSide` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带左右侧标识（`Left`, `Right`, `Manual`） |
| 🔵 L2 | `TrackLinkOrderingMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带板排序策略（`ChildOrder`, `AutoNearestNeighborLoop`） |
| 🔵 L2 | `TrackDirectionMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带前进方向判定（`AutoDetect`, `Forward`, `Reverse`） |
| 🔵 L2 | `TrackLocalAxis` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 履带轮局部旋转轴 |
| 🔵 L2 | `CockpitLocalAxis` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 驾驶室控制件局部运动轴 |
| 🔵 L2 | `CockpitMotionMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 驾驶室控制件运动方式（旋转 / 线性平动） |
| 🔵 L2 | `VehicleControlSignal` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 驾驶室可绑定的 16 项载具与双履带信号枚举 |
| 🔵 L2 | `PowerSourceType` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 动力源类型（`InternalCombustion`, `ElectricMotor`） |
| 🔵 L2 | `EngineIgnitionState` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 点火状态机（`Off`, `Accessory`, `Cranking`, `Running`, `Stalled`） |
| 🔵 L2 | `TransmissionMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 变速箱模式（`Automatic`, `Manual`, `Sequential`, `ElectricSingleSpeed`） |
| 🔵 L2 | `AutomaticSelectorMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 自动挡挡位（`Park`, `Reverse`, `Neutral`, `Drive`, `Low`） |
| 🔵 L2 | `TransferCaseMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 分动箱模式（`High2WD`, `High4WD`, `Low4WD`） |
| 🔵 L2 | `DifferentialMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 差速器类型（`Open`, `LimitedSlip`, `Locked`） |
| 🔵 L2 | `TireCompoundPreset` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 轮胎/履带配方（`Street`, `AllTerrain`, `MudTerrain`, `SportSlick`, `SnowIce`, `SteelTrack`, `MotorcycleTouring`, `Custom`） |
| 🔵 L2 | `WheelContactMode` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 车轮射线检测模式（`SingleRay`, `SphereCast`, `MultiRayArc`） |
| 🔵 L2 | `SurfaceMaterialType` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 地表材质分类（`Asphalt`, `Dirt`, `Gravel`, `Sand`, `Mud`, `Snow`, `Ice`, `Grass`, `Rock` 等） |
| 🔵 L2 | `VehicleCollisionZone` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 车辆碰撞区域（前/后/左/右/顶/底） |
| 🔵 L2 | `OutriggerLegSlot` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 支腿位置槽位 |
| 🔵 L2 | `OutriggerState` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 轻量支腿展开状态 |
| 🔵 L2 | `AmphibiousRegime` | Enum | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 两栖行驶工况（`Land`, `SurfTransition`, `Water`） |
| ⚪ L3 | `VehicleSkidmarkPool` | MonoBehaviour | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 硬地持久轮胎印对象池 |
| ⚪ L3 | `VehicleProceduralFactory` | Static Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | 6 类演示原型陆地载具程序化生成器 |
| ⚪ L3 | `LandcraftEditorHooks` | Static Class | `HydroCraft.Landcraft` | `com.hydrocraft.landcraft` | Runtime 与 Editor 解耦钩子 |

---

## 五、`com.hydrocraft.water`（写实水体与 URP17，58 个类型）

详细字段表与签名见 [Water API Reference](../packages/com.hydrocraft.water/Documentation~/API_Reference.md) · [Water README](../packages/com.hydrocraft.water/README.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `WaterBody` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 水体核心宿主组件（管理海域形态、波浪、光学、地形水深、流场与运行态切换） |
| 🟢 L1 | `WaterSystemManager` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 全局多水域、流场与降雨区调度中心（`Instance`, `TrySampleWater`, `TrySamplePoint3D`, `SampleWaterBatch`） |
| 🟢 L1 | `WaterProfile` | ScriptableObject | `HydroCraft.Water` | `com.hydrocraft.water` | 完整水域预设资产（波浪、光学、水域范围、物理、洋流与渲染画质组合） |
| 🟢 L1 | `WaterFlowZone` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 场景所见即所得实时流场区（涡流/定向洋流/涌泉，CPU+GPU 零烘焙同步） |
| 🟢 L1 | `WaterRainZone` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 局部降雨水面涟漪区（球形/矩形区域动态雨滴扰动） |
| 🟢 L1 | `WaterInteractionSystem` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 512×512 GPU 2D SDF 交互波纹、尾迹与水花系统（挂于 `WaterBody` 同物体） |
| 🟢 L1 | `WaterInteractor` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 交互物体标记（挂于任意刚体/浮箱/船体，自动识别旋转方框/圆形/尖艏船轮廓起浪） |
| 🟢 L1 | `WaterHullMask` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 3D 船体干舱挖空与风暴越浪遮罩（`DepthOvertopping` / `StrictStencilCutout`） |
| 🔵 L2 | `WaterTransitionController` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 多预设海况非破坏式平滑过渡求解器（由 `WaterBody.TransitionTo` 驱动） |
| 🟢 L1 | `SeabedHeightmapAsset` | ScriptableObject | `HydroCraft.Water` | `com.hydrocraft.water` | 烘焙的海底高度与法线查询资产（驱动浅水减浪、岸线碎浪与船底搁浅净空） |
| 🟢 L1 | `WaterUnderwaterRendererFeature` | ScriptableRendererFeature | `HydroCraft.Water` | `com.hydrocraft.water` | URP 17 原生 RenderGraph 水下后处理、焦散、分屏水线与斯涅尔窗 |
| 🟢 L1 | `WaterPlanarReflection` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 可选实时平面镜面反射相机组件 |
| 🟢 L1 | `WaterBuoyancyProbe` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 轻量化单点/多点浮标与浮箱测试浮体组件 |
| 🟢 L1 | `WaterRuntimeControlHUD` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 零依赖运行态海况/风级/能见度调试控制台 |
| 🔵 L2 | `IWaterSurface` | Interface | `HydroCraft.Water` | `com.hydrocraft.water` | 上层载具查询水面的唯一解耦契约（单点 2D/3D、Burst 批量与水深查询） |
| 🔵 L2 | `IWaterDepthProvider` | Interface | `HydroCraft.Water` | `com.hydrocraft.water` | 自定义海底深度提供器接口（被 `SoilWaterDepthBridge` 实现） |
| 🔵 L2 | `IWaterFlowProvider` | Interface | `HydroCraft.Water` | `com.hydrocraft.water` | 自定义三维流场速度提供器接口 |
| 🔵 L2 | `IWaveModel` | Interface | `HydroCraft.Water` | `com.hydrocraft.water` | 自定义波浪数学模型接口 |
| 🔵 L2 | `WaterSample` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 2D 水面单点采样结果（高度、法线、表层流速、水深、泡沫、是否有效） |
| 🔵 L2 | `WaterPointSample3D` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 3D 空间点水下采样（浸没深度、含轨道衰减的 3D 流速、静水压强与海底净空） |
| 🔵 L2 | `DepthSample` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 海底高度与法线采样结果 |
| 🔵 L2 | `WaveEvaluationResult` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 单次波浪位移、速度与导数求解结果 |
| 🔵 L2 | `WaterRuntimeState` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 非破坏式运行时配置副本（支持 JSON 导出导入与安全热改参数） |
| 🔵 L2 | `WaterRuntimeModifiers` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 运行时叠加微调量（风级偏移、风向旋转、振幅倍率、附加流速、浑浊度倍率） |
| 🔵 L2 | `WaterWaveConfig` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 波浪子配置（模型类型、蒲福风级、自定义波层与浅水衰减） |
| 🔵 L2 | `GerstnerWaveLayer` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | 单层 Gerstner 波浪参数（方向、波长、陡度、振幅、相位速度） |
| 🔵 L2 | `WaterVisualConfig` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 光学吸收、能见度、折射、菲涅尔、SSS、泡沫与水下焦散子配置 |
| 🔵 L2 | `WaterDomainConfig` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 水域形态（无限海洋/矩形湖/自定义网格）、尺寸与网格细分配置 |
| 🔵 L2 | `WaterPhysicsConfig` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 海水密度、重力与深度采样源模式配置 |
| 🔵 L2 | `WaterCurrentConfig` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 全局基础洋流速度与 FlowMap 子配置 |
| 🔵 L2 | `WaterDomainMode` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 水域形态（`InfiniteClipmap`, `BoundedRect`, `CustomMesh`） |
| 🔵 L2 | `WaterWaveModelType` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 波浪模型（`Calm`, `Gerstner`, `SpectralFFT`） |
| 🔵 L2 | `WaterDepthSourceMode` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 水深源（`ConstantDepth`, `Terrain`, `BakedHeightmap`, `PhysicsRaycast`） |
| 🔵 L2 | `WaterFlowMode` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 流场模式（`Uniform`, `FlowMap`） |
| 🔵 L2 | `WaterFlowZoneType` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 实时流场区类型（`Vortex`, `DirectionalCurrent`, `RadialSourceSink`, `PathRibbon`） |
| 🔵 L2 | `WaterRainZoneShape` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 降雨区形状（`Circle`, `OrientedBox`） |
| 🔵 L2 | `WaterInteractorShape` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 交互轮廓（`AutoFromCollider`, `Circle`, `OrientedBox`, `TaperedHull`） |
| 🔵 L2 | `WaterHullMaskMode` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 船体挖空模式（`DepthOvertopping`, `StrictStencilCutout`） |
| 🔵 L2 | `WaterRenderQualityTier` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 渲染画质挡位（`Ultra`, `High120FPS`, `VRFast`） |
| 🔵 L2 | `ProbeMode` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | `WaterBuoyancyProbe` 采样模式 |
| 🔵 L2 | `ResolutionScale` | Enum | `HydroCraft.Water` | `com.hydrocraft.water` | 平面反射分辨率缩放挡位 |
| ⚪ L3 | `WaterBurstBatchSampler` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | Burst SIMD 并行千点水体批采样求解器 |
| ⚪ L3 | `GerstnerWaveModel` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | CPU/GPU 同步 Gerstner 逆映射波浪求解器 |
| ⚪ L3 | `CalmWaveModel` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 平静水面零开销解析波浪实现 |
| ⚪ L3 | `BakedHeightmapDepthProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 基于 `SeabedHeightmapAsset` 的 $O(1)$ 深度提供器 |
| ⚪ L3 | `TerrainDepthProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 基于 Unity Terrain 的实时深度提供器 |
| ⚪ L3 | `ConstantDepthProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 恒定水深提供器 |
| ⚪ L3 | `PhysicsRaycastDepthProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 射线检测水深提供器 |
| ⚪ L3 | `UniformFlowProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 均匀流场提供器 |
| ⚪ L3 | `FlowMapFlowProvider` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 贴图驱动流场提供器 |
| ⚪ L3 | `PackedFlowZone` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | Burst/GPU 对齐打包的流场区数据结构 |
| ⚪ L3 | `PackedRainZone` | Struct | `HydroCraft.Water` | `com.hydrocraft.water` | GPU 对齐打包的降雨区数据结构 |
| ⚪ L3 | `WaterSurfaceDisturbanceEmitter` | MonoBehaviour | `HydroCraft.Water` | `com.hydrocraft.water` | 局部脉冲扰动/飞溅发射器 |
| ⚪ L3 | `WaterClock` | Static Class | `HydroCraft.Water` | `com.hydrocraft.water` | CPU 与 Shader 严格同步的全局波浪时钟 |
| ⚪ L3 | `WaterMeshBuilder` | Static Class | `HydroCraft.Water` | `com.hydrocraft.water` | Clipmap LOD 与矩形网格程序化构建器 |
| ⚪ L3 | `WaterShaderBinder` | Class | `HydroCraft.Water` | `com.hydrocraft.water` | 水面材质参数与全局常量同步器 |
| ⚪ L3 | `WaterProceduralTextures` | Static Class | `HydroCraft.Water` | `com.hydrocraft.water` | 运行时无缝细节法线/泡沫/焦散程序化纹理生成器 |
| ⚪ L3 | `WaterEditorHooks` | Static Class | `HydroCraft.Water` | `com.hydrocraft.water` | Runtime 与 Editor 解耦钩子 |

---

## 六、`com.hydrocraft.watercraft`（水上与水下载具，38 个类型）

详细字段表与签名见 [Watercraft API Reference](../packages/com.hydrocraft.watercraft/Documentation~/API_Reference.md) · [Watercraft README](../packages/com.hydrocraft.watercraft/README.md)。

| 等级 | 类型名 | 类别 | 命名空间 | 闭源 Dist 所属包 | 一句话职责 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 🟢 L1 | `WatercraftController` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 水上载具总控制器（4 层开闭管线、多船切换、复位、遥测与碰撞事件） |
| 🟢 L1 | `WatercraftHull` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体浮力与流体动力核心（Burst 水线三角形裁剪、滑行升力、搁浅与一键吃水质量标定） |
| 🟢 L1 | `PropellerThruster` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 螺旋桨推进器（固定轴/可转向舷外机/艏侧推、进速比衰减与离水空转保护） |
| 🟢 L1 | `WaterjetThruster` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 矢量喷水推进器与倒车制动斗 |
| 🟢 L1 | `RudderSurface` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 水动力舵面（含上游螺旋桨桨洗低速转向增强） |
| 🟢 L1 | `WatercraftFloodingSystem` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 物理进水与沉没系统（8 点越浪、破口渗水、触礁破损、自由液面横倾与抽水泵） |
| 🟢 L1 | `BilgeWaterRenderer` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船舱内半透明晃动积水渲染器 |
| 🟢 L1 | `AmphibiousDriveModule` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 独立式两栖轮驱子系统（陆地↔浅滩↔深水自动混合驱动） |
| 🟢 L1 | `SubmersibleBallastModule` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 潜艇压载水舱、定深 PID 自动驾驶、紧急吹除与耐压深度告警 |
| 🟢 L1 | `MooringTetherSubsystem` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 码头系泊缆绳子系统（挂靠/解缆物理弹性约束） |
| 🟢 L1 | `MooringBollard` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 码头/岸壁系缆桩标记组件 |
| 🟢 L1 | `WatercraftWaterCoupler` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体与 `WaterInteractionSystem` 的 SDF 尾浪与船首飞沫耦合器 |
| 🟢 L1 | `WatercraftPropulsionVfx` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 喷水公鸡尾、螺旋桨沸水带、侧推湍流与潜艇微气泡差异化特效 |
| 🟢 L1 | `WatercraftCameraRig` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 追随/驾驶台/自由三模式海事相机（自动同步无限海洋中心） |
| 🟢 L1 | `WatercraftKeyboardInput` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 默认可重映射船舶/潜艇键盘输入 |
| 🟢 L1 | `WatercraftTelemetryHUD` | MonoBehaviour | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 零依赖可折叠海事遥测仪表盘（航速节、吃水、进水、深度、破口触发） |
| 🔵 L2 | `WatercraftPontoon` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 多体船/双体船/浮筒点阵单个浮筒配置结构 |
| 🔵 L2 | `IWatercraftInput` | Interface | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 自定义船舶输入源接口（外设船舵/AI 领航） |
| 🔵 L2 | `IWatercraftControlModifier` | Interface | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船舶控制拦截中间件接口（打火/断电/抛锚/限速） |
| 🔵 L2 | `IWatercraftSubsystem` | Interface | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船舶物理子系统扩展接口（风帆/水翼/抛锚） |
| 🔵 L2 | `IWatercraftPropulsor` | Interface | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 自定义水下/水面推进器接口 |
| 🔵 L2 | `WatercraftControlInput` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船舶控制帧（油门、操舵、侧推、下潜/上浮、抽水、手刹、紧急吹除） |
| 🔵 L2 | `WatercraftHullTelemetry` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体实时遥测（吃水、湿表面积、排水体积、UKC 龙骨净空、横摇/纵摇与速度） |
| 🔵 L2 | `WatercraftCollisionEvent` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体碰撞/触礁事件数据 |
| 🔵 L2 | `HullBreach` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 单个船体破口定义（局部位置、面积与激活状态） |
| 🔵 L2 | `WatercraftKeyBindings` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船舶键位映射配置 |
| 🔵 L2 | `AmphibiousWheelSlot` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | `AmphibiousDriveModule` 单轮配置槽位 |
| 🔵 L2 | `MooringLine` | Class | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 单根系泊缆绳状态与参数 |
| 🔵 L2 | `WatercraftCategory` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船型预设类别（快艇、巡逻舰、两栖车、潜艇、自定义） |
| 🔵 L2 | `WatercraftHullMode` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体解算模式（网格三角形 / 浮筒点阵） |
| 🔵 L2 | `PropellerMountMode` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 螺旋桨安装方式（固定轴 / 可转向舷外机 / 横向侧推） |
| 🔵 L2 | `AmphibiousDriveMode` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 两栖模式状态 |
| 🔵 L2 | `WatercraftCameraMode` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 海事相机模式（`OrbitFollow`, `Cockpit`, `FreeInspect`） |
| 🔵 L2 | `WatercraftCollisionZone` | Enum | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 船体撞击分区（船首/船尾/左舷/右舷/龙骨） |
| ⚪ L3 | `WatercraftHullBurstSolver` | Class | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | Burst 加速水线三角形静水压强积分内核 |
| ⚪ L3 | `HullHydroParams` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | Burst 流体动力只读参数块 |
| ⚪ L3 | `HullHydroResult` | Struct | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | Burst 流体动力合力/合力矩输出块 |
| ⚪ L3 | `WatercraftHullMeshGenerator` | Static Class | `HydroCraft.Watercraft` | `com.hydrocraft.watercraft` | 标准船体与球冠浮筒程序化网格生成器 |
