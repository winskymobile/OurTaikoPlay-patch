# OurTaikoPlay 补丁包 · play-preferences

给已安装的 **OurTaikoPlay.app**（Unity 6000.6.7f1 / 6000.6.8f1 + Mono 后端）打补丁，
**不需要 Unity 编辑器**。补丁按版本基线和功能清单重放，编译后运行布局与译文检查。

## 1.0.5-962

当前补丁集为 `patches/1.0.5-962/`，基线是上游提交 `e651aeb9c3d3038b993b0a3a6db5bf38d99781c7`（nightly 1.0.5-962）。由 873 完整补丁移植，适配 874–962 的 3D 街机厅「世界模式」、远程双人完善、首页隐藏模式入口等上游变化。

- 隐藏模式常驻：入口直接显示「远程双人演奏」和「世界」看板，无需点击星星或输入秘密指令解锁。
- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [962 补丁说明](patches/1.0.5-962/README.md)。

## 1.0.5-873（历史版本）

补丁集位于 `patches/1.0.5-873/`，基线是上游提交 `b871e7f58651d8e894611f3b16ce6ab2b3ea2c3a`（nightly 1.0.5-873）。由 858 完整补丁移植，适配 859–873 的远程双人、在线状态与好友上线通知、评价板新图标 / 文案、歌单后台解析和登录面板优化等上游变化。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [873 补丁说明](patches/1.0.5-873/README.md)。

## 1.0.5-858（历史版本）

补丁集位于 `patches/1.0.5-858/`，基线是上游提交 `05c0c889fb1f1cc4b2f5e1ecd38bf04978a7d095`（nightly 1.0.5-858）。由 855 完整补丁移植，适配 856–858 的服务器线路切换、在线设置与演出帧耗时优化等上游变化。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [858 补丁说明](patches/1.0.5-858/README.md)。

## 1.0.5-855（历史版本）

补丁集位于 `patches/1.0.5-855/`，基线是上游提交 `66eb08460c1453b3a785e10a55ec84aab55ed1ef`（nightly 1.0.5-855）。由 851 完整补丁直接移植，保留 852–855 上游的 Don 演出修正、UI 字体材质修复和在线歌单 / 分类多语言命名等改动。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [855 补丁说明](patches/1.0.5-855/README.md)。

## 1.0.5-851（历史版本）

补丁集位于 `patches/1.0.5-851/`，基线是上游提交 `a286ce6ce99994487daa1291a223f93b4b45efe5`（nightly 1.0.5-851）。由 844 完整补丁移植，并适配 851 的音符渲染 / otanim 性能重构、曲绘 / 背景视频、暂停菜单背景选项和结算页王冠等上游变化。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [851 补丁说明](patches/1.0.5-851/README.md)。

## 1.0.5-844（历史版本）

补丁集位于 `patches/1.0.5-844/`，基线是上游提交 `a7a5480dd9ef32f3a3f9ba8d2da9f9f403cb8aea`（nightly 1.0.5-844）。由 826 完整补丁移植，并适配 844 的演奏打击特效 / GoGo Time、结算页分段切换（去掉自由游玩）、个性化设置页和段位选择返回按钮等上游变化。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [844 补丁说明](patches/1.0.5-844/README.md)。

## 1.0.5-826（历史版本）

补丁集位于 `patches/1.0.5-826/`，基线是上游提交 `9822344fe7af4a7392f015a321e8b964e6781a11`（nightly 1.0.5-826）。由 799 完整补丁移植，并保留 826 上游的选曲按键指引、练习 / 段位及设置更新。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [826 补丁说明](patches/1.0.5-826/README.md)。

## 1.0.5-799（历史版本）

补丁集位于 `patches/1.0.5-799/`，基线是上游提交 `0d5cb96d1c2d4d8a8db1fe7b28c9bf536d18b728`（nightly 1.0.5-799）。由 1.0.4-753 完整补丁移植，并保留 799 上游的练习选项抽屉、FPS 显示设置、sent-clock 音乐同步与演奏动画。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [799 补丁说明](patches/1.0.5-799/README.md)。

