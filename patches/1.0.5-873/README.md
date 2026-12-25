# 1.0.5-873 补丁集

- 目标 app：OurTaikoPlay `1.0.5-873`。
- 上游基线：`b871e7f58651d8e894611f3b16ce6ab2b3ea2c3a`（该基线的提交数为 873）。
- 从 1.0.5-858 完整补丁移植，适配 859–873 的远程双人、在线状态与好友上线通知、结算评价板新图标 / 文案、歌单后台解析、登录面板优化等上游变化。
- 解决 `PlayerLane`、`SongLoadingScene` 与设置本地化表的合并冲突；同时恢复了先前移植中遗漏的 `ResultBoard.BindOptions()` 调用，选曲选项徽章重新正常绑定。
- 功能包括 macOS 数据目录、简繁译文与字体、结算 / 段位切图、飞出音符、BPM 读数、音符平滑、窗口模式、暂停菜单设置入口、自动连打，以及练习 / 段位低分配优化。
- 安装前按版本备份原版 Core / Runtime，分别检查字段布局并校验译文；默认不启动游戏。

```sh
# 构建、检查并安装，保持游戏关闭
tools/apply.sh --preset full

# 仅构建和检查
tools/apply.sh --preset full --no-install

# 查看安装状态
tools/apply.sh --status

# 还原本版本原版 DLL
tools/apply.sh --restore --yes
```

验证包括基线补丁重放、Core / Runtime 编译、字段布局、译文、嵌入 PNG、安装程序集哈希及设置文件合并；不启动游戏。
