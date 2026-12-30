# 六图与剧情回归记录

Godot 4.8，GL Compatibility，1280 × 720。六图共输出 84 个站点画面，重点检查山门、崖顶、谷口、药院、瀑布和进谷队伍。运行时使用独立测试目录。

## 剧情与输入

- 四线无窗口通关　FULL true 5442 661 2085 140 714 0 0 0
- 联手线窗口通关　FULL true 1546 200 621 74 647 0 0 0
- 序章窗口回放　SMOKE 80 80 百毒谷 · 第一日 80
- 800 × 450 窗口输入　INPUT 32 errors []
- 历史节点与损坏备份　CHECKPOINTS true []

四线合计 5,442 步、661 次寻路、2,085 次棋盘操作、140 次存读检查。独立中篇衔接测试完成 5,476 步，最长对白两页，未检测到文字溢出。测试覆盖预设路线，尚未穷尽玩家的任意操作。

## test.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

map 1 cumulative paths 156 errors 0
map 2 cumulative paths 366 errors 0
map 3 cumulative paths 548 errors 0
map 4 cumulative paths 730 errors 0
map 5 cumulative paths 912 errors 0
map 6 cumulative paths 1094 errors 0
```

## test_physics.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

PHYSICS 1 cumulative cells=248 edges=398 blocked=186 stairs=3 failures=0
PHYSICS 2 cumulative cells=574 edges=932 blocked=410 stairs=7 failures=0
PHYSICS 3 cumulative cells=760 edges=1197 blocked=624 stairs=11 failures=0
PHYSICS 4 cumulative cells=1057 edges=1693 blocked=812 stairs=15 failures=0
PHYSICS 5 cumulative cells=1206 edges=1906 blocked=970 stairs=18 failures=0
PHYSICS 6 cumulative cells=1588 edges=2560 blocked=1155 stairs=22 failures=0
SUMMARY cells=1588 edges=2560 walls=1155 portals=1 ramps=22 rejoin=88 interruptions=84 errors=0
```

## test_actor_views.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 555.97 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 4060 Laptop GPU

ISO=true CHECKED=192 UNIQUE=[8, 64, 64] FOOT_ERROR_PX=0.0 FAIL=0
VALLEY CAST [45.0, 46.8430938720703, 43.1569061279297, 48.7000007629395] FAIL=0
```

## render_audit.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 555.97 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 4060 Laptop GPU

SHOT 1A center=0.573 draw=159
SHOT 1B center=0.42 draw=152
SHOT 1C center=0.42 draw=155
SHOT 1D center=0.42 draw=169
SHOT 1E center=0.42 draw=169
SHOT 1F center=0.42 draw=169
SHOT 1G center=0.42 draw=176
SHOT 1H center=0.516 draw=137
SHOT 1I center=0.42 draw=178
SHOT 1J center=0.42 draw=158
SHOT 1K center=0.42 draw=153
SHOT 1L center=0.516 draw=116
SHOT 1M center=0.42 draw=157
SHOT 2A center=0.613 draw=343
SHOT 2B center=0.42 draw=186
SHOT 2C center=0.42 draw=221
SHOT 2D center=0.516 draw=231
SHOT 2E center=0.516 draw=247
SHOT 2F center=0.516 draw=336
SHOT 2G center=0.42 draw=205
SHOT 2H center=0.42 draw=244
SHOT 2I center=0.42 draw=231
SHOT 2J center=0.516 draw=378
SHOT 2K center=0.516 draw=349
SHOT 2L center=0.42 draw=263
SHOT 2M center=0.48 draw=240
SHOT 2N center=0.439 draw=344
SHOT 2O center=0.516 draw=438
SHOT 3A center=0.516 draw=313
SHOT 3B center=0.42 draw=271
SHOT 3C center=0.424 draw=320
SHOT 3D center=0.42 draw=246
SHOT 3E center=0.42 draw=355
SHOT 3F center=0.42 draw=340
SHOT 3G center=0.42 draw=354
SHOT 3H center=0.42 draw=319
SHOT 3I center=0.42 draw=316
SHOT 3J center=0.445 draw=289
SHOT 3K center=0.516 draw=209
SHOT 3L center=0.445 draw=204
SHOT 3M center=0.42 draw=273
SHOT 3N center=0.42 draw=205
SHOT 4A center=0.516 draw=227
SHOT 4B center=0.42 draw=252
SHOT 4C center=0.42 draw=266
SHOT 4D center=0.42 draw=374
SHOT 4E center=0.42 draw=289
SHOT 4F center=0.42 draw=378
SHOT 4G center=0.42 draw=352
SHOT 4H center=0.42 draw=380
SHOT 4I center=0.42 draw=422
SHOT 4J center=0.516 draw=256
SHOT 4K center=0.42 draw=354
SHOT 4L center=0.516 draw=338
SHOT 4M center=0.42 draw=344
SHOT 4N center=0.42 draw=371
SHOT 5A center=0.42 draw=96
SHOT 5B center=0.42 draw=125
SHOT 5C center=0.42 draw=100
SHOT 5D center=0.42 draw=96
SHOT 5E center=0.42 draw=88
SHOT 5F center=0.42 draw=133
SHOT 5G center=0.42 draw=107
SHOT 5H center=0.42 draw=158
SHOT 5I center=0.42 draw=92
SHOT 5J center=0.42 draw=125
SHOT 5K center=0.42 draw=117
SHOT 5L center=0.42 draw=94
SHOT 5M center=0.42 draw=140
SHOT 5N center=0.42 draw=74
SHOT 6A center=0.42 draw=79
SHOT 6B center=0.42 draw=95
SHOT 6C center=0.42 draw=61
SHOT 6D center=0.42 draw=99
SHOT 6E center=0.42 draw=103
SHOT 6F center=0.42 draw=105
SHOT 6G center=0.42 draw=122
SHOT 6H center=0.42 draw=61
SHOT 6I center=0.42 draw=91
SHOT 6J center=0.42 draw=108
SHOT 6K center=0.42 draw=89
SHOT 6L center=0.42 draw=76
SHOT 6M center=0.42 draw=83
SHOT 6N center=0.42 draw=75
```

## check_kit.py

```text
MAP 1 parts=52 central_lanes=398 near_pairs=24 overlaps=0
MAP 2 parts=64 central_lanes=534 near_pairs=54 overlaps=0
MAP 3 parts=67 central_lanes=265 near_pairs=20 overlaps=0
MAP 4 parts=108 central_lanes=496 near_pairs=28 overlaps=0
MAP 5 parts=50 central_lanes=213 near_pairs=0 overlaps=0
MAP 6 parts=42 central_lanes=654 near_pairs=14 overlaps=0
```