## 1.0.4-753

当前补丁集为 `patches/1.0.4-753/`，基线是上游提交 `87ede16a3260ebb7a97e21ad524200822018000e`（nightly 1.0.4-753）。由 671 完整补丁移植并适配 672–753 的上游变化，保留 753 新版功能和上游行为。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [753 补丁说明](patches/1.0.4-753/README.md)。

## 1.0.3-671

该版本补丁集为 `patches/1.0.3-671/`，基线是上游提交 `93dc816b1edf94d6559d9e09aca7ac7341b0212c`（nightly 1.0.3-671）。由 670 完整补丁移植，保留新版入口页的版本号、GitHub / 反馈按钮和 Star 数显示，以及 Esc 暂停菜单「游戏设置」入口的布局修正。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文。
- 详细范围与验证限制见 [671 补丁说明](patches/1.0.3-671/README.md)。

## 1.0.3-670（历史版本）

补丁集位于 `patches/1.0.3-670/`，基线是上游提交 `dc733e756f4635e31d6973debda2bf6f4e092717`（nightly 1.0.3-670）。从本机 664 的完整补丁移植，保留此前全部功能，同时保留新版搜索面板、歌曲原名显示与演奏特效层级；选曲页的原名标题和 BPM 读数同时存在。

- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；默认不启动游戏。
- 安装前保存本版本原版 Core / Runtime，分别检查字段布局并校验译文；仅在游戏已运行时发送退出事件。
- 演奏中按 Esc 后可在「返回选曲」上方选择「游戏设置」；已修复该入口与底部提示栏重叠的问题，普通和练习模式均预留空间。
- 详细范围与验证限制见 [670 补丁说明](patches/1.0.3-670/README.md)。

## 1.0.3-661（历史版本）

补丁集位于 `patches/1.0.3-661/`，基线是上游提交 `c7ec37fde71a47c9b4901978c9ec9e6fe0f38916`（nightly 1.0.3-661）。661 的登录面板、暂停 / 练习抽屉、显示设置和开场卡结构与 637 不同；补丁已把 637 的全部功能移植过去：窗口模式沿用 661 的 `DisplayWindow`，暂停抽屉新增「游戏设置」行，练习菜单跟随抽屉式布局。构建、备份、布局校验、安装状态与还原继续覆盖 Core / Runtime 两个程序集。

- 完整功能：macOS 数据目录、界面译文、结算 / 段位切图、飞出音符、BPM 读数、音符平滑、窗口模式、暂停菜单设置入口和自动连打；另含练习 / 段位低分配优化。
- 安装前分别对 Core 与 Runtime 运行 MonoBehaviour 字段布局检查，并校验译文表。
- 使用 `tools/apply.sh --preset full` 应用、编译、检查并安装；`--no-install` 只构建和检查。

## 1.0.2-637（历史版本）

补丁集位于 `patches/1.0.2-637/`，基线是上游提交 `76df57b436c1a46597c25aedfffe99bb6a881519`。637 保留新版名牌适配、Dom Casual 英文 UI 字体与入口音效修正；补丁已将 633 的完整功能移植到该基线上。630 起 `Runtime/Core` 拆成 `OurTaiko.Core.dll`，因此构建、备份、布局校验、安装状态与还原都覆盖 Core / Runtime 两个程序集；UI 翻译与字体放在 Runtime assembly。

- 完整移植 1.0.2-583 的功能：macOS 数据目录、界面译文、结算 / 段位切图、飞出音符、BPM 读数、音符平滑、窗口模式、暂停菜单设置入口和自动连打；另含练习 / 段位低分配优化。
- Profiler 对照中，练习查询与段位考核目标路径的分配降至 0 B/帧；完整结果和测量限制见 [性能验证](patches/1.0.2-637/performance-validation.md)。
- 性能选项位于 `Settings > Play > Performance > Performance Optimizations`，默认开启；关闭后在下一次练习尝试或下一首段位歌曲开始时切回兼容路径。

