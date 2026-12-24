# OpenClash 增强管理 2.0.3

本分支提供通用模块源码。仅适用于已完成 2.x 初始化、具有有效切换文件和本地适配器的 x86_64 设备。空白设备及 1.x 用户请继续使用正式发行页，勿直接覆盖安装。仓库不包含设备端配置、适配器与还原资料。

六类确认操作共用居中对话框，默认聚焦取消。现代浏览器支持 Esc 取消。旧浏览器缺少 dialog.showModal 时使用原生确认。

在当前目录运行以下命令构建、检查包内文件并验证界面。浏览器脚本使用 Windows Edge 和离线模拟数据。

    python module/build.py
    python verify.py
    node test.cjs
    python browser.py
