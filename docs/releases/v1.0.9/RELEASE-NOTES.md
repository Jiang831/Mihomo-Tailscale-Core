[Android ARM64](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashMeta-T-2.11.40-arm64-v8a.apk) · [Windows x64 安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/ClashVerge-T-1.0.6-x64-setup.exe) · [Windows x64 独立核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe) · [OpenClash x86_64 核心](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/clash-linux-amd64-v1.tar.gz) · [OpenClash 管理模块 IPK](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.9/luci-app-mt-openclash_1.2.1_all.ipk)

[版本资料、安装条件、源码与校验值](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.9/docs/releases/v1.0.9)

OpenClash 通用管理模块升级至 1.2.1，修复部分 LuCI 设备无法打开更新源设置的问题。

- 支持本地优先、仅本地或仅 GitHub。地址与验签公钥分别管理。
- 官方插件、增强核心和管理模块支持上传核验，确认后才会安装。请先备份，插件安装可能重启服务。
- 在 iStoreOS x86_64、OpenClash 0.48.002 上完成管理模块页面升级和三类文件上传校验。未执行插件或核心安装及故障恢复。

Android、Windows、独立核心与旁路由核心沿用 v1.0.8，文件没有变化，无需重装。Windows 安装包未签名。
