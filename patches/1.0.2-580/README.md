# 1.0.2-580 补丁集

- 目标 app：OurTaikoPlay `1.0.2-580`
- 基线提交：上游 `f0105afae310c48a8aebcc9ed1434f45edcf5912`
- 工作树：`tools/build/source-1.0.2-580`（由 `tools/apply.sh` 重置并重放）
- 模块清单：`manifest.txt`
- 补丁声明：`declaration.txt`（模块改动的文件、校验和、脚本与入口，`tools/make-declaration.sh` 生成）
- 合并补丁：仓库根目录 `play-preferences-1.0.2-580.patch`

580 基于 Nightly 提交 `f0105afa`。相较 555，上游增加了浏览器账号授权以及按平台请求帧率等逻辑；十三个补丁模块均按
`manifest.txt` 顺序重放，其中三个模块需要保留这些新行为：

- `02-interface-language` 保留上游的浏览器登录行和授权流程，继续使用 580 的账号本地化键。
- `10-note-filter` 将「平滑音符」行接在 580 的 `Rendering(platform)` 设置后，不替换上游帧率 / 垂直同步逻辑。
- `11-window-mode` 保留 580 的 `DisplayRefreshRate.Request(...)` 帧率处理，并追加窗口尺寸设置；
  用窗口自带的缩放 / 全屏按钮改过窗口后，设置会读回真实状态。

其余模块直接重放。全量模块的闸门输出：

```
changed types: 4, MonoBehaviour layout breaks: 0
470 rows, 81 keys used by the runtime
translations OK
```

## 模块与文件

| id | 内容 | 依赖 |
| --- | --- | --- |
| `macos-data-root` | macOS 数据根、首次迁移、路径测试 | 无 |
| `interface-language` | `UiText` 译文表、设置页语言行、游戏内简繁字体 | 无 |
| `entry-online-text` | 入口看板、账号、登录状态、在线文字 | `interface-language` |
| `play-text` | 演奏、暂停、练习、选项板、加载文字 | `interface-language` |
| `song-select-text` | 选曲界面文字 | `interface-language` |
| `result-page` | 结算页文字、难度 / 判定 / 成绩 / 通关简繁切图 | `interface-language` |
| `dan-page` | 段位道场文字、合格条件、确认框简繁切图 | `interface-language` |
| `flying-notes` | 显示设置里的飞出音符绘制方式与数量 | `interface-language` |
| `bpm-readout` | BPM 小字：歌曲板、难度选择页、演奏 HUD | `interface-language` |
| `note-filter` | 音符图集改用 Bilinear 采样（可在显示设置关闭） | `interface-language` |
| `window-mode` | 全屏 / 16:9 窗口（1280×720–2560×1440，只在窗口模式下出现）；跟随窗口自带的缩放 / 全屏按钮更新设置 | 无 |
| `pause-settings` | 暂停菜单里的「游戏设置」入口 | `interface-language` |
| `auto-roll` | 按键设置里 1P / 2P 各一个「自动连打」开关，打开后各选低 / 中 / 高三档（气球 / 连打 / くす玉） | `interface-language` |

### 01 `macos-data-root`

```
Assets/OurTaiko/Runtime/Core/GamePaths.cs
Assets/OurTaiko/Runtime/Core/MacPlayerData.cs (+ .meta)
Assets/OurTaiko/Tests/EditMode/GamePathsTests.cs (+ .meta)
Assets/OurTaiko/Tests/EditMode/MacPlayerDataTests.cs (+ .meta)
```

数据根迁到 `~/Library/Application Support/OurTaiko/OurTaikoPlay/`，首次启动只复制
`Songs/`、`cache/`、`settings.json`、`options.json`、`player.json`、`servers.json`、
`scores.sqlite3`，旧文件保留不删。

### 02 `interface-language`

```
Assets/OurTaiko/Runtime/Core/InGameFont.cs (+ .meta)
Assets/OurTaiko/Runtime/Core/UiText.cs (+ .meta)
Assets/OurTaiko/Runtime/Scenes/SettingManager.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
Assets/OurTaiko/Runtime/Settings/SettingsNavigator.cs
Assets/OurTaiko/Runtime/Settings/SettingsOverlay.cs
Assets/OurTaiko/Runtime/Settings/SettingsOverlayView.cs
Assets/OurTaiko/Tests/EditMode/UiTextTests.cs (+ .meta)
Assets/OurTaiko/Tests/PlayMode/SongLanguageFlowTests.cs
```

