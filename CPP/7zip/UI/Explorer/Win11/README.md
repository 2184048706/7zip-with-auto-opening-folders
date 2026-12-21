# 7-Zip 26.06 本地修改版（Windows 11 x64）

源码根目录下的 CPP\7zip\UI\Explorer\Win11 存放构建脚本与清单。发布附件包含完整源码。

## 构建与部署

安装 Visual Studio Build Tools 的“使用 C++ 的桌面开发”，包括 MSVC x64/x86 和 Windows 11 SDK。脚本默认复用 C:\Program Files\7-Zip 中 26.06 x64 的解压引擎、语言包等文件。其他安装位置可用 -Runtime 参数指定。

在 x64 Native Tools Command Prompt 中执行以下命令。

    cd CPP\7zip\UI\Explorer\Win11
    powershell.exe -NoProfile -File .\Win11.ps1 Build

生成文件在 LocalBuild 下。先运行 LocalBuild\7zFM.exe 验证解压，保留原版安装。若 PowerShell 策略阻止运行，请按本机管理要求处理。

新版右键菜单采用开发用松散包，注册前需在 Windows 设置中启用开发人员模式。脚本不会自动修改系统设置。用当前用户在上述目录执行以下命令。

    powershell.exe -NoProfile -File .\Win11.ps1 Register

注册后保持 LocalBuild 目录位置不变。如菜单未刷新，可保存工作后注销并重新登录。右键单个压缩包、普通文件或文件夹，查看“应用扩展”或主菜单中的 7-Zip 子菜单。实际分组、悬停及可见性由 Windows 控制。经典右键菜单的集成选项独立于此注册。移除新版菜单时运行以下命令。

    powershell.exe -NoProfile -File .\Win11.ps1 Unregister

## 功能验证

- 使用本地构建的 7zFM.exe，在“工具 → 选项 → 7-Zip”或解压对话框勾选“解压后询问是否打开目标文件夹”。默认关闭，按当前用户保存。
- 从新版菜单解压到指定文件夹，成功后选择“是”打开文件夹，选择“否”保持关闭。多包解压到各自子文件夹时，询问一次是否打开上级目录。
- 在已打开的压缩包中提取选中项到现有目录，确认同样询问。测试压缩包、取消、解压报错或禁用开关时应无询问。
- 原版 7zG.exe 和 7zFM.exe 不包含新功能。预编译附件见 GitHub Releases。
