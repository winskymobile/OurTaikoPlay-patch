# 1.0.2-633 补丁集

- 目标 app：OurTaikoPlay `1.0.2-633`
- 上游基线：`01a36c52e083ac9bf324ef8f47119f7f46dccd3c`
- 该上游提交对应 630 基线之后的三个提交；补丁保留 633 的名牌下载与练习 HUD 改动，并将 630 的完整功能移植到新版结构。
- 上游将 `Runtime/Core` 拆成 `OurTaiko.Core.dll`；本补丁按新版目录将 UI 翻译与字体放在 Runtime assembly，并为 Core、Runtime 分别编译和检查字段布局。
- `01-complete.patch` 是全部功能在 633 上的完整补丁，含 macOS 数据目录、界面译文、飞出音符、BPM 读数、音符平滑、窗口模式、暂停设置入口与自动连打。
- 完整功能作为单一模块重放，避免在 assembly 拆分后的共享文件之间产生模块顺序差异。

使用 `tools/apply.sh --preset full` 编译、通过 Core / Runtime 布局与译文检查后安装；加 `--no-install` 可只构建和检查。