## 1.0.2-633（历史版本）

补丁集位于 `patches/1.0.2-633/`，基线为 `01a36c52e083ac9bf324ef8f47119f7f46dccd3c`；包含新版名牌下载与练习 HUD。

## 1.0.2-630（历史版本）

补丁集位于 `patches/1.0.2-630/`，基线为 `8babfa1ed2aa194b04f84c49b80c1929dcd97413`；为 633 的上游基线之前一个版本。

## 1.0.2-583（历史版本）

对应上游提交 `59f62d3c558286f3ef49356586b340968ac76c8e`（#124）。模块清单位于 `patches/1.0.2-583/manifest.txt`；583 上游的场景预设与舞台套装逻辑均保留。

- 全部 13 个模块从 580 重新应用到 583；`09-bpm-readout` 同时保留新版的舞台初始化与采样（舞者由 `StageView` 统一驱动）。

## 1.0.2-580（历史版本）

- 580 补丁基于 555 的十二个模块，新增第十三个模块「自动连打」；简繁字体、结算和段位切图仍嵌入 `OurTaiko.Runtime.dll`。
- BPM 读数可在设置里关闭；飞出音符仍是可选模块。
- `02-interface-language` 保留浏览器授权流程；`11-window-mode` 保留 580 的移动端帧率逻辑，并会跟随窗口自带的缩放 / 全屏按钮更新设置。
- 全量补丁通过字段布局检查（`MonoBehaviour layout breaks: 0`）；译文表为 470 行，运行时使用 81 个键。

- 韩文已经从 `UiText` 译文表移除；保留日文、简体、繁体三列。
- 设置页语言行仍按上游提供英 / 日 / 简；繁体译文表保留给已有 `zh_tw` 设置和结算测试。
- 简繁字体、结算切图、段位切图仍然嵌入 `OurTaiko.Runtime.dll`。
- 飞出音符是可选模块；不加它时，显示页只有上游的背景影片设置。
- 524 在 511 之上加入在线房间、3D 咚、结算评价等界面；各模块已重放到新结构上。
- 在线入口仍是 `net.ourtaiko.org` 单点登录与整站加载；入口与在线文字模块保持 511 的结构。
- BPM 读数是可选文字模块，包含在 `core` / `full` 中，可在设置里关闭。

各版本的历史合并补丁都在仓库根目录：`play-preferences-1.0.5-799.patch`、`play-preferences-1.0.4-753.patch`、`play-preferences-1.0.3-671.patch`、`play-preferences-1.0.3-670.patch`、`play-preferences-1.0.3-661.patch`、`play-preferences-1.0.2-637.patch`、`play-preferences-1.0.2-633.patch`、`play-preferences-1.0.2-630.patch`、`play-preferences-1.0.2-583.patch`、`play-preferences-1.0.2-580.patch`、`play-preferences-1.0.2-555.patch`、
`play-preferences-1.0.2-553.patch`、`play-preferences-1.0.2-531.patch`、`play-preferences-1.0.1-524.patch`、
`play-preferences-1.0.1-511.patch`、`play-preferences-1.0.1-507.patch`、`play-preferences-1.0.1-505.patch`、
`play-preferences-1.0.1-480.patch`、`play-preferences.patch`（467 及以前）；对应的模块补丁在 `patches/<版本>/`。826 起（含 844、851、855、858、873、962）的完整补丁直接使用 `patches/<版本>/01-complete.patch`。

## 一键执行

```bash
# 重放全部模块 → 编译 → 两道闸门 → 安装（推荐，新会话也从这一条开始）
tools/apply.sh

# 只编译和检查，不安装
tools/apply.sh --no-install

# 换预设 / 换个功能组合
tools/apply.sh --preset core
tools/apply.sh --with auto-roll

# 看当前装的是原版还是补丁；还原原版
tools/apply.sh --status
tools/apply.sh --restore --yes
```

