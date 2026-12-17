# Earthworks 多轴 FBX 装配、土壤硬度反馈与调参指南

本文针对实际工程集成中最高频的三类深度问题提供标准操作说明：**非标准 FBX 局部坐标系适配**、**土壤硬度与支起履带调优**、以及**质量守恒与性能边界**。

---

## 一、如何适配任意朝向的 FBX 推土铲、挖斗与自卸货箱（支持全部 24 种正交朝向）

美术导出的 FBX 模型局部轴未必符合 Unity 标准的 `+X` 右 / `+Y` 上 / `+Z` 前。自 `v1.2.0` 起，所有工具与视觉网格均支持自由指定局部轴并自动推导行列式 `+1` 正交基底（保证法线永不翻转）：

### 1. 推土铲（`DozerBladeTool` / `EarthworksBladeAgent`）
- **`localWidthAxis`**：沿铲刃从左端指向右端的单位向量（如 `Vector3.right`，或旋转 90° 的 FBX 设为 `Vector3.back`）。
- **`localAttackAxis`**：铲面朝前推土的方向（如 `Vector3.forward`，或 `+X` 朝前的 FBX 设为 `Vector3.right`）。
- **`localUpAxis`**：铲板垂直向上的方向（默认 `Vector3.up`）。
- 验证方式：进入 Play Mode 后检查 `bladeAgent.WaveVisual.LocalForwardAxis` 应指向铲面正前方，推土土浪网格应严格位于铲刀前方而非穿到铲背。

### 2. 挖掘机 / 装载机挖斗（`ExcavatorBucketTool` / `EarthworksBucketAgent`）
- **`localWidthAxis`**：斗齿排布的宽度方向（默认 `Vector3.right`）。
- **`localAttackAxis`**：斗齿切削前进 / 开口唇口所在方向（反铲挖机通常为 `Vector3.back`，正铲/装载机为 `Vector3.forward`，任意旋转 FBX 可设 `Vector3.right` 等）。
- **`localOpeningAxis`**：满斗平放时指向天空的开口法线方向（默认 `Vector3.up`）。
- **`localInterior`**：以挖斗本地坐标标定的内部装土容腔 `Bounds`。
- **自动 9 点钢背承压探针**：`EarthworksBucketAgent` 会自动沿 `-localAttackAxis`（钢背）与 `-localOpeningAxis`（斗底）在容腔外侧偏移 `Clamp(Min(halfUp, halfMouth)*0.22, 0.03, 0.12)` 米布置 9 个探针；若挖斗为异形窄斗或超大型矿斗，可直接拖入自定义子节点至 `customHullProbes` 或设置 `hullSkinThicknessOverrideM`。

### 3. 自卸车货箱（`DumpBedTool` / `EarthworksHaulBedAgent`）
- **`localUpAxis`**：货箱装土开口朝向（默认 `Vector3.up`）。
- **`localDischargeAxis`**：倾翻时泥土滑出的出料口方向：
  - 后翻自卸车：`Vector3.back` (`0, 0, -1`)
  - 前翻翻斗车：`Vector3.forward` (`0, 0, 1`)
  - 右侧翻自卸车：`Vector3.right` (`1, 0, 0`)
  - 左侧翻自卸车：`Vector3.left` (`-1, 0, 0`)
- **`localTailgateLip`**：出料门底边中点局部坐标（抛土粒子与质量包从此线段流出）。

---

## 二、3D 土壤硬度反馈、液压溢流与支起履带调优

### 1. 土壤硬度梯度设定（`SoilMaterialProfile.excavationHardness`）
在多层地层资产 `SoilStratigraphyProfile` 中，为每层材质配置差异化硬度即可形成真实的“松土轻快 → 硬黏土憋压 → 基岩刚性硬止”手感：

| 地层类型 | 推荐 `excavationHardness` | 推荐 `cohesionKpa` | 典型操作反馈 |
| :--- | :---: | :---: | :--- |
| 已松土 / 刚回填松砂 | `0.55 – 0.80` | `1.5 – 4.0` | 铲刀/挖斗轻松切入，阻力小 |
| 表土 / 沙壤土 | `0.75 – 1.15` | `3.0 – 6.0` | 正常满斗挖掘，推土稳贴地面不翘头 |
| 密实红黏土 / 硬土层 | `1.70 – 2.10` | `12.0 – 18.0` | 油压攀升明显，收斗强压可平稳支起前履带，建议先用松土器破松 |
| 致密砂砾 / 风化岩 | `2.30 – 2.80` | `20.0 – 35.0` | 挖掘阻力极大，接近溢流阀阈值 |
| 底部基岩（`bedrock`） | `8.0 – 10.0` | `50.0 – 80.0` | 触发 `bedrockHardStop`，油缸 350 bar 溢流停止继续下穿 |

### 2. 单机级调优（`MachineryEarthworksRigBinder`）
无需修改全局 `EarthworksConfig`，在具体机械根节点挂 `MachineryEarthworksRigBinder` 即可针对不同吨位与机型单独微调：
- **微型挖掘机（1–5 吨）**：保持默认即可——`MachineryEarthworksBridge` 按 `carrierTotalMassKg` 自动缩放承载反力上限，且 `EarthworksTelemetryHUD` 按无量纲车重比 `carrierSupportWeightRatio > 0.24f` 显示 `[支撑抬升]`。
- **重型矿用推土机（40–100 吨）**：提高 `overrideBladeWedgeCapacityM3`（最高支持 `18 m³`），可按需下调 `overrideMaxTrackJackUpTiltDeg`（如 `10°`）限制最大仰角。
- **高粘性湿土自卸车**：提高 `dumpBedSlidingAngleDeg`（如 `28°–32°`）使车厢需要举升更高才开始滑落卸土。

---

## 三、质量守恒审计与性能建议

1. **实时质量守恒核验**：随时调用 `EarthworksWorldCoordinator.Instance.AuditWorldMass()`，在多层 `SoilLayeredSurface` 模式下 `conservationErrorKg` 恒定保持在 `±0.05 kg` 以内（常规为 `+0.0000 kg`）。
2. **推荐网格分辨率**：`MeshSoilSurface` / `TerrainExcavationPatch` 推荐格距 **`0.10 – 0.16 m/格`**、`chunkCells = 32`；单块工地推荐尺寸 `18m × 28m` ~ `32m × 48m`，如需大范围多工地作业可在同一 Unity Terrain 上放置多个独立 `TerrainExcavationPatch`。
3. **静止零漂移**：推土停止或挖斗松手后，地面与滚动土堆保持静止不产生额外鼓包或抖动。
