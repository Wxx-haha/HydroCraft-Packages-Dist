# HydroCraft Unity 6 SDK — Precompiled UPM Distribution (GitHub 官方独立分发源)

本仓库为 **HydroCraft 物理仿真套件（Unity 6 / URP 17）** 的**预编译二进制 UPM 分发仓库**（GitHub 官方独立分发源，各包 `package.json` 内的文档与更新日志链接均原生指向本仓库）。  
所有 C# 核心与桥接逻辑均以优化混淆后的预编译 .dll（附带完整 .xml 接口智能提示文档）形式分发，可直接通过 Unity Package Manager 拉取集成，无需编译源码。

> **开发与 API 文档入口（强烈推荐先读）**：
> - **[文档总地图 docs/INDEX.md](docs/INDEX.md)** — 5 秒按业务目标定位对应指南
> - **[选包与依赖指南 docs/PACKAGE_SELECTION_GUIDE.md](docs/PACKAGE_SELECTION_GUIDE.md)** — 6 套开箱即用组合模板与 Dist 桥接包说明
> - **[7 大端到端实战配方 docs/SCENARIO_RECIPES.md](docs/SCENARIO_RECIPES.md)** — FBX 推土机 / 挖掘机 / 自卸车 / Terrain 无缝工地 / 船舶潜艇 / 外设 AI
> - **[全套件 283 个公开 API 总目录 docs/API_CATALOG.md](docs/API_CATALOG.md)** — L1/L2/L3 分层速查表
> - **[常见问题与排障 docs/TROUBLESHOOTING_FAQ.md](docs/TROUBLESHOOTING_FAQ.md)** — 15+ 高频避坑手册

---

## 一、核心功能包（6 个，均内嵌 Documentation~/ 完整 API 参考）

| 包 ID | 功能 | 必选前置包 | 包内文档 |
| :--- | :--- | :--- | :--- |
| [`com.hydrocraft.water`](packages/com.hydrocraft.water/README.md) | 物理水体仿真、Gerstner 波浪、URP 17 RenderGraph 水下效果与焦散 | 无（自动拉取 URP/Burst/Mathematics） | [API Reference](packages/com.hydrocraft.water/Documentation~/API_Reference.md) |
| [`com.hydrocraft.watercraft`](packages/com.hydrocraft.watercraft/README.md) | 船舶浮力、推进、进水、两栖与潜艇动力学 | **需先安装 `com.hydrocraft.water`** | [API Reference](packages/com.hydrocraft.watercraft/Documentation~/API_Reference.md) |
| [`com.hydrocraft.landcraft`](packages/com.hydrocraft.landcraft/README.md) | 陆上载具悬挂、Pacejka 轮胎、履带/双履带独立控制、吊车、拖车与绞盘 | 无（自动拉取 InputSystem） | [API Reference](packages/com.hydrocraft.landcraft/Documentation~/API_Reference.md) |
| [`com.hydrocraft.machinery`](packages/com.hydrocraft.machinery/README.md) | 物理液压系统、多连杆/伸缩油缸、驾驶室操作杆、挖掘机/吊车/推土机/自卸车 | 无（自动拉取 InputSystem） | [API Reference](packages/com.hydrocraft.machinery/Documentation~/API_Reference.md) |
| [`com.hydrocraft.soil`](packages/com.hydrocraft.soil/README.md) | 持久形变土壤、多层土质、车辙压实与 `TerrainExcavationPatch` 无缝地形工地 | 无（自动拉取 URP） | [API Reference](packages/com.hydrocraft.soil/Documentation~/API_Reference.md) |
| [`com.hydrocraft.earthworks`](packages/com.hydrocraft.earthworks/README.md) | 质量守恒土方挖掘、滚推土堆、松土器、弹道倾倒、货箱装卸与 3D 土壤硬度/支起履带反馈 | **需先安装 `com.hydrocraft.soil`** | [API Reference](packages/com.hydrocraft.earthworks/Documentation~/API_Reference.md) |

## 二、可选跨包联动桥接包（10 个，闭源模式按需显式添加）