运行时回退：关闭 `Performance Optimizations`，下一次练习开始或段位切歌时生效。完整还原 637 原版程序集：`tools/apply.sh --restore --yes`。

`apply.sh` 每次都把 `tools/build/source-<版本>` 重置到 `manifest.txt` 的 `base` 提交（脏工作树
先另存为 `tools/build/source-<版本>.dirty-<时间戳>.patch`），再调用 `patch-app.sh` 重放、编译、
跑闸门、安装。所以它不会撞上 `the source tree has local changes`，也不需要手工 `git reset`。
没装过该版本工作树时，它会从 `../OurTaikoPlay` 克隆一份，并顺手把结算 / 段位切图用的 LFS 实体文件检出。

补丁本身声明在 `patches/1.0.5-962/declaration.txt`（当前；`tools/make-declaration.sh` 生成）：app 版本、
基线提交、每个模块改动的文件与校验和、以及 `tools/` 下每个脚本的用途和调用方式，方便后续会话直接接手。

## 快速使用

> 下面是可以单独调用的底层命令；日常只需要 `tools/apply.sh`。

```bash
# 看当前 app 版本可用的模块
tools/patch-app.sh --list

# 看当前装的是原版还是补丁
tools/patch-app.sh --status

# 还原当前版本的原版 DLL
tools/patch-app.sh --restore

# 交互选择：列出 1–7 的功能序号，输入序号，可多选；回车等于 1,2
tools/patch-app.sh

# 功能序号：1 数据目录，2 界面与游戏内文字，3 飞出音符，7 自动连打
tools/patch-app.sh --feature 1,2
tools/patch-app.sh --feature 1,2,3

# 除飞出音符外的全部模块
tools/patch-app.sh --preset core

# 全部模块，包含飞出音符
tools/patch-app.sh --preset full

# 只迁移 macOS 数据目录
tools/patch-app.sh --preset data-only

# 只装界面译文核心
tools/patch-app.sh --preset language-only

# core 加飞出音符
tools/patch-app.sh --preset core --with flying-notes

# core 去掉结算页
tools/patch-app.sh --preset core --without result-page

# 手工解决冲突后，直接编译当前源码树
tools/patch-app.sh --source tools/build/source-1.0.2-637 --from-tree

# 只编译和检查，不安装
tools/patch-app.sh --preset full --no-install

# 离线：不 fetch 上游
tools/patch-app.sh --preset full --no-install --no-fetch
```

脚本会按 app 的 `CFBundleShortVersionString` 找 `patches/<版本>/`，在清单的基线提交上
按顺序应用选中的模块，自动补齐依赖，然后编译、过布局 / 译文两道闸门，最后安装并合并
`settings.json`。没有显式选择时，终端里先列出 7 个功能序号并等待输入，可输入
`1,3` 这样的多选；非交互环境默认 `1,2`（相当于 `core`）。
不传 `--source` 时优先使用 `tools/build/source-<版本>`，避免在 `../OurTaikoPlay`
的其它分支或未提交改动上误操作。

## 1.0.2-583 功能序号

| 序号 | 功能 | 展开的模块 |
| --- | --- | --- |
| 1 | 数据目录迁移 | `macos-data-root` |
| 2 | 界面与游戏内文字（含 BPM 读数） | `interface-language`、`entry-online-text`、`play-text`、`song-select-text`、`result-page`、`dan-page`、`bpm-readout` |
| 3 | 飞出音符 | `flying-notes`（自动补 `interface-language`） |
| 4 | 音符平滑 | `note-filter`（自动补 `interface-language`） |
| 5 | 窗口模式与尺寸 | `window-mode` |
| 6 | 暂停菜单设置入口 | `pause-settings`（自动补 `interface-language`） |
| 7 | 自动连打（气球 / 连打） | `auto-roll`（自动补 `interface-language`） |

`--feature` 与 `--preset`、`--with`、`--without` 可以混用；序号、预设名、模块 id
都会展开成模块列表，例如：

