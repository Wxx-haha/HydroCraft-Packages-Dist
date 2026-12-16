# HydroCraft Water - 运行时演示场景指南

## 30 秒快速体验（任意 Unity 6 URP 项目）

1. 打开 **`Tools > HydroCraft Water > Setup Validator`**，对未勾选的 URP 必选项（`Depth Texture`、`Opaque Texture`、`WaterUnderwaterRendererFeature`）点击 **`Fix Now`** 一键修复。
2. 运行 **`Tools > HydroCraft Water > Setup Terrain Coastal Demo`** 一键生成海湾岛屿地形、烘焙海底高度图、实时定向洋流与涡流区、支持 3D 越浪的敞口船、双吃水浮箱与运行态 HUD。
3. 在 Scene 窗口可直接拖动物体测试 512px 轮廓劈波与干涉，或点击 **Play** 进行完整交互测试！

## Play Mode 可实时测试的功能

- **6 套写实水域预设平滑过渡**：平静淡水湖、清澈浅海礁石、4 级海洋、8 级风暴海、山涧急流、浑浊商业港（支持 0–12 秒过渡时长）。
- **水域形态动态切换**：在无限海洋（`InfiniteClipmap`）与有界矩形湖泊（`BoundedRect`）之间无缝切换。
- **海水能见度与深浅下潜对比**：拖动 **`Visibility (1m–50m)`** 滑块实时观察水面透视与水下能见度变化，并点击 **`Above` / `Waterline` / `Dive (-3.5m)` / `Deep (-18m)`** 对比浅水透光与深海暗蓝微光。
- **空投不同吃水浮箱**：调节 **`Crate Draft (20%–115%)`** 滑块并点击 **`Drop Physics Crate (Splash!)`** 测试落水溅花、方形轮廓压水与双源波纹干涉。
- **Scene 实时流场编辑**：随时在 Scene 窗口移动/旋转 **`Demo_CoastalCurrent_FlowZone`** 与 **`Demo_CoveVortex_FlowZone`**，水纹与物理漂移同步生效。
- **配置 JSON 导出与还原**：一键导出当前水体状态 JSON 至剪贴板或粘贴还原。