| 桥接包 ID | 联动能力 | 依赖的前置包 |
| :--- | :--- | :--- |
| [`com.hydrocraft.landcraft.water`](packages/com.hydrocraft.landcraft.water/README.md) | 陆上载具涉水浮力与水体交互 | `landcraft` + `water` |
| [`com.hydrocraft.landcraft.watercraft`](packages/com.hydrocraft.landcraft.watercraft/README.md) | 陆上载具两栖化升级桥接 | `landcraft` + `water` + `watercraft` + `landcraft.water` |
| [`com.hydrocraft.machinery.landcraft`](packages/com.hydrocraft.machinery.landcraft/README.md) | 工程机械与底盘/PTO 联动 | `machinery` + `landcraft` |
| [`com.hydrocraft.machinery.watercraft`](packages/com.hydrocraft.machinery.watercraft/README.md) | 海上工程机械与船体/AHC 联动 | `machinery` + `water` + `watercraft` |
| [`com.hydrocraft.soil.landcraft`](packages/com.hydrocraft.soil.landcraft/README.md) | 车轮/履带持久车辙与压实反馈 | `soil` + `landcraft` |
| [`com.hydrocraft.soil.machinery`](packages/com.hydrocraft.soil.machinery/README.md) | 工程机械轻量土壤交互接口 | `soil` + `machinery` |
| [`com.hydrocraft.soil.water`](packages/com.hydrocraft.soil.water/README.md) | 形变河床/海床深度同步至水体 | `soil` + `water` |
| [`com.hydrocraft.soil.puddles`](packages/com.hydrocraft.soil.puddles/README.md) | 动态水洼与车轮飞溅水花交互 | `soil` + `landcraft` + `water` + `landcraft.water` |
| [`com.hydrocraft.earthworks.machinery`](packages/com.hydrocraft.earthworks.machinery/README.md) | 液压工程机械与质量守恒土方系统全物理桥接 | `earthworks` + `soil` + `machinery` + `landcraft` + `machinery.landcraft` + `soil.landcraft` |
| [`com.hydrocraft.soil.showcase`](packages/com.hydrocraft.soil.showcase/README.md) | 全套件联合演示构建器（仅 Editor） | 5 基础核心包 + 土壤相关 6 桥接包 |

---

## 三、快速安装（推荐编辑 `Packages/manifest.json`）

### 方式 1（推荐）：阿里云云效 Scoped Registry（支持 `Version History`、一键升级与自动依赖解析）

> **跨设备导入须知**：本私有源开启了身份鉴权（未鉴权访问返回 `401`）。在**每台新电脑**上首次使用时，必须同时完成 **第 1 步（本机鉴权文件，每台设备配一次即可）** 与 **第 2 步（项目 Scoped Registry 配置）**，仅配 Unity 里的 Scoped Registries 会报 `401 Unauthorized`。

#### 第 1 步：在目标电脑配置本机凭证 `.upmconfig.toml`（每台电脑仅需配置一次）

- **Windows 路径**：`C:\Users\<你的用户名>\.upmconfig.toml`（注意不要带 `.txt` 后缀）
- **macOS / Linux 路径**：`~/.upmconfig.toml`

写入以下内容（强烈建议向管理员索取**只读凭证**，不要在外部设备使用管理员发布账号）：

```toml
[npmAuth."https://wxxhaha-cn-hangzhou.devops.aliyuncs.com/packages/api/protocol/npm/npm-registry"]
_auth = "<由管理员提供的只读凭证 Base64（若使用 Token 模式则改写为 token = \"...\"）>"
email = "your-email@example.com"
alwaysAuth = true
```

> **关键检查**：URL 末尾**不要带 `/`**，且必须包含 `alwaysAuth = true`。

#### 第 2 步：在 Unity 项目中配置 Scoped Registry

在 Unity 菜单 **Edit > Project Settings > Package Manager > Scoped Registries** 点 `+` 新增：
- **Name**：`HydroCraft Registry`
- **URL**：`https://wxxhaha-cn-hangzhou.devops.aliyuncs.com/packages/api/protocol/npm/npm-registry`
- **Scope(s)**：`com.hydrocraft`

