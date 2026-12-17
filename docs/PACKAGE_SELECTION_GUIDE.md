# 选包与依赖指南（Package Selection & Dependency Guide）

本文帮助你根据业务需求**精确选择所需包组合**，并理清 **源码仓（自动条件编译桥接）** 与 **闭源 Dist 仓（显式独立桥接包）** 的安装区别。

---

## 一、全套件包拓扑与依赖关系

```mermaid
flowchart BT
    Water["com.hydrocraft.water<br/>写实水体"]
    Watercraft["com.hydrocraft.watercraft<br/>船舶 / 潜艇"]
    Landcraft["com.hydrocraft.landcraft<br/>轮式 / 履带 / 吊车"]
    Machinery["com.hydrocraft.machinery<br/>液压工程机械"]
    Soil["com.hydrocraft.soil<br/>可形变土壤 / TerrainPatch"]
    Earthworks["com.hydrocraft.earthworks<br/>质量守恒土方作业"]

    Watercraft -->|"强依赖"| Water
    Earthworks -->|"强依赖"| Soil

    B_LW["landcraft.water<br/>涉水浮力与进水熄火"] -.-> Landcraft
    B_LW -.-> Water
    B_LWC["landcraft.watercraft<br/>两栖车全物理切换"] -.-> Landcraft
    B_LWC -.-> Watercraft
    B_ML["machinery.landcraft<br/>工程车底盘 / PTO / 支腿锁止"] -.-> Machinery
    B_ML -.-> Landcraft
    B_MW["machinery.watercraft<br/>海上浮吊 / AHC 波浪补偿"] -.-> Machinery
    B_MW -.-> Watercraft
    B_SL["soil.landcraft<br/>车轮与履带持久车辙"] -.-> Soil
    B_SL -.-> Landcraft
    B_SM["soil.machinery<br/>轻量土壤挖填旧桥接"] -.-> Soil
    B_SM -.-> Machinery
    B_SW["soil.water<br/>可变形河床同步水深"] -.-> Soil
    B_SW -.-> Water
    B_SP["soil.puddles<br/>轮胎压水花与动态水洼"] -.-> Soil
    B_SP -.-> Landcraft
    B_SP -.-> Water
    B_EM["earthworks.machinery<br/>液压机械 ↔ 真实土方物理桥接"] -.-> Earthworks
    B_EM -.-> Machinery
    B_EM -.-> Landcraft
```

---

## 二、6 个核心包职责速览

| 核心包 ID | 命名空间 | 核心能力 | 必选前置包 |
| :--- | :--- | :--- | :--- |
| **`com.hydrocraft.water`** | `HydroCraft.Water` | 无限海洋/湖泊、CPU/GPU 同步 Gerstner 浪、Burst 批量采样、实时流场区、URP17 RenderGraph 水下效果与船体越浪挖空 | 无（自动拉取 URP / Burst / Mathematics） |
| **`com.hydrocraft.watercraft`** | `HydroCraft.Watercraft` | Burst 精确浮力、螺旋桨/喷水推进/舵面、越浪破口进水与沉没、两栖驱动、潜艇定深 PID 与系泊缆 | **`com.hydrocraft.water`** |
| **`com.hydrocraft.landcraft`** | `HydroCraft.Landcraft` | 多轴轮式/重卡/摩托车/履带车、双履带独控与自动锁止、FBX 铰接履带、驾驶室联动、挂车、绞盘、6-DOF 遥测 | 无（自动拉取 InputSystem） |
| **`com.hydrocraft.machinery`** | `HydroCraft.Machinery` | 真实 HPU 液压站、阀组流量分配、多刚体油缸/回转马达、多连杆与多节伸缩油缸、驾驶室操作杆、LMI 力矩限制器、物理支腿、AHC 卷扬 | 无（自动拉取 InputSystem） |
| **`com.hydrocraft.soil`** | `HydroCraft.Soil` | Bekker/剪切车辙高度场、多层地层土体 `SoilLayeredField`、压实与湿度、原生 Terrain 轻量化车轮模式与 `TerrainExcavationPatch` 无缝工地 | 无（自动拉取 URP） |
| **`com.hydrocraft.earthworks`** | `HydroCraft.Earthworks` | 质量守恒挖掘、推土滚堆与侧排、后置松土、弹道抛土、自卸车厢 2D 堆叠与后/侧翻卸土、3D 土壤硬度反馈与支起履带 | **`com.hydrocraft.soil`** |

---

## 三、源码模式 vs 闭源 Dist 模式：桥接包的关键差异

