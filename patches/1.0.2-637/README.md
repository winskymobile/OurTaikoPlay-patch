# 1.0.2-637 补丁集

- 目标 app：OurTaikoPlay `1.0.2-637`
- 上游基线：`76df57b436c1a46597c25aedfffe99bb6a881519`
- 该上游提交比 633 基线更新四个上游提交；补丁保留新版名牌适配、Dom Casual 英文 UI 字体和入口音效修正，并将 633 的完整功能移植到 637。
- 上游将 `Runtime/Core` 拆成 `OurTaiko.Core.dll`；本补丁按新版目录将 UI 翻译与字体放在 Runtime assembly，并为 Core、Runtime 分别编译和检查字段布局。
- `01-complete.patch` 是全部功能在 637 上的完整补丁，含 macOS 数据目录、界面译文、飞出音符、BPM 读数、音符平滑、窗口模式、暂停设置入口、自动连打与练习 / 段位低分配优化。
- 完整功能作为单一模块重放，避免在 assembly 拆分后的共享文件之间产生模块顺序差异。

Profiler 对照结果、GC 与内存限制见 [性能验证](performance-validation.md)，原始统计见 [采样数据](performance-results.json)。

## 性能优化开关与回退

- 游戏内路径：`Settings > Play > Performance > Performance Optimizations`，默认开启。
- 关闭后，下一次练习尝试或下一首段位歌曲开始时使用兼容路径；切换不影响判定、分数、段位累计或逐首成绩。
- 需要完整还原 637 原版程序集时，在补丁仓库运行：`tools/apply.sh --restore --yes`。

使用 `tools/apply.sh --preset full` 编译、通过 Core / Runtime 布局与译文检查后安装；加 `--no-install` 可只构建和检查。
