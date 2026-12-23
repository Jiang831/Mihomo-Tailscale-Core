# Mihomo&Tailscale-Core v1.0.9

[发行说明](RELEASE-NOTES.md) · [校验值](SHA256SUMS.txt) · [发行清单](manifest.json) · [核心](router.json) · [管理模块](module.json)

原四件沿用 [v1.0.8 的源码、依赖及安装说明](../v1.0.8/README.md)。管理组件使用 GPL-3.0，源码在 [module](module/)。进入该目录用 Python 3.12 运行 `python build.py`。保留 LF 换行。构建输出标准 opkg IPK 及 module.json。包内只有通用管理程序。

## 适用条件

仅在有备用管理通道的设备维护窗口安装。面向已使用本项目普通 Alpha 核心的 x86_64 路由器。需要 LuCI 兼容层、Ruby YAML、curl、flock、GNU tar、setsid 和 procd 自动拉起支持。核心切换要求单一 clash_meta、混合端口 7893、本地控制器 9090、无远程节点提供器。all 表示脚本包，未验证 ARM。

安装前校验 module.json 的 SHA-256，备份官方页面与脚本。使用 opkg install 安装本版 IPK，打开「服务 → OpenClash 增强管理」。管理服务在本地周期性核查接入文件，兼容时重新接入，不能保证适配任意新版本。管理员需在首次接入时单独核对并登记本机受信任的构建。不要将未知核心标记为增强版。

- 核心管理依赖 /usr/share/mt-core/known 和 installed，分别为经对应 router.json 核实的解包核心 SHA-256 和发行标签。须先比对运行文件与磁盘文件。备份路径为 /root/mt-core-backups/active 指向的本机目录。
- 模块自更新要求在 /etc/mt-openclash/packages/ 留存经校验的当前安装包 current.ipk 及对应 current.sha 和 current.version。首次接入由管理员保存这三个文件，权限仅限 root。后续使用独立管理页更新和回退。无可验证备份时禁止回退。首次卸载可用 opkg remove luci-app-mt-openclash，先核实接入文件是否与安装记录一致。
- 检查并更新由用户手动发起。新构建按文件摘要识别，操作期间不要并发升级官方插件。出错时先检查管理状态和设备备份。官方更新入口仍可能替换增强核心。

## 更新源和离线导入

需要 openssl-util 和 jsonfilter。打开服务菜单中的 OpenClash 增强管理。默认优先使用已配置并通过签名验证的本地源，未配置或不可用时尝试 GitHub。仅本地模式不会回退。官方插件的 GitHub 接口受限时请稍后重试。

填写发布根地址，客户端自动补全 updates/openclash/。需要从可信渠道独立核对并导入 RSA 公钥，核对公钥 DER 格式的 SHA-256 指纹。更换服务器无需更换公钥。离线操作需要同一签名源的 latest.json、以清单 SHA-256 命名的 .sig 和一个附件。请先核对设备时间。普通 GitHub 校验表不能替代签名清单。

选择上传并核验后检查版本和摘要。确认安装会执行所选组件的升级流程。插件安装可能引起服务重启或配置迁移，升级前保存原插件包和配置。核心和模块回退依赖各自的本机备份。实测范围见发行说明。