> [!IMPORTANT]
> 这是新手最容易踩坑的地方，请务必区分你正在拉取哪个仓库：
> - **源码仓 (`HydroCraft-Packages.git`)**：6 个核心包内置 `.asmdef` 条件编译（`versionDefines`）。只要项目里同时装了两个核心包（例如 `earthworks` + `machinery`），对应的桥接程序集会自动激活，**无需额外声明桥接包**。
> - **闭源 Dist 仓 (`HydroCraft-Packages-Dist.git` / Gitee `hydro-craft-packages-dist.git`)**：由于所有代码都已预编译为 `.dll`，不能依赖运行时条件编译，因此跨包联动被拆分为 **10 个独立可选桥接包**。你必须按需把对应的桥接包一并写入 `Packages/manifest.json`！

### 10 个闭源可选桥接包清单

| 桥接包 ID（仅 Dist 仓需要显式添加） | 提供的公开组件 / 工厂类 | 依赖前置包 |
| :--- | :--- | :--- |
| **`com.hydrocraft.earthworks.machinery`** | `MachineryEarthworksBridge`, `MachineryEarthworksRigBinder` | `earthworks`, `soil`, `machinery`, `landcraft`, `machinery.landcraft`, `soil.landcraft` |
| **`com.hydrocraft.machinery.landcraft`** | `LandcraftMachineryBridge`, `ArticulatedFrameSteering`, `LandcraftMachineryFactory` | `machinery`, `landcraft` |
| **`com.hydrocraft.machinery.watercraft`** | `WatercraftMachineryBridge`, `WatercraftMachineryFactory` | `machinery`, `water`, `watercraft` |
| **`com.hydrocraft.soil.landcraft`** | `SoilVehicleSurface`, `SoilDemoController` | `soil`, `landcraft` |
| **`com.hydrocraft.soil.machinery`** | `SoilEarthworksBridge`（基础单层土方旧接口；如已使用 `earthworks` 请优先选 `earthworks.machinery`） | `soil`, `machinery` |
| **`com.hydrocraft.soil.water`** | `SoilWaterDepthBridge`, `SoilWaterWetness` | `soil`, `water` |
| **`com.hydrocraft.soil.puddles`** | `SoilWheelWaterInteraction` | `soil`, `landcraft`, `water`, `landcraft.water` |
| **`com.hydrocraft.landcraft.water`** | `VehicleWaterFordingCoupler` | `landcraft`, `water` |
| **`com.hydrocraft.landcraft.watercraft`** | `AmphibiousLandWaterBridge` | `landcraft`, `water`, `watercraft`, `landcraft.water` |
| **`com.hydrocraft.soil.showcase`** | 仅 Editor 演示场景生成器 `SoilShowcaseBuilder` | 5 基础核心包 + 土壤相关 6 桥接包 |

---

## 四、6 套常用业务组合 `manifest.json` 模板

下述示例统一以 **`<REPO_URL>`** 与 **`#v1.2.2`** 表示仓库地址与版本标签，请按你的来源替换为以下三选一：
- **Gitee 国内闭源镜像（推荐外部用户）**：`https://gitee.com/wxhaha/hydro-craft-packages-dist.git`
- **GitHub 官方闭源 Dist**：`https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git`
- **GitHub 内部源码仓**（仅保留核心包行，删去桥接包行）：`https://github.com/Wxx-haha/HydroCraft-Packages.git`

### 组合 A：真实土方工程机械工地（推土机 / 挖掘机 / 自卸车 + 地形挖掘，最常用）

```json
{
  "dependencies": {
    "com.hydrocraft.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.machinery": "<REPO_URL>?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.soil": "<REPO_URL>?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "<REPO_URL>?path=/packages/com.hydrocraft.earthworks#v1.2.2",
    "com.hydrocraft.machinery.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.machinery.landcraft#v1.2.2",
    "com.hydrocraft.soil.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.soil.landcraft#v1.2.2",
    "com.hydrocraft.earthworks.machinery": "<REPO_URL>?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.2"
  }
}
```

### 组合 B：纯陆地载具 / 越野车辙（SUV / 重卡 / 履带车 / 摩托车 / 挂车）

```json
{
  "dependencies": {
    "com.hydrocraft.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.soil": "<REPO_URL>?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.soil.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.soil.landcraft#v1.2.2"
  }
}
```

### 组合 C：静态工程机械（固定塔吊 / 港口门机 / 液压臂台架）

