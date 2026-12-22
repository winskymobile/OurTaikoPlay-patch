# 1.0.5-858 补丁集

- 目标 app：OurTaikoPlay `1.0.5-858`。
- 上游基线：`05c0c889fb1f1cc4b2f5e1ecd38bf04978a7d095`（该基线的提交数为 858）。
- 从 1.0.5-855 完整补丁移植，适配 856–858 的服务器线路切换、在线设置与演出帧耗时优化等上游变化；构建脚本补上 `-unsafe` 以编译 858 新增的 Burst 角色蒙皮代码。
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
