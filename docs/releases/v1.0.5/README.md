# Windows 混装修复 v1.0.5

仅供已安装指定 v1.0.3/4 的用户测试，不能用于全新安装。全新安装请先使用 [v1.0.4 完整包](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/tag/v1.0.4)。Android 和独立核心沿用原文件。

[覆盖和回退步骤](TEST.txt) · [校验和](SHA256SUMS.txt) · [清单](manifest.json)

修复包合并已识别的公共菜单入口，保留旧组件备份。客户端遇到归属无法确认的旧启动任务时保留该任务，改用当前用户的 Run 项。回退不撤销自启偏好。
前端 37 项测试、隔离文件替换、快捷方式合并和回滚测试已通过。真实登录自启、服务、配置和节点身份延续仍待验证。

## 源码与构建

从 [v1.0.4 的源码、许可证和构建说明](../v1.0.4/) 开始，应用该版 windows.patch 后再应用 [repair.patch](repair.patch)，重新构建前端和 Windows x64 release 客户端。内核未变化。
[安装器源码](Repair.cs) 和 [本地封装脚本](build.ps1) 使用 .NET Framework 4.x x64 csc。脚本依赖本地测试工作区，放入 tools/VergeRepair105stable，客户端源码目录为 worktrees/update-1217-verge。测试需要 worktrees/extract-stable-103 和 extract-stable-104 下的历史客户端、104 内核和 .jzh-tmp/upgrade-check-1217 下的旧管理组件。脚本先校验内嵌资源，再以 TEST 条件编译隔离测试，最后封装并校验客户端。

