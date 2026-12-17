# Unity Terrain 无缝嵌合工地与多地层深度指南

本文阐明在大型 Unity Terrain 世界中实现高帧率真实土方挖掘的工程最佳实践，以及多层地层剖面配置与车轮交互细节。

---

## 一、为什么大场景必须用 `TerrainExcavationPatch` 混合架构？

原生 Unity `TerrainData` 的底层碰撞体是整张 `PxHeightField`：哪怕只修改 4×4 个高度点，调用 `TerrainData.SyncHeightmap()` 仍会在 CPU 主线程重算整块地形物理碰撞，且叠加 `SetAlphamaps()` 触发 Basemap 重烘，导致大地图实时推土帧率暴跌至 10 FPS 以下。

HydroCraft 采用工业界标准的**双层混合架构**：
1. **外围整张 Unity Terrain（平方公里级）**：挂载 `TerrainSoilSurface` + `SoilVehicleSurface`，保持 `allowEarthworksExcavation = false` 并勾选 **`wheelPhysicsOnly = true`**——零高度图/贴图修改开销（实测 `< 0.8 ms`），但所有车辆仍享受完整的软土抓地力、滚阻与泥泞物理反馈。
2. **工地核心区（`TerrainExcavationPatch`）**：在任意需要开挖/推土的作业区域放置 `TerrainExcavationPatch`，它内含局部高精分块 `MeshSoilSurface`（如 `18m × 28m`，格距 `0.125 m`）与 `SoilLayeredSurface`。
   - **编辑期烘焙**：按世界边界精确采样宿主 `Terrain` 对应子矩形的真实高度起伏，并添加外圈微抬防 Z-Fighting 搭接裙边（`terrainCollarBiasMeters` / `terrainCollarWidthMeters`）。
   - **运行期自动打洞**：进入 Play Mode 自动克隆共享 `WorkingTerrainData`（支持同一 Terrain 上放置多个独立工地，引用计数管理），并调用 `TerrainData.SetHoles` 精准挖空工地内部，车辆驶过 Terrain ↔ Patch 接缝 12/12 负重轮稳贴无黑缝。
   - **退出 100% 无损还原**：`OnDisable` 自动将原 `TerrainData` 与 `TerrainCollider.terrainData` 还原，磁盘原资产零残留孔洞（`residualHoles = 0`）。

---

## 二、标准配置流程（6 步）

1. 在场景原有 `Terrain` 上挂载 `TerrainSoilSurface` 与 `SoilVehicleSurface`：
   - 指定 `materialProfile`（如外围沙土或草地）；
   - 设置 `wheelPhysicsOnly = true`、`allowEarthworksExcavation = false`。
2. 选中该 `Terrain`，执行菜单 **`Tools > HydroCraft Soil > Create Excavation Patch On Selected Terrain`**。
3. 拖动生成的 `TerrainExcavationPatch` 到作业区中心，调整：
   - `patchSize`（例如 `(20, 28)`）；
   - `MeshSoilSurface.resolutionX / resolutionZ`（建议 `size / 0.125 + 1`，如 `161 × 225`，`chunkCells = 32`）。
4. 在 `TerrainExcavationPatch` Inspector 点击 **`Bake Patch Mesh & Sync To Terrain`**（将分块网格持久化保存至场景资产目录，避免 Play Mode 临时生成）。
5. 为工地添加多层土质：在同一物体挂载 `SoilLayeredSurface`，指定 `SoilStratigraphyProfile` 资产，并挂载 `SoilVehicleSurface`（使车轮/履带在工地内同样产生真实车辙）。
6. 确保场景存在 `EarthworksWorldCoordinator`（及 `MachineryEarthworksBridge`），点击 Play 即可流畅推土/挖土，帧率与独立网格完全一致。

---

## 三、多地层剖面设计（`SoilStratigraphyProfile`）

通过 `Create > HydroCraft Soil > Stratigraphy` 创建地层剖面：
- **`layers[0]`（表层，例如黑土/草皮）**：厚度 `0.25–0.40 m`，`excavationHardness = 0.70–0.90`，`sourceId = 1`；
- **`layers[1]`（中层，例如红黏土/硬黏土）**：厚度 `0.50–0.80 m`，`excavationHardness = 1.75–2.00`，`sourceId = 2`；
- **`bedrock`（底部基岩）**：不可穿透硬底板，`excavationHardness = 10.0`。
- 使用 `SoilLayeredGround.shader` 材质时，挖穿表土后坑底自动平滑过渡显示下层红黏土与碎石，推土或装车卸下的混合土包也会按真实质量比例呈现混合土色。

---

## 四、重叠路由与查询优先级

`DeformableSoilSurface.FindAt` 与 `FindSurfaceAt` 自动遵循以下规则：
- `MeshSoilSurface.OverlapPriority = 10` > `TerrainSoilSurface.OverlapPriority = 0`；
- 当车辆或工具位于 `TerrainExcavationPatch` 范围内时，自动命中高精 `MeshSoilSurface`；驶出工地边缘后自动无缝回落至外围 `TerrainSoilSurface`。
- `EarthworksWorldCoordinator` 仅注册 `SupportsEarthworksExcavation == true` 的表面，因此外围 `wheelPhysicsOnly` 的大地形永远不会被误挖。