或直接编辑项目 `Packages/manifest.json`（安装桥接包时 UPM 会**自动拉齐全部前置依赖包**，无需手写长列表）：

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
    "com.hydrocraft.water": "1.2.2",
    "com.hydrocraft.watercraft": "1.2.2",
    "com.hydrocraft.landcraft": "1.2.2",
    "com.hydrocraft.machinery": "1.2.2",
    "com.hydrocraft.soil": "1.2.2",
    "com.hydrocraft.earthworks": "1.2.2"
  }
}
```

#### 第 3 步：完全重启 Unity Editor

Unity 仅在启动时加载 `.upmconfig.toml`。重启后打开 **Window > Package Manager**：
- 可通过左上角 **+ > Add package by name...** 输入包名（如 `com.hydrocraft.water` 或 `com.hydrocraft.earthworks.machinery`）直接安装；
- 安装后选中包即可查看完整 **Version History** 并使用 **Update** 按钮一键升降版本。

---

### 方式 2：通过 Git URL 安装（不支持 `Version History` 多版本列表）

### GitHub 官方 Git 源

#### 仅安装 6 个核心包

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.soil": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.2"
  }
}
```

#### 安装完整套件（6 核心包 + 10 可选桥接包）

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.soil": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.2",
    "com.hydrocraft.landcraft.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft.water#v1.2.2",
    "com.hydrocraft.landcraft.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.landcraft.watercraft#v1.2.2",
    "com.hydrocraft.machinery.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery.landcraft#v1.2.2",
    "com.hydrocraft.machinery.watercraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.machinery.watercraft#v1.2.2",
    "com.hydrocraft.soil.landcraft": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.landcraft#v1.2.2",
    "com.hydrocraft.soil.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.machinery#v1.2.2",
    "com.hydrocraft.soil.water": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.water#v1.2.2",
    "com.hydrocraft.soil.puddles": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.puddles#v1.2.2",
    "com.hydrocraft.earthworks.machinery": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.2",
    "com.hydrocraft.soil.showcase": "https://github.com/Wxx-haha/HydroCraft-Packages-Dist.git?path=/packages/com.hydrocraft.soil.showcase#v1.2.2"
  }
}
```

### Gitee 国内 Git 镜像源

#### 仅安装 6 个核心包

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.soil": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.2"
  }
}
```

#### 安装完整套件（6 核心包 + 10 可选桥接包）

```json
{
  "dependencies": {
    "com.hydrocraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.water#v1.2.2",
    "com.hydrocraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.watercraft#v1.2.2",
    "com.hydrocraft.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft#v1.2.2",
    "com.hydrocraft.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery#v1.2.2",
    "com.hydrocraft.soil": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil#v1.2.2",
    "com.hydrocraft.earthworks": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks#v1.2.2",
    "com.hydrocraft.landcraft.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft.water#v1.2.2",
    "com.hydrocraft.landcraft.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.landcraft.watercraft#v1.2.2",
    "com.hydrocraft.machinery.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery.landcraft#v1.2.2",
    "com.hydrocraft.machinery.watercraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.machinery.watercraft#v1.2.2",
    "com.hydrocraft.soil.landcraft": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.landcraft#v1.2.2",
    "com.hydrocraft.soil.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.machinery#v1.2.2",
    "com.hydrocraft.soil.water": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.water#v1.2.2",
    "com.hydrocraft.soil.puddles": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.puddles#v1.2.2",
    "com.hydrocraft.earthworks.machinery": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.earthworks.machinery#v1.2.2",
    "com.hydrocraft.soil.showcase": "https://gitee.com/wxhaha/hydro-craft-packages-dist.git?path=/packages/com.hydrocraft.soil.showcase#v1.2.2"
  }
}
```

> **提示**：如通过 **Window > Package Manager > + > Install package from git URL...** 逐个安装，请严格按依赖顺序先装前置核心包（如先装 `com.hydrocraft.water` 再装 `com.hydrocraft.watercraft`，先装 `com.hydrocraft.soil` 再装 `com.hydrocraft.earthworks`，以及先装核心包再装桥接包）。