# Mihomo&Tailscale-Core

[中文](README.md)

Mihomo&Tailscale-Core ships complete clients for Windows and Android with a shared Mihomo/Tailscale core. Install the client, import your configuration, and grant system permissions as needed.

Windows 1.0.9 recognizes the standard service bin directory under ProgramData during upgrades and still verifies the service executable. Exit from the Windows tray before upgrading default installations of 1.0.2 through 1.0.8. Keep the app and data.

## Stable downloads

| Download | Version |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/ClashMeta-T-2.11.42-arm64-v8a.apk) | 2.11.42 |
| [Windows x64 unified installer](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/ClashVerge-T-1.0.9-x64-setup.exe) | 1.0.9 |
| [Standalone Windows x64 core](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash core for x86_64 routers](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash enhanced management module](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/luci-app-mt-openclash_2.0.8_all.ipk) | 2.0.8 |

**Unified release v1.0.13** includes all five components. Only the module changed since v1.0.12. Keep your existing clients and cores.

**Initialized 2.x routers only.** Use the signed feed in the enhancement panel. Never install the IPK over 1.x or on an uninitialized device. The legacy GitHub module discovery feed is frozen. Update OpenClash itself in its own interface.

[Release information](docs/releases/v1.0.13/README.md)

Windows uses Clash Verge Rev. The Android app builds on ClashMetaForAndroid and incorporates the ClashMeta-T Android adaptations. This project is an independent third-party distribution.

## Maintenance

[Upstream checks and release maintenance](docs/MAINTENANCE.md) · [Release download layout](docs/MAINTENANCE.md#发版附件与版本资料)

[Maintenance and release procedure (Chinese)](RELEASE-PROCESS.md)
