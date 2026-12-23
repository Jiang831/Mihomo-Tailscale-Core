# Mihomo&Tailscale-Core v1.0.7

[安装说明](RELEASE-NOTES.md) · [校验文件](SHA256SUMS.txt) · [发行清单](manifest.json) · [旁路由元数据](router.json)

前三件与 [v1.0.6](../v1.0.6/README.md) 字节一致，沿用该版本的源码、许可及回退步骤。旁路由首次提供，回退需使用本机原核心备份。部署前记录旧文件哈希并备份配置。维护窗口内将压缩包中的 clash 作为 clash_meta 使用。核对运行版本、代理和规则、管理端口及实际连通性，异常时恢复备份并按原方式重新启动核心。

## 旁路由构建

使用 [Mihomo 源码](https://github.com/MetaCubeX/mihomo/tree/bc76c1398c6e70089367a30169d0df7c7f77c42d) 和 [完整补丁及依赖锁](router.patch)，保留上游 GPL-3.0 许可及依赖声明。Go 1.26.12，linux/amd64 v1，CGO 关闭。取得源码后在干净工作树执行以下命令。

```sh
git checkout --detach bc76c1398c6e70089367a30169d0df7c7f77c42d
git apply /path/to/router.patch
export GOWORK=off GOTOOLCHAIN=go1.26.12
GOOS=linux GOARCH=amd64 GOAMD64=v1 CGO_ENABLED=0 go build -modfile=candidate.mod -mod=readonly -tags with_gvisor -trimpath -ldflags "-s -w -X github.com/metacubex/mihomo/constant.Version=alpha-gbc76c13 -X 'github.com/metacubex/mihomo/constant.BuildTime=Wed Dec 23 03:32:00 UTC 2026'" -o clash .
tar -czf clash-linux-amd64-v1.tar.gz clash
```

发布包使用 USTAR，单一根文件 clash，权限 0755，时间戳归零。不同打包工具可能产生不同压缩摘要。已完成宿主选择性单测、架构核验、解包和内容比对。未以本轮正式包进行设备切换、联网和故障回退验证。
