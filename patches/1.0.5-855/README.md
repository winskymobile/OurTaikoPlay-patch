# 1.0.5-855 补丁集

- 目标 app：OurTaikoPlay `1.0.5-855`。
- 上游基线：`66eb08460c1453b3a785e10a55ec84aab55ed1ef`（该基线的提交数为 855）。
- 从 1.0.5-851 完整补丁直接移植（无冲突），保留 852–855 上游的 Don 演出修正、UI 字体材质修复与在线歌单 / 分类多语言命名等改动。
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