译文表仍是日文、简体、繁体三列。

### 03 `entry-online-text`

```
Assets/OurTaiko/Runtime/Online/OnlineManager.cs
Assets/OurTaiko/Runtime/Scenes/EntryScene.cs
Assets/OurTaiko/Runtime/Scenes/PresentedScene.cs
```

### 04 `play-text`

```
Assets/OurTaiko/Runtime/Play/PauseMenuView.cs
Assets/OurTaiko/Runtime/Play/PlayScene.cs
Assets/OurTaiko/Runtime/Play/PracticeView.cs
Assets/OurTaiko/Runtime/Scenes/OptionPanel.cs
Assets/OurTaiko/Runtime/Scenes/SongLoadingScene.cs
```

### 05 `song-select-text`

```
Assets/OurTaiko/Runtime/Scenes/SongSelectManager.Search.cs
Assets/OurTaiko/Runtime/Scenes/SongSelectScene.Boards.cs
Assets/OurTaiko/Runtime/Scenes/SongSelectScene.cs
Assets/OurTaiko/Runtime/Scenes/SongSelectView.cs
```

### 06 `result-page`

```
Assets/OurTaiko/Runtime/Scenes/ResultAnalysisView.cs
Assets/OurTaiko/Runtime/Scenes/ResultArt.cs (+ .meta)
Assets/OurTaiko/Runtime/Scenes/ResultBoard.cs
Assets/OurTaiko/Runtime/Scenes/ResultScene.cs
Assets/OurTaiko/Tests/PlayMode/ResultLanguageFlowTests.cs (+ .meta)
```

切图在构建时由 `tools/make-result-art.py` 生成并嵌入 DLL。

### 07 `dan-page`

```
Assets/OurTaiko/Runtime/Play/DanPlayScene.cs
Assets/OurTaiko/Runtime/Scenes/DanExamArt.cs
Assets/OurTaiko/Runtime/Scenes/DanResultScene.cs
Assets/OurTaiko/Runtime/Scenes/DanSelectScene.cs
Assets/OurTaiko/Runtime/Scenes/DanSelectWidgets.cs
```

段位切图由 `tools/make-dan-exam-art.py` 生成并嵌入 DLL。

### 08 `flying-notes`（可选）

```
Assets/OurTaiko/Runtime/Core/GameSettings.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
Assets/OurTaiko/Runtime/Play/LaneSprite.cs
Assets/OurTaiko/Runtime/Play/LaneSpriteLayer.cs
Assets/OurTaiko/Runtime/Play/NoteArcView.cs
Assets/OurTaiko/Runtime/Play/PlayerLane.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
Assets/OurTaiko/Tests/EditMode/FlyingNoteDrawTests.cs (+ .meta)
```

### 09 `bpm-readout`

```
Assets/OurTaiko/Runtime/Core/GameSettings.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
Assets/OurTaiko/Runtime/Play/PlayScene.cs
Assets/OurTaiko/Runtime/Scenes/BpmReadout.cs (+ .meta)
Assets/OurTaiko/Runtime/Scenes/SongSelectScene.cs
Assets/OurTaiko/Runtime/Scenes/SongSelectScene.Boards.cs
Assets/OurTaiko/Runtime/Scenes/SongSelectScene.Drawing.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
```

显示设置新增 `BPM` 分组，开关 `Show BPM`（默认开），存在 `settings.json` 的
`display.showBpm`；关闭后三处读数同时隐藏。

### 10 `note-filter`

```
Assets/OurTaiko/Runtime/Core/GameSettings.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
Assets/OurTaiko/Runtime/Play/NoteLaneRenderer.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
```

音符图集（`notes_atlas.png`、`moji.png`）导入时是 Point 采样。1920 的设计在 Retina Mac 上
会被放大到 1.8 倍，Point 采样下每个纹素占 2–3 个设备像素且随音符移动来回跳，看起来像边缘在
蠕动。这个模块在运行时把音符、连打、文字、气球尾的贴图切成 Bilinear：

- 显示设置 → 渲染 → **平滑音符**，默认开启；关掉即恢复皮肤的 Point 采样。
- 每帧比较一次开关状态，改了设置暂停返回后立刻生效，不需要重开歌曲。
- 只改采样方式，不动贴图尺寸；要真正提升清晰度仍需重建资源（`maxTextureSize` 4096 + 不压缩）。

