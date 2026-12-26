# Mihomo&Tailscale-Core

[English](README.en.md)

Mihomo&Tailscale-Core 为 Windows 和 Android 提供完整客户端。两端共用 Mihomo/Tailscale 核心。安装后可直接导入配置并完成系统授权。

Windows 1.0.9 修复覆盖安装时误报“已有服务指向其他位置”的问题。安装器现在识别 ProgramData 下的标准 bin 目录，并继续校验服务文件。 Windows 1.0.2 至 1.0.8 默认路径可覆盖升级。请先从托盘退出，保留应用和数据。

## 正式下载

| 下载 | 版本 |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/ClashMeta-T-2.11.42-arm64-v8a.apk) | 2.11.42 |
| [Windows x64 统一安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/ClashVerge-T-1.0.9-x64-setup.exe) | 1.0.9 |
| [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash 旁路由核心 x86_64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash 增强管理模块](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/openclash-2.0.8) | 2.0.8 |

**已初始化 2.x 的旁路由**可在增强管理页点击「检查并更新模块」。增强通道独立发布，只维护管理模块和增强核心。官方插件请在 OpenClash 原生页面更新。

GitHub 的 Latest 标记跟随主线版本（v1.0.12）。主线附件中的通用模块 1.2.1 已冻结，仅供历史兼容。请勿用它覆盖 2.x，也不要用 2.x 包直接升级 1.x。

[版本资料](docs/releases/v1.0.12/README.md)

Windows 客户端基于 Clash Verge Rev。Android 客户端基于 ClashMetaForAndroid，并整合 ClashMeta-T 的 Android 适配。本项目为独立第三方发行。

## 项目维护

[上游检查与发版维护](docs/MAINTENANCE.md) · [发版附件规范](docs/MAINTENANCE.md#发版附件与版本资料)

[日常更新与正式发布规程](RELEASE-PROCESS.md)
