# HydroCraft 土方作业插件（`com.hydrocraft.earthworks`）

Unity 6（URP 17）真实土方作业模拟插件，构建于 `com.hydrocraft.soil` 之上，通过可选零耦合桥接程序集 `HydroCraft.Earthworks.Machinery` 无缝接入 `com.hydrocraft.machinery`。

## 核心能力

- **挖掘与倾倒（`EarthworksBucketAgent`）**：扫掠切削刃 + McKyes / Mohr-Coulomb 被动土压力切削阻力、多地层质量包回收、动态刚体质心与转动惯量同步、斗内动态土堆网格、按颗粒孔口流率与重力抛物线落土。
- **推土与侧倾分土（`EarthworksBladeAgent`）**：挡土防倒灌屏障（`SupportBlade`）、铲前滚动土棱携带与视觉波浪网格、风堆推进（`AdvanceWindrow`）、侧倾/斜角定向侧排成垄、抬铲/倒车自然脱土成堆。
- **后置松土破土（`EarthworksRipperAgent`）**：多齿扫掠原地破松原状粘聚地层（膨松隆起且严格质量守恒），显著降低二次推土与挖掘阻力。
- **自卸车装载与举升卸土（`EarthworksHaulBedAgent`）**：车厢局部 2D 落点堆叠高度网格、偏心质心与惯量注入驱动悬架下沉、满溢侧洒、液压举升超过滑移角后滑出尾门并以抛物线土流回填地面。
- **双地形模式全兼容**：同时支持多地层严格质量守恒模式（`SoilLayeredSurface`）与单层可形变地形（`MeshSoilSurface` / 原生 Unity `TerrainSoilSurface`）。
