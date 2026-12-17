# HydroCraft Landcraft (`com.hydrocraft.landcraft` v1.2.1)

面向 **Unity 6 + URP 17** 的独立、零强制依赖**真实物理陆上载具动力学插件**（轮式 / 多轴重卡 / 履带车与双履带独控 / 美术 FBX 铰接履带 / 驾驶室联动 / 摩托车 / 工程吊车与支腿 / 铰接挂车 / 越野绞盘），支持可选零耦合接入 `Soil`（车辙）、`Machinery`（工程车底盘与 PTO）、`Water`（涉水熄火）与 `Watercraft`（水陆两栖全物理切换）。

> **深度文档直达**：
> - **[完整 API 参考手册（65 个公开类型全量字段与遥测）](Documentation~/API_Reference.md)**
> - **[自定义车辆、FBX 铰接履带、双履带独控与驾驶室装配指南](Documentation~/Vehicle_And_Track_Rigging_Guide.md)**
> - **[全套件 7 大实战配方](../../docs/SCENARIO_RECIPES.md)** · **[选包指南](../../docs/PACKAGE_SELECTION_GUIDE.md)**

---

## 一、核心能力一览

| 模块 | 核心组件 | 亮点特性 |
| :--- | :--- | :--- |
| **多子步悬架与轮胎** | `LandVehicleController`、`VehicleWheelUnit`、`VehicleAxleGroup` | 6 子步 SphereCast 悬架、Pacejka 纵/侧向摩擦圆、阿克曼转向、防倾杆、手刹甩尾漂移与一键 `Auto-Tune Wheel Suspensions` |
| **动力与传动** | `EngineModule`、`TransmissionModule`、`VehicleElectronicAssists` | 燃油机拟真盘车点火状态机（`Off→Cranking→Running`）与纯电直驱、AT `P/R/N/D/L`+怠速蠕行、MT 自由直选挡、2H/4H/4L 分动箱、差速锁、ABS/TCS/ESC/坡道起步 |
| **履带与双履带独控** | `TrackedChassisModule`、`ArticulatedMeshTrackBelt`、`ProceduralTrackBelt` | 支持 `WASD` 与 **`IndependentDualTrack` 左右履带独立控制**（`Tab` 运行时秒切）+ 现代静液压单边驱动自动锁止另一侧履带；原生驱动美术 FBX 铰接履带板与负重轮跳动贴合 |
| **驾驶室联动** | `VehicleCockpitControlDriver` | 零代码驱动方向盘、踏板、换挡杆、左右履带双操纵杆与 18 项仪表信号 |
| **特种扩展与涉水** | `MotorcycleBalanceModule`、`TrailerHitchSubsystem`、`VehicleWinchSubsystem`、`OutriggerStabilizerSubsystem`、`ArticulatedCraneArmSubsystem`、`VehicleWaterFordingCoupler`、`AmphibiousLandWaterBridge` | 摩托车压弯平衡、重卡物理挂摘挂车、越野绞盘、普通车涉水进气淹没熄火、两栖车陆水无缝切换 |
| **工业级业务接口** | `IVehicleInput`、`IVehicleControlModifier`、`IVehicleSubsystem`、`VehicleTelemetry`、`RemoteVisualProxyMode` | 6-DOF 运动平台三轴 G 值、方向盘自回正力矩、碰撞分区事件与双主机联机视觉代理 |

---

## 二、快速体验与常用键位

1. **综合试车场**：**`Tools > HydroCraft Landcraft > Create Proving Ground Demo Scene`**（按 `1–6` 切换 4×4 SUV、6×6 重卡+挂车、纯电轿车、履带车、摩托车、工程吊车）
2. **Unity Terrain 越野演示**：**`Tools > HydroCraft Landcraft > Create Terrain Off-Road Demo Scene`**（自动按 Terrain 图层名切换草/砂/泥/沙/岩/雪物理）
3. **32 项自动化自检**：`Tools > HydroCraft Landcraft > Advanced > Run All Self-Diagnostics (32 Tests)`

### 默认驾驶键位
- **`W / S`、`A / D`**（或方向键）：油门/刹车倒车、转向（履带车静止原地中心转向）
- **`Tab`（履带车）**：实时切换 **`WASD` 模式 ↔ 双履带独立控制模式**（双履带模式：`W / S` 控制左履带，`E / D` 或 `↑ / ↓` 控制右履带；单边操作自动锁止空闲履带）
- **`Space`** 手刹 · **`I`** 点火启停 · **`Q / E`** 手动升降挡 · **`K`** 分动箱 `2H/4H/4L` · **`L`** 差速锁 · **`U`** 挂摘挂车 · **`Z / X`** 绞盘收放 · **`O`** 支腿 · **`F / B / V`** 灯光与视角

---

## 三、最小 C# 业务对接示例

```csharp
using HydroCraft.Landcraft;
using UnityEngine;

public sealed class TrackedTeleopBridge : MonoBehaviour
{
    public LandVehicleController crawler;

    private void Awake()
    {
        crawler.AutoAddDefaultKeyboardInput = false;
        if (crawler.TrackedChassis != null)
            crawler.TrackedChassis.LockIdleTrackOnSingleSideDrive = true;
    }

    private void FixedUpdate()
    {
        var cmd = VehicleControlInput.Zero;
        cmd.useIndependentTracks = true;
        cmd.leftTrack = 0.8f;   // 仅左履带前进 -> 右履带自动锁止实现精准单边枢轴转向
        cmd.rightTrack = 0.0f;
        crawler.InjectControlInput(in cmd);
    }
}
```
