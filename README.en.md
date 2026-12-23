# Mihomo&Tailscale-Core

[中文](README.md)

Mihomo&Tailscale-Core ships complete clients for Windows and Android with a shared Mihomo/Tailscale core. Install the client, import your configuration, and grant system permissions as needed.

Android now checks this project for updates. Install 2.11.40 manually once to enable in-app downloads and system-confirmed upgrades. Windows v1.0.6 supports new installations and upgrades from recognized default-path builds v1.0.2 through v1.0.5. Exit from the tray first. Reboot and node identity checks on hardware are pending.

## Stable downloads

| Download | Version |
| --- | --- |
| [Android ARM64 APK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashMeta-T-2.11.40-arm64-v8a.apk) | 2.11.40 |
| [Windows x64 unified installer](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashVerge-T-1.0.6-x64-setup.exe) | 1.0.6 |
| [Standalone Windows x64 core](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe) | v1.19.35-JZH-MT.1217-rc2 |
| [OpenClash core for x86_64 routers](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/clash-linux-amd64-v1.tar.gz) | alpha-gbc76c13 |
| [OpenClash management module](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/luci-app-mt-openclash_1.2.1_all.ipk) | 1.2.1 |

OpenClash management module 1.2.1 adds local update sources and signed offline imports. The other four downloads are unchanged.

[Release information](docs/releases/v1.0.9/README.md)

Windows uses Clash Verge Rev. The Android app builds on ClashMetaForAndroid and incorporates the ClashMeta-T Android adaptations. This project is an independent third-party distribution.

## Maintenance

[Upstream checks and release maintenance](docs/MAINTENANCE.md) · [Release download layout](docs/MAINTENANCE.md#发版附件与版本资料)

[Maintenance and release procedure (Chinese)](RELEASE-PROCESS.md)