### 11 `window-mode`

```
Assets/OurTaiko/Runtime/Core/GameLoop.cs
Assets/OurTaiko/Runtime/Core/GameSettings.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
```

显示 → 渲染 顶部新增：

- **窗口模式**：全屏 / 窗口，默认全屏（保持出厂行为）。
- **窗口大小**：1280×720 / 1600×900 / 1920×1080 / 2560×1440，全部 16:9，窗口正好铺满
  1920×1080 舞台，不会多出黑边；只在「窗口模式 = 窗口」时出现。

生效点在 `DisplaySettings.Apply()`：只有模式或尺寸真的变化时才调用 `Screen.SetResolution`，
所以调其它设置项不会把玩家刚拖过的窗口弹回去。移动端平台不出这两行。

macOS 上窗口按 **2 倍像素**开：List 里的 1600×900 就是 1600×900 点（3200×1800 像素）。
显示器装不下时自动缩到能放下的最大 16:9，不会把窗口挂到屏幕外。

**跟随窗口按钮**：`GameLoop` 每 0.25 秒调一次 `DisplaySettings.ReadWindow`，把窗口真实状态读回来。
用 macOS 的绿色缩放键 / 全屏（或拖窗口边缘）改过窗口之后：

- 进了全屏（`Screen.fullScreenMode` 不再是 `Windowed`），设置里的「窗口模式」自动变成 **全屏**；
  退回窗口就变回 **窗口**，都写进 `settings.json`，下次启动按这个状态开。
- 「窗口大小」只在「窗口模式 = 窗口」时出现（全屏没有尺寸可选）；窗口尺寸刚好对上四档之一时，
  它会自动切到那一档，不是四档之一就保持原值，不额外显示「当前尺寸」。
- 刚由设置改过窗口的 0.6 秒内不读回，避免设置和窗口互相打架（`windowSettledAt`）。
- `windowApplied / appliedWindowed / appliedWindowSize / appliedScale` 改成了 **静态字段**：
  `SettingManager` 每次保存都会 `GameSettings.Clone()` 一份（经过 JSON，实例字段会重置），
  导致改任何一项设置都重新 `SetResolution`（也是窗口被弹回去的原因）。

第一版试过用 Objective-C 运行时给窗口加 `NSWindowStyleMaskResizable` + `contentAspectRatio`
做自由拖拽，实机不起作用：Unity 给不可缩放的窗口把 `contentMinSize` / `contentMaxSize`
钉成同一个值，样式改了也拖不动。那一版已删除，改成上面的固定档位。

### 12 `pause-settings`

```
Assets/OurTaiko/Runtime/Play/PauseMenuView.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
```

暂停面板是烤在预制体里的四条按钮（继续 / 重新开始 / 模式切换 / 返回选曲），设置只能从入口进，
打歌中想改偏移就得退出去。这个模块在 `Awake` 里克隆「返回选曲」那一行，清掉克隆来的点击与
`LocalizedText`，改名「游戏设置」，放在 Back 下面（y=-630，750×72），并把提示行从 -657 移到
-714 让出位置。

- 点击或键盘选中回车都会调用 `SettingsOverlay.Open()`；面板盖在暂停菜单上，关掉回到暂停菜单。
- 暂停菜单的 `HandleInput` 在 `SettingsOverlay.IsOpen` 时直接返回，避免和设置面板重复吃按键。
- 设置在面板里改了语言，关闭时 `ApplyLanguage()` 会把暂停菜单（含新入口）重新翻译。
- 只动这一处布局，其它按钮坐标保持预制体原值。

### 13 `auto-roll`

```
Assets/OurTaiko/Runtime/Core/GameSettings.cs
Assets/OurTaiko/Runtime/Core/PlaySession.cs
Assets/OurTaiko/Runtime/Core/UiText.cs
Assets/OurTaiko/Runtime/Play/PlayerLane.cs
Assets/OurTaiko/Runtime/Settings/SettingsCatalog.cs
```

设置 → 按键，在 **1P 太鼓** 和 **2P 太鼓** 两组键位末尾各加一行「自动连打」，两个开关互不影响，
默认关闭，存在 `settings.json` 的 `play.autoRollP1` / `play.autoRollP2`。

