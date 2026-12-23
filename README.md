# Mihomo&Tailscale-Core

[English](README.en.md)

Mihomo&Tailscale-Core 为 Windows 和 Android 提供完整客户端。两端共用 Mihomo/Tailscale 核心。安装后可直接导入配置并完成系统授权。

Android 首页新增“检查编译版更新”。首次请手动覆盖安装 2.11.40，之后可在应用内下载并确认升级。Windows v1.0.6 统一安装包支持全新安装和指定默认路径版本 v1.0.2 至 v1.0.5 覆盖升级。升级前请从托盘退出，无需卸载。真机重启和节点身份延续待验证。

## 正式下载

| 下载 | 版本 |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashMeta-T-2.11.40-arm64-v8a.apk) | 2.11.40 |
| [Windows x64 统一安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashVerge-T-1.0.6-x64-setup.exe) | 1.0.6 |
| [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe) | v1.19.35-JZH-MT.1217-rc2 |
| [OpenClash 旁路由核心 x86_64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash 通用管理模块](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/luci-app-mt-openclash_1.2.1_all.ipk) | 1.2.1 |

OpenClash 管理模块 1.2.1 支持本地更新源和签名离线导入。其余四件未变，无需重复安装。

[版本资料](docs/releases/v1.0.9/README.md)

Windows 客户端基于 Clash Verge Rev。Android 客户端基于 ClashMetaForAndroid，并整合 ClashMeta-T 的 Android 适配。本项目为独立第三方发行。

## 项目维护

[上游检查与发版维护](docs/MAINTENANCE.md) · [发版附件规范](docs/MAINTENANCE.md#发版附件与版本资料)

[日常更新与正式发布规程](RELEASE-PROCESS.md)
