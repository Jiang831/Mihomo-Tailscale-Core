# Mihomo&Tailscale-Core

[English](README.en.md)

Mihomo&Tailscale-Core 为 Windows 和 Android 提供完整客户端。两端共用 Mihomo/Tailscale 核心。安装后可直接导入配置并完成系统授权。

Android 2.11.41 和 Windows 1.0.7 支持在检查更新时设置本地发布根地址。留空使用 GitHub。填写后优先访问本地签名清单，失败时回退 GitHub。 Windows 用户先从托盘退出，支持原默认路径 v1.0.2 至 v1.0.6 覆盖升级。不要卸载或清除数据。

## 正式下载

| 下载 | 版本 |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashMeta-T-2.11.41-arm64-v8a.apk) | 2.11.41 |
| [Windows x64 统一安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashVerge-T-1.0.7-x64-setup.exe) | 1.0.7 |
| [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash 旁路由核心 x86_64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash 通用管理模块](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/luci-app-mt-openclash_1.2.1_all.ipk) | 1.2.1 |

OpenClash 核心与通用管理模块沿用 v1.0.9，无需重复安装。

[版本资料](docs/releases/v1.0.10/README.md)

Windows 客户端基于 Clash Verge Rev。Android 客户端基于 ClashMetaForAndroid，并整合 ClashMeta-T 的 Android 适配。本项目为独立第三方发行。

## 项目维护

[上游检查与发版维护](docs/MAINTENANCE.md) · [发版附件规范](docs/MAINTENANCE.md#发版附件与版本资料)

[日常更新与正式发布规程](RELEASE-PROCESS.md)
