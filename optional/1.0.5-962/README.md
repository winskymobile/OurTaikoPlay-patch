# 1.0.5-962 暂缓功能（保留，不参与当前补丁）

本目录保存从 `1.0.5-962` 主补丁中移出的功能实现，基线为
`e651aeb9c3d3038b993b0a3a6db5bf38d99781c7`。这些代码不包含在
`patches/1.0.5-962/01-complete.patch` 与 `manifest.txt` 中，运行时不会启用或显示。

当前仅保留：

- `removed-features.patch`：飞出音符的绘制方式选项（图片 / 精灵）及精灵绘制实现
  （`NoteArcView`、`LaneSprite`、`LaneSpriteLayer`、显示设置行和相关测试）。
  主线仍保留「飞出数量」设置。

音符平滑和练习 / 段位低分配优化已重新并入当前 962 主补丁（见 `patches/1.0.5-962/README.md`），
因此不再列在此暂缓补丁中。

来源：提交 `55da1f9` 的 `patches/1.0.5-962/01-complete.patch` 中的对应实现。

## 后续恢复方式

在已应用当前 `1.0.5-962` 主补丁的源码树中执行：

```sh
git apply --3way /path/to/optional/1.0.5-962/removed-features.patch
```
