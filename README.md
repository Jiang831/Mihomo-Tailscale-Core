# Mihomo&Tailscale-Core

[English](README.en.md)

Mihomo&Tailscale-Core 为 Windows 和 Android 提供完整客户端。两端共用 Mihomo/Tailscale 核心。安装后可直接导入配置并完成系统授权。

Windows 1.0.9 修复覆盖安装时误报“已有服务指向其他位置”的问题。安装器现在识别 ProgramData 下的标准 bin 目录，并继续校验服务文件。 Windows 1.0.2 至 1.0.8 默认路径可覆盖升级。请先从托盘退出，保留应用和数据。

## 正式下载

| 下载 | 版本 |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.15/ClashMeta-T-2.11.42-arm64-v8a.apk) | 2.11.42 |
| [Windows x64 统一安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.15/ClashVerge-T-1.0.9-x64-setup.exe) | 1.0.9 |
| [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.15/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash 旁路由核心 x86_64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.15/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash 增强管理模块](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.15/luci-app-mt-openclash_2.0.10_all.ipk) | 2.0.10 |

**统一发行版 v1.0.15** 包含以上五件成品。与 v1.0.14 相比仅替换管理模块，已安装的同版客户端和核心无需重装。

**增强模块仅限已初始化的 2.x 旁路由。** 请在增强管理页使用签名更新源检查更新。1.x 和未初始化设备请勿安装。2.0.8 请先通过签名源升级。2.0.9 起自动模式优先使用签名源，不可用时转到 GitHub，模块读取 module2.json。仅本地模式不会回退。旧版 GitHub 模块自动发现入口已冻结。官方插件请在 OpenClash 原生页面更新。

[版本资料](docs/releases/v1.0.15/README.md)

Windows 客户端基于 Clash Verge Rev。Android 客户端基于 ClashMetaForAndroid，并整合 ClashMeta-T 的 Android 适配。本项目为独立第三方发行。

## 项目维护

[上游检查与发版维护](docs/MAINTENANCE.md) · [发版附件规范](docs/MAINTENANCE.md#发版附件与版本资料)

[日常更新与正式发布规程](RELEASE-PROCESS.md)
