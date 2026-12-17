# HydroCraft Unity 6 SDK — Precompiled UPM Distribution

本仓库为 **HydroCraft 物理仿真套件（Unity 6 / URP 17）** 的**预编译二进制 UPM 分发仓库**（同步发布至 GitHub 与 Gitee 镜像）。  
所有 C# 核心与桥接逻辑均以优化混淆后的预编译 .dll（附带完整 .xml 接口智能提示文档）形式分发，可直接通过 Unity Package Manager 拉取集成，无需编译源码。

---

## 一、核心功能包（6 个）

| 包 ID | 功能 | 必选前置包 |
| :--- | :--- | :--- |
| `com.hydrocraft.water` | 物理水体仿真、Gerstner 波浪、URP 17 RenderGraph 水下效果与焦散 | 无（自动拉取 URP/Burst/Mathematics） |
| `com.hydrocraft.watercraft` | 船舶浮力、推进、进水、两栖与潜艇动力学 | **需先安装 `com.hydrocraft.water`** |
| `com.hydrocraft.landcraft` | 陆上载具悬挂、Pacejka 轮胎、履带/双履带独立控制、吊车、拖车与绞盘 | 无（自动拉取 InputSystem） |
| `com.hydrocraft.machinery` | 物理液压系统、多连杆/伸缩油缸、驾驶室操作杆、挖掘机/吊车/推土机/自卸车 | 无（自动拉取 InputSystem） |
| `com.hydrocraft.soil` | 持久形变土壤、多层土质、车辙压实与 `TerrainExcavationPatch` 无缝地形工地 | 无（自动拉取 URP） |
| `com.hydrocraft.earthworks` | 质量守恒土方挖掘、滚推土堆、松土器、弹道倾倒、货箱装卸与 3D 土壤硬度/支起履带反馈 | **需先安装 `com.hydrocraft.soil`** |

## 二、可选跨包联动桥接包（10 个，按需添加）

| 桥接包 ID | 联动能力 | 依赖的前置包 |
| :--- | :--- | :--- |
| `com.hydrocraft.landcraft.water` | 陆上载具涉水浮力与水体交互 | `landcraft` + `water` |
| `com.hydrocraft.landcraft.watercraft` | 陆上载具两栖化升级桥接 | `landcraft` + `water` + `watercraft` + `landcraft.water` |
| `com.hydrocraft.machinery.landcraft` | 工程机械与底盘/PTO 联动 | `machinery` + `landcraft` |
| `com.hydrocraft.machinery.watercraft` | 海上工程机械与船体/AHC 联动 | `machinery` + `water` + `watercraft` |
| `com.hydrocraft.soil.landcraft` | 车轮/履带持久车辙与压实反馈 | `soil` + `landcraft` |
| `com.hydrocraft.soil.machinery` | 工程机械轻量土壤交互接口 | `soil` + `machinery` |
| `com.hydrocraft.soil.water` | 形变河床/海床深度同步至水体 | `soil` + `water` |
| `com.hydrocraft.soil.puddles` | 动态水洼与车轮飞溅水花交互 | `soil` + `landcraft` + `water` + `landcraft.water` |
| `com.hydrocraft.earthworks.machinery` | 液压工程机械与质量守恒土方系统全物理桥接 | `earthworks` + `soil` + `machinery` + `landcraft` + `machinery.landcraft` + `soil.landcraft` |
| `com.hydrocraft.soil.showcase` | 全套件联合演示构建器（仅 Editor） | 5 基础核心包 + 土壤相关 6 桥接包 |

---

## 三、快速安装（推荐编辑 `Packages/manifest.json`）

### 方式 1：GitHub 官方源

#### 仅安装 6 个核心包

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.water#v1.2.0",
    "com.hydrocraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.0",
    "com.hydrocraft.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.0",
    "com.hydrocraft.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery#v1.2.0",
    "com.hydrocraft.soil": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil#v1.2.0",
    "com.hydrocraft.earthworks": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.0"
  }
}
```

#### 安装完整套件（6 核心包 + 10 可选桥接包）

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.water#v1.2.0",
    "com.hydrocraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.0",
    "com.hydrocraft.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.0",
    "com.hydrocraft.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery#v1.2.0",
    "com.hydrocraft.soil": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil#v1.2.0",
    "com.hydrocraft.earthworks": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.0",
    "com.hydrocraft.landcraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft.water#v1.2.0",
    "com.hydrocraft.landcraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft.watercraft#v1.2.0",
    "com.hydrocraft.machinery.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery.landcraft#v1.2.0",
    "com.hydrocraft.machinery.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery.watercraft#v1.2.0",
    "com.hydrocraft.soil.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.landcraft#v1.2.0",
    "com.hydrocraft.soil.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.machinery#v1.2.0",
    "com.hydrocraft.soil.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.water#v1.2.0",
    "com.hydrocraft.soil.puddles": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.puddles#v1.2.0",
    "com.hydrocraft.earthworks.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.0",
    "com.hydrocraft.soil.showcase": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.showcase#v1.2.0"
  }
}
```

### 方式 2：Gitee 国内镜像源

#### 仅安装 6 个核心包

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.water#v1.2.0",
    "com.hydrocraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.0",
    "com.hydrocraft.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.0",
    "com.hydrocraft.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery#v1.2.0",
    "com.hydrocraft.soil": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil#v1.2.0",
    "com.hydrocraft.earthworks": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.0"
  }
}
```

#### 安装完整套件（6 核心包 + 10 可选桥接包）

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.water#v1.2.0",
    "com.hydrocraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.0",
    "com.hydrocraft.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.0",
    "com.hydrocraft.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery#v1.2.0",
    "com.hydrocraft.soil": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil#v1.2.0",
    "com.hydrocraft.earthworks": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.0",
    "com.hydrocraft.landcraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft.water#v1.2.0",
    "com.hydrocraft.landcraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft.watercraft#v1.2.0",
    "com.hydrocraft.machinery.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery.landcraft#v1.2.0",
    "com.hydrocraft.machinery.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery.watercraft#v1.2.0",
    "com.hydrocraft.soil.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.landcraft#v1.2.0",
    "com.hydrocraft.soil.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.machinery#v1.2.0",
    "com.hydrocraft.soil.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.water#v1.2.0",
    "com.hydrocraft.soil.puddles": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.puddles#v1.2.0",
    "com.hydrocraft.earthworks.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.0",
    "com.hydrocraft.soil.showcase": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.showcase#v1.2.0"
  }
}
```

> **提示**：如通过 **Window > Package Manager > + > Install package from git URL...** 逐个安装，请严格按依赖顺序先装前置核心包（如先装 `com.hydrocraft.water` 再装 `com.hydrocraft.watercraft`，先装 `com.hydrocraft.soil` 再装 `com.hydrocraft.earthworks`，以及先装核心包再装桥接包）。