- 开关打开后，这一侧鼓在演奏中自动敲击**气球**、**くす玉**和**黄条（连打）**；普通音符、Ad-Lib、
  地雷仍然只由玩家自己敲。
- 开关打开时，它下面多出一行「自动连打档位」：**低 / 中 / 高**（界面上不显示次数），存在
  `play.autoRollLevelP1` / `play.autoRollLevelP2`，默认「中」。1P 和 2P 各存各的档位。
- 每颗长音从自己的起点开始，按档位对应的 **30 / 60 / 90 次/秒**（`PlaySettings.AutoRollSpeeds`）
  补足次数，所以掉帧会补上、不会丢分；玩家自己敲得更快时不会叠加，只按玩家的次数算。
  三档都比计分上限假定的 16.92 次/秒快，气球在快歌里也能打爆。
- 自动敲击走的是正常判定：有鼓声、鼓面闪光、气球计数、连打计数和飞出的音符，也计入成绩与回放记录。
- AutoPlay、回放 / 幽灵对战时自动跳过，不会和录制的输入打架。
- 判定偏移 B 不会把自动连打推离音符；练习模式同样可用。

## 预设与功能序号

- `core`：除 `flying-notes` 外的全部模块（含 `bpm-readout`、`note-filter`、`window-mode`、`pause-settings`、`auto-roll`）
- `full`：全部 13 个模块
- `data-only`：只装 `macos-data-root`
- `language-only`：只装 `interface-language`

| 序号 | 功能 | 展开的模块 |
| --- | --- | --- |
| 1 | 数据目录迁移 | `macos-data-root` |
| 2 | 界面与游戏内文字（含 BPM 读数） | `interface-language`、`entry-online-text`、`play-text`、`song-select-text`、`result-page`、`dan-page`、`bpm-readout` |
| 3 | 飞出音符 | `flying-notes`（自动补 `interface-language`） |
| 4 | 音符平滑 | `note-filter`（自动补 `interface-language`） |
| 5 | 窗口模式与尺寸 | `window-mode` |
| 6 | 暂停菜单设置入口 | `pause-settings`（自动补 `interface-language`） |
| 7 | 自动连打（气球 / 连打） | `auto-roll`（自动补 `interface-language`） |

## 命令

```bash
# 在补丁仓库根目录执行（下面的路径都是相对仓库根目录）

# 推荐：重置工作树 → 重放 → 编译 → 闸门 → 安装
tools/apply.sh --preset full
tools/apply.sh --preset full --no-install
tools/apply.sh --status
tools/apply.sh --restore --yes

# 直接调 patch-app.sh（工作树必须是干净的；脏树会报 local changes）
tools/patch-app.sh --list
tools/patch-app.sh --preset full --no-fetch
```

## 构建注意

`tools/apply.sh` 会自动检出切图要用的 LFS 文件；手工建工作树时才需要自己做。

新开的源码工作树默认跳过 LFS 实体文件（`GIT_LFS_SKIP_SMUDGE=1`），而结算 / 段位切图
脚本要读真实 PNG。构建前补一次：

```bash
cd tools/build/source-1.0.2-580
git -c http.proxy= -c https.proxy= lfs checkout -- \
  Assets/OurTaiko/Art/result Assets/OurTaiko/Art/dan_select \
  Assets/OurTaiko/Art/dan_result Assets/OurTaiko/Art/game
```

另外 `dotnet` 编译产物每次都会带新的模块标识，两次构建的 DLL 哈希不同是正常的；
判断是否一致请看文件大小与闸门，不要拿 sha256 比对。

## 上游更新

1. 用新 app 的 `CFBundleShortVersionString` 建 `patches/<版本>/`。
2. 在对应上游提交上开工作树，逐个重放 `manifest.txt` 里的模块。
3. 更新 `base`、模块文件、预设与依赖。
4. 重新生成合并补丁（先 `add -A`，新加的 `.cs` 才会进 diff）：

   ```bash
   git -C tools/build/source-<版本> add -A
   git -C tools/build/source-<版本> diff --cached <base> -- '*.cs' '*.meta' > play-preferences-<版本>.patch
   ```

5. 用 `--preset full --no-install` 和最少模块组合各跑一遍布局 / 译文闸门。
6. `tools/make-declaration.sh` 刷新 `patches/<版本>/declaration.txt`（模块校验和、脚本哈希、入口）。
