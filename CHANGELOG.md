# 更新记录

## v1.0.12

Windows 1.0.9 修复覆盖安装时误报“已有服务指向其他位置”的问题。安装器现在识别 ProgramData 下的标准 bin 目录，并继续校验服务文件。

## v1.0.11

Android 2.11.42 和 Windows 1.0.8 在本地更新源输入框显示地址示例。请换成自己的发布目录，留空使用 GitHub。 支持从 Windows 1.0.7 覆盖升级。

## v1.0.10

Android 2.11.41 和 Windows 1.0.7 支持在检查更新时设置本地发布根地址。留空使用 GitHub。填写后优先访问本地签名清单，失败时回退 GitHub。 两端和独立核心改进协议兼容性。OpenClash 两件不变。

## v1.0.9

OpenClash 通用管理模块 1.2.1 增加更新源设置、验签公钥独立管理及三类附件的离线导入，修复 LuCI 权限参数兼容问题。其他四件复用原版。

## v1.0.8

新增独立 OpenClash 管理模块，支持兼容接入修复和单份备份。

## v1.0.7

新增 OpenClash x86_64 核心与独立校验清单，改进协议兼容性。其余三件沿用 [v1.0.6](docs/releases/v1.0.6/README.md)。

## v1.0.4

- ClashMeta-T 2.11.40 新增编译版仓库链接、更新提醒、APK 下载及签名校验。Windows 同步版本号，独立核心不变。
- [版本资料](docs/releases/v1.0.4/README.md)

## v1.0.3

- ClashVerge-T 2.6.0 增加编译版仓库、更新检测和下载入口，保留原项目链接。
- ClashMeta-T 2.11.39 与 Mihomo 1.19.35 更新。未复验真机升级和节点身份连续性。
- [版本资料](docs/releases/v1.0.3/README.md) · [上一正式版](docs/releases/v1.0.2/README.md)

## v1.0.0

- Windows x64 2.5.10.12 及 Windows x64 独立核心 v1.19.34-JZH-MT.1。
- Android ARM64 2.11.38，支持同证书覆盖升级和本地 ZXing 扫码导入。

[发行与对应资料](docs/releases/v1.0.0/README.md)