```bash
tools/patch-app.sh --feature 2,3
tools/patch-app.sh --feature 1,2 --without result-page
tools/patch-app.sh --with flying-notes
```

## 模块

| id | 内容 | 依赖 |
| --- | --- | --- |
| `macos-data-root` | macOS 数据目录迁到 `~/Library/Application Support/OurTaiko/OurTaikoPlay/`，首次启动从 `.app` 内复制 `Songs`、`cache`、`settings.json`、`options.json`、`player.json`、`servers.json`、`scores.sqlite3`；旧文件保留不删 | 无 |
| `interface-language` | `UiText` 译文表、设置页、语言行、游戏内简繁字体、`InGameFont` | 无 |
| `entry-online-text` | 入口看板、账号与登录状态提示、在线文字 | `interface-language` |
| `play-text` | 演奏、暂停、练习、选项板、加载文字 | `interface-language` |
| `song-select-text` | 选曲界面文字 | `interface-language` |
| `result-page` | 结算页文字，难度 / 判定 / 成绩 / 通关简繁切图 | `interface-language` |
| `dan-page` | 段位道场文字，合格条件与确认框简繁切图 | `interface-language` |
| `flying-notes` | 显示设置新增「飞出音符」（图片 / 精灵）与「飞出数量」（高 / 中 / 低） | `interface-language` |
| `bpm-readout` | BPM 小字：歌曲板右下角、难度选择页、演奏右下角；可在显示设置关闭 | `interface-language` |
| `note-filter` | 音符图集改用 Bilinear 采样，消除 Retina 放大时的边缘蠕动；可在显示设置关闭 | `interface-language` |
| `window-mode` | 显示设置新增「窗口模式」（全屏 / 窗口）；选「窗口」时才出现「窗口大小」（1280×720–2560×1440，均 16:9）；用窗口自带的缩放 / 全屏按钮改变窗口后，设置会跟着更新 | 无 |
| `pause-settings` | 暂停菜单新增「游戏设置」入口，可直接打开设置面板 | `interface-language` |
| `auto-roll` | 按键设置里 1P / 2P 各一个「自动连打」开关：自动敲击气球、くす玉与黄条；打开后每个鼓各选低 / 中 / 高三档（30 / 60 / 90 次每秒，界面只显示档位），普通音符不受影响 | `interface-language` |

预设：`core`（除飞出音符外的全部）、`full`（全部）、`data-only`、`language-only`。

## 补丁规则

- 每个模块是一个正常的 `git apply --3way` 补丁，基线固定写在 `manifest.txt` 的 `base` 行。
- 模块按清单顺序应用；只跳过未选中的模块，不会改动它们的文件。
- `--with` 会递归补齐 `requires`；`--without` 在依赖解析之后移除模块，若还有模块需要它，脚本会停下说明。
- 上游更新后，先为对应 app 版本新建 `patches/<版本>/`，把模块补丁重放到该版本上游提交，再更新 `base`。
- 手工解决冲突后，用 `--from-tree` 直接以当前源码树编译和检查。
- 只选 `data-only` 时没有 `UiText.cs`，译文闸门会跳过；结算 / 段位的切图脚本只在
  对应模块存在时运行，字体只在 `interface-language` 存在时嵌入。

## 安装状态与还原

脚本不往 app 里写标记文件，判断依据是 DLL 哈希：

```bash
tools/apply.sh --status        # 等价于 tools/patch-app.sh --status
```

- `state original`：当前 Runtime 与 Core（若该版本包含 Core）均与各自原版备份一致。
- `state patched`：Runtime 或 Core 与当前版本原版不同。
- `state unknown`：该版本的原版备份尚未保存。

还原：

```bash
tools/apply.sh --restore         # 交互确认
tools/apply.sh --restore --yes   # 不询问

# 等价的底层入口
tools/patch-app.sh --restore --yes
tools/restore.sh
```

规则：

