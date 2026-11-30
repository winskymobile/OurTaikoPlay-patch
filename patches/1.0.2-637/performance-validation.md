# 练习与段位性能验证

2026-11-29，Unity 6000.6.8f1、Apple Silicon、Metal，120 FPS 采样上限。补丁的性能开关默认开启，在下一次练习尝试或下一首段位歌曲开始时生效。

## Profiler 对照

使用同一份实现，先关闭、再开启性能开关。练习使用 512 小节谱面，连续确认并重开 5 次，每次采集 8 秒演奏；段位连续演奏 3 首、每首 48 个音符。使用自动演奏和无音轨合成谱面。菜单、加载和报告生成不计入采样。

| 场景 | 开关 | 演奏帧 | 总 GC Alloc/帧 | 目标路径 GC Alloc/帧 | 帧耗时 P99 |
|---|---|---:|---:|---:|---:|
| 练习，5 次尝试 | 关闭 | 4676 | 996.40 B | 152 B | 8.441 ms |
| 练习，5 次尝试 | 开启 | 4694 | 837.88 B | 0 B | 8.426 ms |
| 段位，3 首歌曲 | 关闭 | 3638 | 2080.07 B | 1408 B | 8.445 ms |
| 段位，3 首歌曲 | 开启 | 3651 | 271.41 B | 0 B | 8.425 ms |

练习总分配约减少 15.9%，段位约减少 87.0%。关闭状态恢复考核数据、标题格式化与字符串数字绘制的兼容实现。目标路径分配列只统计小节查询、考核检查与视图生成，不含标题与数字字符串的额外分配。

原始分配调用栈确认了以下路径：

- `PracticeProgress.MeasureAtLegacy → MeasureAt → MeasureOf → PracticeMode.Update`。
- `DanProgress.Total → Value → Check → Update → DanPlayScene.Update`，另有 `Update` 创建失败列表的分配。
- `DanProgress.View → DanPlayScene.ShowExams → DanPlayScene.Update`。

开启时，这些目标路径在采样演奏帧中合计为零托管分配；其他系统仍有分配。

## GC 和内存

练习的 `GC.Collect` 标记累计耗时为关闭 40.227 ms、开启 39.979 ms；段位为关闭 29.456 ms、开启 28.025 ms。这是 ProfilerRecorder 跨线程累计标记耗时，包含 Editor 运行影响，不代表单次停顿上限。差异较小，P99 也基本一致；本次验证证明了分配降低，不把这些数字作为长时卡顿已完全消失的证据。

| 段位歌曲开始 | 关闭：保留谱面 / Mono 使用量 | 开启：保留谱面 / Mono 使用量 |
|---|---|---|
| 第 1 首 | 3 / 59.46 MiB | 3 / 56.78 MiB |
| 第 2 首 | 3 / 55.96 MiB | 2 / 57.26 MiB |
| 第 3 首 | 3 / 56.74 MiB | 1 / 57.70 MiB |

谱面引用只在新 session 与渲染器安装后释放；垃圾回收时间由 Unity 决定。原始数据还记录 Mono 保留量和 Unity 原生内存；后者包含较大的 Profiler 历史缓冲，不能直接当作玩家版本的运行内存。

## 行为与构建验证

- 四个初次 Profiler 流程全部通过；完整回退路径补齐后，两项段位 Profiler 流程重新运行并全部通过。练习两种状态下 5 次尝试的判定、分数相同。
- 段位两种状态均为每首 48 良、每首 1000320 分、累计 144 连击、判定结果 6；三份输入记录各保留 1 条，互相独立。最终结果相同。
- 新增练习重开回归覆盖输入、效果、回顾清理及选定分支、小节、速度；三首段位流程回归覆盖累计值、逐首记录和结果页面。
- 段位考核标题缓存随语言变化失效，保持设置切换后的文字更新。新增性能设置的三条文案编入 Runtime，兼容已安装版的资源表。
- `OurTaiko.FinishedTests`：1110 通过、0 失败、49 跳过。
- `OurTaiko.FinishedPlayModeTests`：补充语言缓存回归后的最终复跑为 241 通过、0 失败、9 跳过。
- `tools/apply.sh --preset full --no-install --no-fetch` 成功；Core / Runtime 的 `MonoBehaviour layout breaks` 均为 0，译文检查为 473 行、84 个运行时键，`translations OK`。

[完整采样汇总及原始文件 SHA-256](performance-results.json)。验证结束后已卸载 Unity 并清理 16 份 `.raw` 原始捕获及逐帧临时文件（约 2.67 GB）；汇总数据、原文件哈希和可复现采样源码保存在本补丁仓库的 `performance-results.json` 与 `profiling/`。

## 安装确认

最终 Core／Runtime 已安装至 `/Applications/OurTaikoPlay.app`，玩家设置保留，原版及安装前 DLL 备份均保留。游戏启动后已确认“设置 → 演奏 → 性能 → 性能优化”及中文说明显示正常、开关默认开启。

## 测试命令

在源码项目根目录分别运行：

```sh
/Applications/Unity/Hub/Editor/6000.6.8f1/Unity.app/Contents/MacOS/Unity -batchmode -projectPath "$PWD" -runTests -testPlatform EditMode -assemblyNames OurTaiko.FinishedTests -testResults "$PWD/TestResults/final-editmode.xml" -logFile "$PWD/TestResults/final-editmode.log"
/Applications/Unity/Hub/Editor/6000.6.8f1/Unity.app/Contents/MacOS/Unity -batchmode -projectPath "$PWD" -runTests -testPlatform PlayMode -assemblyNames OurTaiko.FinishedPlayModeTests -testResults "$PWD/TestResults/final-playmode.xml" -logFile "$PWD/TestResults/final-playmode.log"
```

结果和具体时间戳也记录在采样 JSON 的 `validation` 字段中。

## 复现命令

将补丁包中的 [PerformanceCaptureTests.cs](profiling/PerformanceCaptureTests.cs) 临时复制到源码项目的 `Assets/OurTaiko/Tests/Finished/PlayMode/`。在源码项目根目录执行：

```sh
OURTAIKO_TEST_MUTE=1 /Applications/Unity/Hub/Editor/6000.6.8f1/Unity.app/Contents/MacOS/Unity \
  -batchmode -projectPath "$PWD" -runTests -testPlatform PlayMode \
  -testFilter OurTaiko.Tests.PerformanceCaptureTests \
  -testResults "$PWD/TestResults/profiler/tests.xml" \
  -logFile "$PWD/TestResults/profiler/tests.log"
```

将 [PerformanceCaptureAudit.cs](profiling/PerformanceCaptureAudit.cs) 临时复制到 `Assets/OurTaiko/Editor/`，用 `-executeMethod OurTaiko.Editor.PerformanceCaptureAudit.Run -quit` 审计采样调用栈并恢复默认 Profiler 历史长度和分配栈采集状态。

采样后删除临时加入的夹具及 Unity 为它生成的 `.meta`，恢复 batchmode 修改的动态字体资源。该夹具用于本地 Profiler 采样，未加入正式测试程序集或游戏程序集。

## 回退

在游戏中关闭 `Settings > Play > Performance > Performance Optimizations`，下一次练习尝试或下一首段位歌曲生效。完整还原 637 原版程序集：

```sh
tools/apply.sh --restore --yes
```
