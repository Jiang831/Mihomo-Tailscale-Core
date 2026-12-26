# Mihomo&Tailscale-Core v1.0.13

[安装与验证](RELEASE-NOTES.md) · [SHA-256](SHA256SUMS.txt) · [清单](manifest.json) · [Windows 载荷](payload.json) · [上游锁](upstream-lock.json)

Windows 升级测试另需 previous-108 目录提供 1.0.8 客户端和对应核心。LEGACY_CORE_102 指向原 1.0.2 测试核心。四件未变附件沿用 v1.0.12。以下命令用于复现。

## 更新源

Windows 1.0.9 修复覆盖安装时误报“已有服务指向其他位置”的问题。安装器现在识别 ProgramData 下的标准 bin 目录，并继续校验服务文件。

Android 2.11.42 和 Windows 1.0.9 在本地更新源输入框显示地址示例。请换成自己的发布目录，留空使用 GitHub。

Android 2.11.42 和 Windows 1.0.9 支持在检查更新时设置本地发布根地址。留空使用 GitHub。填写后优先访问本地签名清单，失败时回退 GitHub。 支持 HTTPS 或私有 IPv4 的 HTTP，自动补全 updates/clients/。安卓私有 HTTP 源应支持 HTTP/1.0 静态文件。不要在地址中携带登录信息。恢复默认会清空自定义地址。仅信任内置公钥签署的清单。清单有效且没有更高版本时不降级。

## 对应源码与构建

使用 [v1.0.4 的上游提交、许可与构建步骤](../v1.0.4/README.md)，各仓库先应用对应的 v1.0.4 补丁，再依次应用以下增量。保留 LF 换行。可用 git apply --check 预检。

- Android 应用使用 [android.patch](android.patch)，子目录 core/src/foss/golang/clash 使用 [android-core.patch](android-core.patch)。版本码 211042。构建者使用自己的签名，异签名不能覆盖原应用。
- Windows 客户端先应用 [v1.0.6 统一安装器](../v1.0.6/unified.patch)，再使用 [windows.patch](windows.patch)。沿用 [统一封装流程](../v1.0.6/README.md)。测试目录以工作区的两级子目录为基准，previous-verge 为 1.0.6 历史客户端，previous-107 为 1.0.7 的客户端及配套核心，fixtures/updates/clients 为签名测试数据。测试数据路径和历史目录名已泛化。
- Windows 核心使用 [windows-core.patch](windows-core.patch)，Go 1.26.12，CGO_ENABLED=0，go build -modfile=candidate.mod -mod=readonly -tags with_gvisor -trimpath -ldflags "-s -w -X github.com/metacubex/mihomo/constant.Version=v1.19.35-JZH-MT.1223-rc1-windows-amd64 -X github.com/metacubex/mihomo/constant.BuildTime=2026-12-23" . 。主备内核使用同一文件。
- [旁路由核心](router.json) · [增强模块 2.0.8 源码](module/) · [增强模块清单](module2.json)。源码来自 openclash-2.0.8 的 modules/openclash/module。旧版自动发现入口仅供兼容，详见[安装限制](RELEASE-NOTES.md)。
- [许可证](../../../LICENSE) · [第三方说明](../../../THIRD-PARTY-NOTICES.md)。IP Geolocation by [DB-IP](https://db-ip.com)，[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。

## 回退限制

保留前版安装包及独立备份。Android 会限制降级，Windows 不接管未知或更高版本。不要卸载、清除数据或让多个内核共享运行中的状态目录。请在独立环境验证恢复。真实设备身份连续性仍待验证。
