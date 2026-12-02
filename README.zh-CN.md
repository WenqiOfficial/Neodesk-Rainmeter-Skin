# NeoDesk Rainmeter 皮肤

[English](README.md) | [简体中文](README.zh-CN.md)

[![Release](https://img.shields.io/github/v/release/WenqiOfficial/Neodesk-Rainmeter-Skin?style=flat-square)](https://github.com/WenqiOfficial/Neodesk-Rainmeter-Skin/releases)
[![License](https://img.shields.io/github/license/WenqiOfficial/Neodesk-Rainmeter-Skin?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows-blue?style=flat-square)](#)

NeoDesk 是一套为 Windows 设计的紧凑型 Rainmeter 皮肤，包含时钟、问候卡片、网络状态、系统监控和 121 段音频可视化器，整体采用统一的深色卡片风格。

NeoDesk 使用 **OPPO Sans 4.0**。发布包内含官方原版字体，版权声明和字体许可位于皮肤目录的 `@Resources/Fonts/LICENSE-OPPO-Sans-4.0`。

## 界面截图

截图由 Rainmeter 实际渲染，使用示例数据展示五个组件的组合效果。

![NeoDesk 总览，左侧是时钟和问候卡片，右侧是系统和网络监控，下方是音频可视化](docs/screenshots/overview.png)

### 系统与网络监控

![系统卡片显示 CPU、内存和 Intel 与 NVIDIA 双显卡占用，网络卡片显示 Wi-Fi 信号、IP 地址和实时网速](docs/screenshots/monitoring.png)

### 音频可视化

![白色音频频谱及下方的半透明倒影](docs/screenshots/visualizer.png)

## 功能

- **System** — CPU 占用率与实时频率、内存物理/提交占用，以及自动检测的显卡占用率和按品牌分色的共享进度条。
- **Clock** — 居中的大号时间和日期卡片。
- **Network** — SSID、信号强度、内网 IP、公网 IP 和实时网速。
- **Greeting** — 按时段问候、Windows 账户头像和随机句子。
- **Visualizer** — 121 段音频可视化器，支持反射开关和左右声道变体。

## 环境要求

- Windows 10 1709 或更高。
- Rainmeter 4.5 或更高。
- 无需额外安装第三方 Rainmeter 插件。

## 安装

1. 从 [releases](https://github.com/WenqiOfficial/Neodesk-Rainmeter-Skin/releases) 下载最新的 `NeoDesk_<version>.rmskin`。
2. 双击 `.rmskin` 文件通过 Rainmeter 安装。手动安装时，将发布 ZIP 中的 `NeoDesk` 文件夹解压到 Rainmeter 的 `Skins` 目录。
3. 刷新 Rainmeter 并启用你需要的布局。

详细说明见 [docs/INSTALL.md](docs/INSTALL.md)。

## 构建

```powershell
.\build.ps1
```

默认会生成类似 `NeoDesk_dev+202610082045.zip` 的开发包。

构建发布包：

```powershell
.\build.ps1 -Release 1.2.3
```

输出位置：

- `dist\NeoDesk_<version>.zip`
- `dist\NeoDesk_<version>.zip.sha256`
- `dist\NeoDesk_<version>.rmskin`
- `dist\NeoDesk_<version>.rmskin.sha256`

详见 [docs/BUILD.md](docs/BUILD.md)。

## 发布

推送 `v1.2.3` 这类 tag 后，GitHub Actions 会自动：

1. 构建皮肤包。
2. 从 `CHANGELOG.md` 生成 release 内容。
3. 发布 GitHub Release 并附带 zip、`.rmskin` 和校验文件。

## 项目结构

```text
NeoDesk/
  @Resources/
    Fonts/
    Images/
    Language/
    Scripts/
    Text/
    Theme/
  Clock/
  Greeting/
  Network/
  System/
  Visualizer/
  Visualizer_L/
  Visualizer_R/
```

更多结构说明见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

## 文档

- [安装与配置](docs/INSTALL.md)
- [构建与发布](docs/BUILD.md)
- [架构说明](docs/ARCHITECTURE.md)
- [GPU 统计口径](docs/GPU_METRICS.md)
- [致谢](docs/CREDITS.md)

## 许可证

MIT，见 [LICENSE](LICENSE)。