- 按当前 app 版本还原 Runtime 与 Core（若存在）的 `.original.dll`；不会跨版本复制程序集。
- 还原前把当前程序集分别存为 `OurTaiko.Runtime.pre-<时间戳>.dll` 与 `OurTaiko.Core.pre-<时间戳>.dll`，需要时可再装回。
- 会先退出游戏；还原后默认不启动。
- 只还原 DLL。`~/Library/Application Support/OurTaiko/OurTaikoPlay/` 里的数据、`settings.json`
  以及已迁移的 `Songs/` 不会回滚，原有存档保留。

重新打补丁不需要先还原：`apply.sh` / `patch-app.sh` 每次都从 `manifest.txt` 的 `base` 重新应用模块并编译，
不会在已打补丁的 DLL 上叠加。

## 目录

```
patches/1.0.5-962/                        962 的移植补丁、清单与声明
optional/1.0.5-962/                       962 暂缓功能（飞出音符绘制模式）的保留补丁
patches/1.0.5-873/                        873 的移植补丁、清单与声明
patches/1.0.5-858/                        858 的移植补丁、清单与声明
patches/1.0.5-855/                        855 的移植补丁、清单与声明
patches/1.0.5-851/                        851 的移植补丁、清单与声明
patches/1.0.5-844/                        844 的移植补丁、清单与声明
patches/1.0.5-826/                        826 的移植补丁、清单与声明
patches/1.0.5-799/                        799 的移植补丁、清单与声明
patches/1.0.4-753/                        753 的移植补丁、清单与声明
patches/1.0.3-671/                        671 的移植补丁、清单与声明
patches/1.0.3-670/                        670 的历史移植补丁、清单与声明
patches/1.0.3-661/                        661 的历史移植补丁、清单与声明
patches/1.0.2-637/                        637 的历史移植补丁、清单与声明
patches/1.0.2-633/                        633 的历史移植补丁、清单与声明
patches/1.0.2-630/                        630 的历史移植补丁、清单与声明
patches/1.0.2-583/                        583 的模块补丁、清单与声明
patches/1.0.2-580/                        580 的历史模块补丁与清单
  01–13 各模块结构同上；详见对应版本目录的 README.md
patches/1.0.1-507 … 1.0.2-555/            旧版本的模块补丁归档（每个版本一个目录）
play-preferences-1.0.5-799.patch          799 的合并补丁（手工重放时用）
play-preferences-1.0.3-671.patch          671 的合并补丁（手工重放时用）
play-preferences-1.0.3-670.patch          670 的合并补丁（存档）
play-preferences-1.0.3-661.patch          661 的合并补丁（存档）
play-preferences-1.0.2-637.patch          637 的合并补丁（历史版本）
play-preferences-1.0.2-633.patch          633 的合并补丁（历史版本）
play-preferences-1.0.2-630.patch          630 的合并补丁（历史版本）
play-preferences-1.0.2-583.patch          583 的合并补丁（手工重放时用）
play-preferences-1.0.2-580.patch          580 的合并补丁（存档）
play-preferences-1.0.2-555.patch          555 的合并补丁（存档）
play-preferences-1.0.2-553.patch          553 的合并补丁（存档）
play-preferences-1.0.2-531.patch          531 的合并补丁（存档）
play-preferences-1.0.1-524.patch          524 的合并补丁（存档）
play-preferences-1.0.1-511.patch          511 的合并补丁（存档）
play-preferences-1.0.1-507.patch          507 的合并补丁（存档）
play-preferences-1.0.1-505.patch          505 存档
play-preferences-1.0.1-480.patch          480 存档
play-preferences.patch                    旧基线补丁（467 及以前）
FOT-OedKtrStdE.otf                        简繁界面与结算切图字体（构建时嵌入 DLL）
README.md                                 本文
tools/apply.sh                            一键：重置工作树 → 重放 → 编译 → 闸门 → 安装
tools/patch-app.sh                        选择模块 → 重放 → 编译 → 闸门 → 安装（apply.sh 调用）
tools/make-declaration.sh                 生成 patches/<版本>/declaration.txt
tools/build-runtime-dll.sh                用 app 自带程序集编译 OurTaiko.Core.dll / OurTaiko.Runtime.dll
tools/make-result-art.py                  生成简繁结算贴图
tools/make-dan-exam-art.py                生成简繁段位切图
tools/make-font.py                        重新生成 FOT-OedKtrStdE.otf（需要 fontTools）
tools/save-original.sh                    保存未打补丁的原版程序集
tools/install.sh                          关游戏、校验布局、备份并安装程序集，合并 settings.json
tools/restore.sh                          还原原版程序集
tools/check-layout.sh                     字段布局闸门
tools/check-translations.py               译文表完整性检查
tools/fieldcheck/                         字段差分工具源码
tools/build/                              工作树与编译输出（本机产物，不进仓库）
backup/                                   原版 DLL 与设置备份（不进仓库）
```

