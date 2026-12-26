# OpenClash 增强管理 2.0.7

已初始化的 2.x 设备填写 MyClash 根地址，实际使用 updates/openclash/。安装时迁移已保存的 router2/updates/openclash/ 和updates/openclash2/ 地址，保留原主机、端口、策略与验签公钥。仅接受 schema 2 签名清单。1.x 在线通道已停用。点击检查并更新模块后才验签安装。旧入口下线后，不要在 2.0.6 中重新保存源。回退到 2.0.6 时，如需返回 2.0.7，请再次使用“恢复模块备份”切换回已校验的 2.0.7 包。旧设备需先核对版本与迁移条件，再通过受管离线入口升级。

2.0.4 的安装脚本拒绝从较新版本降级。从 2.0.4 升级前需要完整的 2.0.3 备份，安装器会验证并保留该包。恢复前核对页面实际显示的备份版本。不要从通用 1.x 直接安装。

仅通过管理模块更新入口安装。请勿在空白设备直接安装。通用包不含私有适配器、密钥、订阅和设备数据。

## 升级前

先保存原 IPK、配置、核心和 /etc/mt-openclash 的独立备份，并确保有足够的存储空间。2.0.0 至 2.0.3 要求双层状态一致、还原文件完整且没有未完成切换。使用现有管理模块更新器，保持 current、previous 包及哈希同步。禁止强制跳过校验。

1.0.0、1.1.0、1.2.0、1.2.1 仅在本地适配器、旧版托管文件及增强核心均匹配时允许迁移。支持的基线为 x86_64、OpenClash 0.48.002 和 alpha-gbc76c13。版本号相同仍须通过内容校验。实际校验值见 module/preinst。旧包没有受管更新记录时停止。

在设备 /etc/mt-openclash/migration 下预置官方还原核心 official。取自 vernesong/OpenClash 提交 b39bb7f427773b2058e2458b05d2903165150a09 的 master/meta/clash-linux-amd64-v1.tar.gz，压缩包 SHA256 为 c5212b5915dc5946439f778187edce79ff9ae4b3ecee0b10a4db6eb73b542438，解压核对 stock。不要用当前增强核心替代。原 original 目录的 page、status、js、sub 如不匹配，可在 migration 中提供官方 update.htm、status.htm、status.js、openclash.sh 的对应副本，依次命名为 page、status、js、sub。不要覆盖原始备份。

把审核过的 module/preinst 复制到设备后，在其所在目录执行 MT204_CHECK_ONLY=1 sh ./preinst 做预检。预检使用临时目录，不停止服务。未通过时保留原版，核查报错文件，不要删除 pending 或修改校验值。

## 恢复

迁移保留现用核心和订阅脚本，还原官方页面，创建双层还原资料。成功后保留 migrated204.* 目录及上一版安装包。失败后保留 upgrade204，检查迁移记录、当前服务与文件，勿直接重复安装。迁移目录的 migration.sha 在切换前生成，成功后 pair 已移动到上级管理目录，复查时在隔离副本中还原目录结构。回退至 1.x 前先确认增强状态、配置和自定义脚本兼容，保留 pair；旧版会重新接管官方页面。

## 本地检查

在此目录执行 python module/build.py、python verify.py、python migrate_test.py、node test.cjs 和 python browser.py。迁移用隔离文件和替代摘要验证流程，未覆盖真实 opkg 生命周期。浏览器检查使用 Windows Edge。