```json
{
  "dependencies": {
    "com.hydrocraft.machinery": "<REPO_URL>?path=/packages/com.hydrocraft.machinery#v1.2.2"
  }
}
```

### 组合 D：海洋船舶、进水沉没与潜艇仿真

```json
{
  "dependencies": {
    "com.hydrocraft.water": "<REPO_URL>?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "<REPO_URL>?path=/packages/com.hydrocraft.watercraft#v1.2.2"
  }
}
```

### 组合 E：海上工程浮吊 / AHC 波浪补偿起重船

```json
{
  "dependencies": {
    "com.hydrocraft.water": "<REPO_URL>?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "<REPO_URL>?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.machinery": "<REPO_URL>?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.machinery.watercraft": "<REPO_URL>?path=/packages/com.hydrocraft.machinery.watercraft#v1.2.2"
  }
}
```

### 组合 F：水陆两栖载具 + 涉水泥坑水花

```json
{
  "dependencies": {
    "com.hydrocraft.water": "<REPO_URL>?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "<REPO_URL>?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.soil": "<REPO_URL>?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.landcraft.water": "<REPO_URL>?path=/packages/com.hydrocraft.landcraft.water#v1.2.2",
    "com.hydrocraft.landcraft.watercraft": "<REPO_URL>?path=/packages/com.hydrocraft.landcraft.watercraft#v1.2.2",
    "com.hydrocraft.soil.landcraft": "<REPO_URL>?path=/packages/com.hydrocraft.soil.landcraft#v1.2.2",
    "com.hydrocraft.soil.water": "<REPO_URL>?path=/packages/com.hydrocraft.soil.water#v1.2.2",
    "com.hydrocraft.soil.puddles": "<REPO_URL>?path=/packages/com.hydrocraft.soil.puddles#v1.2.2"
  }
}
```

> **提示**：通过 Package Manager GUI 的 **Install package from git URL...** 逐个安装时，请严格遵循“先装被依赖的核心包（`water` → `watercraft`；`soil` → `earthworks`），再装桥接包”的顺序；直接编辑 `manifest.json` 则可一次性原子解析。

---

## 五、通过阿里云云效 Scoped Registry 接入（支持 Version History、一键升级与自动依赖解析）

如果希望像官方包一样在 Unity Package Manager 内查看完整 **Version History**、点击 **Update** 一键升级/降级，并且安装桥接包时**自动拉取全部前置包**（无需手写长串 Git URL），请使用 Scoped Registry 方式。

> **跨设备导入必读**：由于云效私有源默认开启身份校验（未携带凭证会返回 `401 Unauthorized`），在**其他电脑**上导入时，仅配置 Unity 项目的 `Scoped Registries` **不够**，还必须在该电脑用户目录放置一次 `.upmconfig.toml`（每台电脑配一次后，本机所有 Unity 项目通用；外部设备请务必使用**只读凭证**）。

### 1. 本机配置私有源鉴权（`%USERPROFILE%\.upmconfig.toml`，每台设备仅需一次）

在 Windows 用户目录 `C:\Users\<你的用户名>\.upmconfig.toml` 中写入只读（或个人）云效凭证（注意 URL 末尾不带 `/`，且必须设置 `alwaysAuth = true`）：

```toml
[npmAuth."https://wxxhaha-cn-hangzhou.devops.aliyuncs.com/packages/api/protocol/npm/npm-registry"]
_auth = "<Base64(用户名:密码) 或换用 token = \"<_authToken>\">"
email = "your-email@example.com"
alwaysAuth = true
```

*(维护者可直接运行源码仓内的 `.\scripts\setup-upm-registry.ps1` 自动生成 `.npmrc` 与 `.upmconfig.toml`。)*

### 2. 在项目 `Packages/manifest.json` 中注册 Scoped Registry

配置后只需按 SemVer 版本号声明业务包（例如只写一个 `com.hydrocraft.earthworks.machinery`，UPM 会自动拉齐 `earthworks`、`soil`、`machinery`、`landcraft` 等全部前置依赖）：

```json
{
  "scopedRegistries": [
    {
      "name": "HydroCraft Registry",
      "url": "https://wxxhaha-cn-hangzhou.devops.aliyuncs.com/packages/api/protocol/npm/npm-registry",
      "scopes": [
        "com.hydrocraft"
      ]
    }
  ],
  "dependencies": {
    "com.hydrocraft.earthworks.machinery": "1.2.2"
  }
}
```

> 修改 `.upmconfig.toml` 后请**完全重启 Unity Editor** 生效。
