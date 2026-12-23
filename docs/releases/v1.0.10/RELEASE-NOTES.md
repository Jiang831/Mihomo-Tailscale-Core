[Android ARM64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashMeta-T-2.11.41-arm64-v8a.apk) · [Windows x64 安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/ClashVerge-T-1.0.7-x64-setup.exe) · [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) · [OpenClash x86_64 核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/clash-linux-amd64-v1.tar.gz) · [OpenClash 管理模块 IPK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.10/luci-app-mt-openclash_1.2.1_all.ipk)

[版本资料、安装条件、源码与校验值](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.10/docs/releases/v1.0.10)

Android 2.11.41 和 Windows 1.0.7 支持在检查更新时设置本地发布根地址。留空使用 GitHub。填写后优先访问本地签名清单，失败时回退 GitHub。

- 改进两端及 Windows 独立核心的协议兼容性。旁路由核心与管理模块未变。
- 本地源须使用受信任的签名。更改地址不更换验签公钥。Windows 回退浏览器下载时请按版本资料核对 SHA-256。
- Android 沿用原包名及签名。Windows 安装包未签名，升级前从托盘退出。请保留原应用、用户数据与节点目录。
- 已完成隔离迁移、状态存储、签名和安装包检查。未在真实设备验证覆盖安装、重启、节点身份和回退。
