Chrome 版本选择启动器 - 使用说明
================================

一、放哪里
把本文件夹里的两个文件（启动 Chrome（选版本）.bat、chrome-version-picker.ps1）
放到 Chrome 便携包的顶层目录，和 App 文件夹同级，例如：

D:\GoogleChromePortable64_157.0.8103.51\
├─ App\
│   ├─ Chrome-bin\
│   ├─ Chrome-bin-75.0.3770.100\
│   ├─ Chrome-bin-87.0.4280.66\
│   ├─ Chrome-bin-99.0.4844.51\
│   └─ Chrome-bin-108.0.5359.29\
├─ Data\
├─ 启动 Chrome（选版本）.bat
└─ chrome-version-picker.ps1

二、怎么用
双击「启动 Chrome（选版本）.bat」，会弹出版本列表：
- 单击选版本，点「启动」；或双击列表项直接启动。
- 每个版本的浏览器数据存在 Data\Chrome-<版本号> 目录，互不干扰。
- 勾选底部复选框后，会带 --allow-running-insecure-content --disable-web-security
  参数启动，用于内网 https 页面连 ws:// 这类被拦截的场景；访问公网站点时不要勾。
【如果启动不了，则首先要执行git lfs pull， 拉取完整大小的文件】

三、加新的版本
把新版本的 Chrome-bin 文件夹放进 App 目录，命名为 Chrome-bin 或 Chrome-bin-版本号，
启动器会自动扫描到，无需改脚本。

四、桌面快捷方式
右键「启动 Chrome（选版本）.bat」→ 发送到 → 桌面快捷方式。

说明：启动器是 PowerShell 脚本，不写注册表；若被安全策略拦截，需要 IT 放行 .bat / .ps1。
