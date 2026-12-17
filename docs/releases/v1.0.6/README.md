# Mihomo&Tailscale-Core v1.0.6

[安装与回退](RELEASE-NOTES.md) · [SHA-256](SHA256SUMS.txt) · [发行清单](manifest.json) · [Windows 包内文件](payload.json)

Windows 客户端提交 69d3eec221b03652210230d2555a971c1f162e80。以 [v1.0.4 的上游、补丁与许可](../v1.0.4/README.md) 为基础，先应用该版本 windows.patch，再应用 [完整增量补丁](unified.patch)，其中已包含 v1.0.5 的客户端改动。Android 和独立核心沿用原有源码与文件。

[常规构建入口](Build-Windows-Installer.cmd) 调用 [封装脚本](build_unified.py)。在项目构建工作区分别放置于根目录和 packaging/windows，客户端目录为 worktrees/update-1217-verge。依赖锁定工具链、历史安装文件、离线缓存及脚本引用的工作区资源。客户端补丁内 scripts/unified/README.md 说明模板生成、受支持的历史版本和隔离测试。安装包不会要求用户另装修复包。

前端 37 项测试通过。隔离检查使用历史文件和真实快捷方式，系统登记和服务操作为模拟。公开发行时尚未完成真实设备覆盖、登录自启和节点身份验收。