## 手工编译与安装

```bash
# 0) 留一份原版 DLL（升级 app 后先做）
tools/save-original.sh

# 1) 编译
tools/build-runtime-dll.sh tools/build/source-1.0.2-637 /Applications/OurTaikoPlay.app tools/build/1.0.2-637

# 2) 安装
tools/install.sh --core tools/build/1.0.2-637/OurTaiko.Core.dll --runtime tools/build/1.0.2-637/OurTaiko.Runtime.dll
```

安装前会分别检查 Runtime 和 Core 的字段布局；布局检查未通过时保持 app 原样。

## APP 更新后

官方更新会覆盖 `OurTaiko.Runtime.dll` 与 `OurTaiko.Core.dll`（630 及后续拆分版本），补丁随之失效。正常情况：

```bash
tools/apply.sh --status      # 看版本与状态
tools/apply.sh               # 重放 + 编译 + 闸门 + 安装，不启动游戏
```

新版本还没有对应目录时，先从其上游基线重放模块。583 的基线与命令如下（供后续版本移植时参考）：

```bash
cd tools/build/source-1.0.2-583
git checkout -B play-preferences-1.0.2-583 59f62d3c558286f3ef49356586b340968ac76c8e

# 逐个应用模块，或直接用合并补丁
git apply --3way ../../../play-preferences-1.0.2-583.patch
```

更推荐直接用脚本：`apply.sh` 会把工作树重置到 `manifest.txt` 的 `base`，按清单顺序逐个应用
（自动补依赖），并在安装前跑布局与译文闸门：

```bash
tools/apply.sh --preset full --no-install
```

## 自检

```bash
tools/check-layout.sh backup/OurTaiko.Core.1.0.2-637.original.dll tools/build/1.0.2-637/OurTaiko.Core.dll
tools/check-layout.sh backup/OurTaiko.Runtime.1.0.2-637.original.dll tools/build/1.0.2-637/OurTaiko.Runtime.dll
python3 tools/check-translations.py tools/build/source-1.0.2-637
```

`check-layout.sh` 必须输出 `MonoBehaviour layout breaks: 0`，`check-translations.py` 必须输出
`translations OK`。给已经存在于场景中的 MonoBehaviour 加序列化字段会让 Unity 读错后续字段，
进设置页时可能报 `The file 'level2' is corrupted!` 并崩溃；要加状态就用私有字段、
`[NonSerialized]`，或者放进不挂在场景上的新类。

## 注意

- 替换 DLL 会让 `codesign --verify` 报 "sealed resource is missing or invalid"。原包是 adhoc
  签名，实测不影响启动。
- 首次启动迁移后，数据在 `~/Library/Application Support/OurTaiko/OurTaikoPlay/`；
  `.app` 内的旧文件保留，可自行删除。
- 编译依赖 .NET SDK（`dotnet`）和带 Pillow 的 `python3`；`check-layout.sh` 首次会构建
  `tools/fieldcheck`。
- `backup/*.dll`、`tools/build/`、`tools/fieldcheck/bin|obj/` 是本机产物，不进仓库。
