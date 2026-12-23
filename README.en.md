# Mihomo&Tailscale-Core

[中文](README.md)

Mihomo&Tailscale-Core ships complete clients for Windows and Android with a shared Mihomo/Tailscale core. Install the client, import your configuration, and grant system permissions as needed.

Android 2.11.41 and Windows 1.0.7 support a local server URL in the update dialog. Leave it blank for GitHub or enter a server root to try its signed feed first and fall back to GitHub. Exit Windows from the tray before upgrading default-path installations v1.0.2 through v1.0.6. Keep the original installation and app data.

## Stable downloads

| Download | Version |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashMeta-T-2.11.41-arm64-v8a.apk) | 2.11.41 |
| [Windows x64 unified installer](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashVerge-T-1.0.7-x64-setup.exe) | 1.0.7 |
| [Standalone Windows x64 core](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) | v1.19.35-JZH-MT.1223-rc1 |
| [OpenClash core for x86_64 routers](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash management module](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/luci-app-mt-openclash_1.2.1_all.ipk) | 1.2.1 |

The OpenClash core and management module are unchanged from v1.0.9.

[Release information](docs/releases/v1.0.10/README.md)

Windows uses Clash Verge Rev. The Android app builds on ClashMetaForAndroid and incorporates the ClashMeta-T Android adaptations. This project is an independent third-party distribution.

## Maintenance

[Upstream checks and release maintenance](docs/MAINTENANCE.md) · [Release download layout](docs/MAINTENANCE.md#发版附件与版本资料)

[Maintenance and release procedure (Chinese)](RELEASE-PROCESS.md)
