[Android ARM64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/ClashMeta-T-2.11.42-arm64-v8a.apk) · [Windows x64 安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/ClashVerge-T-1.0.9-x64-setup.exe) · [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/JZH-MT-Core-v1.19.35-JZH-MT.1223-rc1-windows-amd64.exe) · [OpenClash x86_64 核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/clash-linux-amd64-v1.tar.gz) · [OpenClash 增强管理 2.0.8 IPK（仅限已初始化的 2.x）](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.13/luci-app-mt-openclash_2.0.8_all.ipk)

[版本资料、安装条件、源码与校验值](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/adf87a076781815f206e895aabdc7ac501862688/docs/releases/v1.0.13)

**本次只更新发行组合。** Android 2.11.42、Windows 1.0.9、Windows 独立核心和旁路由核心与 v1.0.12 逐字节一致。已安装相同版本的用户无需重装。Windows 安装包未签名，升级前请先从托盘退出，保留应用数据。

**旁路由**　增强管理 2.0.8 与已发布的同版 IPK 完全一致。仅供已初始化的 2.x 设备使用。请在增强管理页通过签名更新源检查更新。官方插件由 OpenClash 自行更新。1.x 和未初始化设备请勿安装此 IPK，禁止跨版本覆盖。2.0.6 及更早版本按对应受管离线流程处理。

**兼容说明**　旧版共用的 GitHub 自动发现文件 module.json 冻结在历史版本，避免向 1.x 推送 2.x。2.0.8 及更早客户端无法通过该旧入口发现新的 2.x 模块。请使用已配置的 2.x 签名源。当前附件以 manifest.json、module2.json 和 SHA256SUMS.txt 为准。

**资料勘误**　原标签内 upstream-lock.json 的发行号和管理模块条目沿用了旧值。[更正后的锁文件](https://github.com/Jiang831/Mihomo-Tailscale-Core/blob/adf87a076781815f206e895aabdc7ac501862688/docs/releases/v1.0.13/upstream-lock.json) 与五件附件及原始校验清单一致。附件未变。
