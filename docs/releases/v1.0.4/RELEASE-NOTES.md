1. [Android ARM64 · ClashMeta-T 2.11.40](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.4/ClashMeta-T-2.11.40-arm64-v8a.apk)
2. [Windows x64 · ClashVerge-T 2.6.0](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.4/ClashVerge-T-2.6.0-x64-setup.exe)
3. [Windows x64 独立核心 · Mihomo 1.19.35](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.4/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe)

[版本资料、对应源码和 SHA-256](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.4/docs/releases/v1.0.4) · [上一稳定版](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/v1.0.3)

## ClashMeta-T 2.11.40 新增应用内更新

- 首次请手动下载本页 APK 覆盖安装，不要卸载旧版。之后在首页选择“检查编译版更新”，或等待打开应用时的新版本提醒。只跟随本项目正式版。
- “帮助 → 源码”保留原项目地址，新增编译版项目和发布页。选择“下载更新”后，应用从本仓库下载，校验大小、SHA-256、包名、版本码和签名证书。首次安装可能需要允许本应用安装未知应用，最终由系统确认。
- 包名 com.jiang831.cmtfa，版本码 211040。沿用 v1.0.3 签名证书及原生核心。历史 SDK 调试证书仅用于本项目侧载。

## Windows 与独立核心

Windows 客户端只同步项目版本号至 v1.0.4，已有 v1.0.3 的 Windows 用户可跳过。安装包未做 Authenticode 签名。独立核心与 v1.0.3 完全一致，内部版本 v1.19.35-JZH-MT.1217-rc2。

升级前请备份配置。未实测真机安装、回退和 Tailscale 节点身份保留。
