# Mihomo&Tailscale-Core

[中文](README.md)

Mihomo&Tailscale-Core ships complete clients for Windows and Android with a shared Mihomo/Tailscale core. Install the client, import your configuration, and grant system permissions as needed.

Windows 1.0.9 recognizes the standard service bin directory under ProgramData during upgrades and still verifies the service executable. Exit from the Windows tray before upgrading default installations of 1.0.2 through 1.0.8. Keep the app and data.

## Stable downloads

| Download | Version |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/ClashMeta-T-2.11.42-arm64-v8a.apk) | 2.11.42 |
| [Windows x64 unified installer](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/ClashVerge-T-1.0.9-x64-setup.exe) | 1.0.9 |
| [Standalone Windows x64 core](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash core for x86_64 routers](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.12/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash enhanced management module](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/openclash-2.0.8) | 2.0.8 |

**Routers already initialized for 2.x** can check for module updates in the enhancement panel. This separate release manages the module and router core. Use OpenClash itself to update the official plugin.

GitHub Latest tracks the main release (v1.0.12). Its legacy 1.2.1 module is frozen for compatibility. Do not install it over 2.x or upgrade 1.x directly with a 2.x package.

[Release information](docs/releases/v1.0.12/README.md)

Windows uses Clash Verge Rev. The Android app builds on ClashMetaForAndroid and incorporates the ClashMeta-T Android adaptations. This project is an independent third-party distribution.

## Maintenance

[Upstream checks and release maintenance](docs/MAINTENANCE.md) · [Release download layout](docs/MAINTENANCE.md#发版附件与版本资料)

[Maintenance and release procedure (Chinese)](RELEASE-PROCESS.md)
