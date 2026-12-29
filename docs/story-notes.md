# 归潮篇剧情联调记录

**八章台词已定稿，可随主体打包。** 游戏读取 [tales.gd](../story/tales.gd) 和 [voyage.json](../story/voyage.json)。三小时首玩路线包含探索、夜战与通关后的峰顶后日谈。详见[分段流程](归潮篇三小时流程.md)和[离线剧本](归潮篇剧本.html)。

## 主体接口

- 第一、二章保留原有动画页码和存档步数。旧档停在 `step=16` 时，下一步是青溪家门的 `reunion`。父亲乘送药的飞艇往返天柱山。宗门名为归雁门。
- 第三至八章共 67 个事件，每条路线会经过其中 59 个。五处新选择连同第二章的回应合计 64 种组合。主线战斗依次为芦影貉、巡灯鸢、雾角鹿、镜中客、镇钟兽、倒流之鲲。石头和小竹通过玉中的回音援护。
- `river/route.gd` 读取 `side_stories` 和 `night_stories`。前者按五条托付的 18 个阶段编号索引，后者以十四位居民的显示名索引。夜间初胜后先显示对白，合上对白时发放奖励。重战只进入试剑。
- `river/practice.gd` 采用不依赖玉璧的帮助提示，适用于尚未拾玉和离玉测灵的情况。`river/game.gd` 只在主线封家书时记录结局印鉴。替驿卒封信不会改变这枚印。
- 如果需要把阅读稿和自测工具收入源码包，可一并包含 `docs/归潮篇剧本.html`、`docs/归潮篇三小时流程.md`、`tools/export_story_reading.py`、`tools/check_voyage_text.gd`、`tools/check_night_tales.gd`。运行游戏无需这些文件。

## 回信与清河镇

- 第八章仍用原事件 `home_letter`。路线刷新时根据原有 `truth` 标记选回信，未设置时读 `study`。将对应的 `replies` 插在 `lines` 第 `reply_at` 页之前，页码从零开始。门牌、印鉴、任务、六处选择和存档结构沿用原版。
- `tools/check_voyage_text.gd` 对 64 种路径逐条检查所选回信，模拟读档并确认完整页序。`tools/export_story_reading.py` 同时导出街坊、送信、家中物件、开场重访和 46 户的日夜见闻。
- 街坊日夜与回访在 `river/streets.gd`，保留人物下标和跑腿顺序。屋里说的话要同时维护 `tools/diorama/north_rooms.py`、`tools/diorama/south_rooms.py` 对应源数据和 `river/houses.json`，手艺动作另见 `river/touch.gd`。

## 测试记录

Godot 4.8 的合并工程通过了开场两章、鼠标流程和后六章的两条互补路线检查。覆盖全部 67 个事件、五条托付、十二处藏物，还有十四场夜间初战、存读和重战。

`check_voyage_text.gd` 在内存中遍历 64 种选择组合。离线剧本的 64 条路径已逐条与剧情表对照。若更新人物名、事件顺序或剧情文字，可重新运行上述检查，再用 `python tools/export_story_reading.py` 更新阅读稿。
