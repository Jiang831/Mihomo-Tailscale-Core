[Android ARM64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.11/ClashMeta-T-2.11.42-arm64-v8a.apk) · [Windows x64 安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.11/ClashVerge-T-1.0.8-x64-setup.exe) · [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.11/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) · [OpenClash x86_64 核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.11/clash-linux-amd64-v1.tar.gz) · [OpenClash 管理模块 IPK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.11/luci-app-mt-openclash_1.2.1_all.ipk)

[版本资料、安装条件、源码与校验值](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.11/docs/releases/v1.0.11)

Android 2.11.42 和 Windows 1.0.8 在本地更新源输入框显示地址示例。请换成自己的发布目录，留空使用 GitHub。
- 本地源优先，失败回退 GitHub。修改地址不改变验签公钥。
- Android 保留原签名。Windows 安装包未签名，升级前从托盘退出，请勿卸载或清除数据。已增加 1.0.7 覆盖升级检查。
- 独立核心、旁路由核心及通用模块 1.2.1 沿用 v1.0.10。已安装 2.x 的设备请保留现有模块，不要降级。
- 已完成隔离迁移和载荷检查。真机覆盖、身份连续性及回退未验证。
