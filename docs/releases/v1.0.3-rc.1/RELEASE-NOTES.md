1. [Android ARM64 · ClashMeta-T 2.11.39](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3-rc.1/ClashMeta-T-2.11.39-arm64-v8a.apk)
2. [Windows x64 · ClashVerge-T 2.6.0](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3-rc.1/ClashVerge-T-2.6.0-x64-setup.exe)
3. [Windows x64 独立核心 · Mihomo 1.19.35](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3-rc.1/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe)

[版本资料、对应源码和 SHA-256](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.3-rc.1/docs/releases/v1.0.3-rc.1) · [上一稳定版](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/v1.0.2)

**预发行版。** 本轮未做真机升级、回退或 Tailscale 节点身份保留验证。生产环境建议继续使用 v1.0.2。

- Android 沿用 com.jiang831.cmtfa，与 GitHub v1.0.2 的证书一致，版本码从 211038 升至 211039。请先备份，不要卸载旧版或清除数据。签名沿用历史 SDK 调试证书。
- Windows 客户端基于 Clash Verge Rev 2.6.0，沿用 2.8.2 服务。此版使用 NSIS 直接安装包，未包含旧版外层修复安装流程，未做 Authenticode 签名。建议在隔离环境试用。
- 核心更新到 Mihomo v1.19.35，保留 Tailscale 入站，使用 Go 1.26.12、x/net v0.64.0 和 gobwas/ws v1.6.0。Windows 状态锁目录联接测试通过。
