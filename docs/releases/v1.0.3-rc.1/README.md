# Mihomo&Tailscale-Core v1.0.3-rc.1

[发布说明](RELEASE-NOTES.md) · [校验和](SHA256SUMS.txt) · [构建清单](manifest.json)

## 对应源码与许可证

- [windows 上游](https://github.com/clash-verge-rev/clash-verge-rev/tree/a5f58a7f5a95eb59cba5e6b7bbe3bb858185c8fd) · [补丁](windows.patch) · [许可证](https://github.com/clash-verge-rev/clash-verge-rev/blob/a5f58a7f5a95eb59cba5e6b7bbe3bb858185c8fd/LICENSE)
- [android 上游](https://github.com/MetaCubeX/ClashMetaForAndroid/tree/da9ca8684a3e6e41598515491106ab4257adef4e) · [补丁](android.patch) · [许可证](https://github.com/MetaCubeX/ClashMetaForAndroid/blob/da9ca8684a3e6e41598515491106ab4257adef4e/LICENSE)
- [android-core 上游](https://github.com/MetaCubeX/mihomo/tree/af0c8cd6fe314e01cad8bb6bfbe3df717262a1a0) · [补丁](android-core.patch) · [许可证](https://github.com/MetaCubeX/mihomo/blob/af0c8cd6fe314e01cad8bb6bfbe3df717262a1a0/LICENSE)
- [windows-core 上游](https://github.com/MetaCubeX/mihomo/tree/af0c8cd6fe314e01cad8bb6bfbe3df717262a1a0) · [补丁](windows-core.patch) · [许可证](https://github.com/MetaCubeX/mihomo/blob/af0c8cd6fe314e01cad8bb6bfbe3df717262a1a0/LICENSE)

在各自锁定的提交执行 git apply 对应补丁。Android 核心放在应用源码 core/src/foss/golang/clash。请移除上游示例签名库，使用自己的签名，不要打印签名配置。Windows 安装模板中的 SimpleSC 插件目录以 SIMPLESC_DIR 环境变量代替本机路径。

## 构建

- Windows 核心使用 Go 1.26.12，设置 CGO_ENABLED=0，执行 `go build -modfile=candidate.mod -mod=readonly -tags with_gvisor -trimpath -ldflags "-X github.com/metacubex/mihomo/constant.Version=v1.19.35-JZH-MT.1217-rc2" .`。
- Windows 客户端使用 pnpm 11.25.0 冻结锁文件安装，pnpm run web:build，Rust 1.100.1 MSVC 目标 x86_64-pc-windows-msvc。将上述核心置于 src-tauri/sidecar 的 verge-mihomo 和 verge-mihomo-alpha 两个目标文件，按其 SHA-256 生成 packages/windows/core-hashes.nsh。服务与规则资源沿用 [v1.0.2 对应源码](https://github.com/Jiang831/Mihomo-Tailscale-Core/releases/download/v1.0.2/ClashVerge-T-2.5.10-r20-x64-source-inputs.zip)。cargo build --locked --release --target x86_64-pc-windows-msvc -p clash-verge --bin clash-verge 后用 Tauri CLI 2.12.3 和 bundle1217.json 打包 NSIS。
- Android 使用 Go 1.26.12 和 Gradle 8.10.2，在 local.properties 设置 custom.application.id=com.jiang831.cmtfa 和 remove.suffix=true，放入经校验的规则资源，执行 gradlew app:assembleAlphaRelease -x :app:downloadGeoFiles，使用 Android Build Tools 35.0.0 对齐和签名。
- IP Geolocation by [DB-IP](https://db-ip.com)，[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。[项目许可证](../../../LICENSE) · [第三方说明](../../../THIRD-PARTY-NOTICES.md)。

## 安装和回退

先停止相关核心，保留配置和应用数据的安全备份，不要同时运行共用状态目录的两个核心。Android 用同签名 APK 原位安装，系统可能禁止降级，不要通过卸载清数据强制降级。没有可恢复备份时请勿在主设备试装。Windows 退出客户端和服务后再换回备份的程序和配置。未验证升级和回退后节点身份是否保持。

Android 规则文件可从本版 APK 的 assets 目录提取，按 [资源清单](rule-data-manifest.json) 核验后放入 app/src/main/assets。请勿使用上游仓库附带的密钥签署分发包。
