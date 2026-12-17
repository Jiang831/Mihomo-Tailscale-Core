[Android ARM64 下载](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.6/ClashMeta-T-2.11.40-arm64-v8a.apk) · [Windows x64 统一安装包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.6/ClashVerge-T-1.0.6-x64-setup.exe) · [独立核心下载](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.6/JZH-MT-Core-v1.19.35-JZH-MT.1217-rc2-windows-amd64.exe)

**Windows 全新安装和覆盖升级使用同一个 EXE。** 支持默认路径下已识别的 v1.0.2 至 v1.0.5 编译版和部分混装状态。Android 与独立核心沿用上版。

1. 升级前从托盘退出客户端，等待内核退出。无需卸载或清理数据。
2. 使用日常账户双击安装包，按系统提示授权。安装器会备份旧文件、合并已识别的启动入口，遇到未知版本或路径会停止。
3. 安装后检查订阅和原 Tailscale 节点，重启登录后确认自启。若需回退，退出客户端后重新运行同一安装包，按提示还原。个人自启选择需单独调整。

已通过隔离迁移、回滚及解包校验。真实系统服务、重启自启、配置和节点身份延续仍待真机验证。Windows 安装包未签名，请核对 SHA-256。

[版本资料、源码和校验值](https://github.com/Jiang831/Mihomo-Tailscale-Core/tree/v1.0.6/docs/releases/v1.0.6)
