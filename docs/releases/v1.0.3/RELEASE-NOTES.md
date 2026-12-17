1. [Android ARM64 · ClashMeta-T 2.11.39](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3/ClashMeta-T-2.11.39-arm64-v8a.apk)
2. [Windows x64 · ClashVerge-T 2.6.0](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3/ClashVerge-T-2.6.0-x64-setup.exe)
3. [Windows x64 独立核心 · Mihomo 1.19.35](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.3/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe)

[版本资料、对应源码和 SHA-256](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.3/docs/releases/v1.0.3) · [上一稳定版](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/v1.0.2)

## Windows 新增编译版更新

- 设置页保留 Clash Verge Rev 原项目入口，新增“编译版项目”和“编译版更新”。首页、设置和 NEW 提示使用本项目版本号检查更新。默认只看正式版，可选预发行版。
- 点击“下载更新”会在浏览器中下载本项目的 Windows x64 安装包。旧版用户需先手动安装本版。已安装 2.6.0 预发行版时请选择重新安装，勿清除应用数据。
- Windows 基于 Clash Verge Rev 2.6.0，沿用服务 2.8.2。采用 NSIS 安装包，未包含 v1.0.2 的外层修复安装程序，未做 Authenticode 签名。

## Android 和核心

- Android 包名 com.jiang831.cmtfa，版本码 211039。与 GitHub v1.0.2 的签名证书一致，沿用历史 SDK 调试签名。请勿卸载原应用或清除数据。
- Android 和独立核心与 v1.0.3-rc.1 附件逐字节一致，核心内部版本仍为 v1.19.35-JZH-MT.1217-rc2。已更新 Go 1.26.12、x/net v0.64.0 和 gobwas/ws v1.6.0。

**安装前请备份。** 本轮未实测设备升级、回退或 Tailscale 节点身份保留。请沿用原配置和状态目录，不要同时启动共用状态目录的两个核心。
