# 六图与剧情回归记录

Godot 4.8，GL Compatibility，1280 × 720。六图共输出 84 个站点画面，重点检查山门、崖顶、谷口、药院、瀑布和进谷队伍。运行时使用独立测试目录。

## 剧情与输入

另用 Windows Desktop 预设导出独立 PCK，在工程目录外用 Godot 4.8 加载。导出包的 37 项窗口操作和四条剧情线通关测试均通过。

- 四线无窗口通关　FULL true 5442 661 2085 140 714 0 0 0
- 联手线窗口通关　FULL true 1546 200 621 74 647 0 0 0
- 序章窗口回放　SMOKE 80 80 百毒谷 · 第一日 80
- 800 × 450 和 1280 × 720 窗口输入　INPUT 37 errors []
- 历史节点与损坏备份　CHECKPOINTS true []

四线合计 5,442 步、661 次寻路、2,085 次棋盘操作、140 次存读检查。测试覆盖预设路线，尚未穷尽玩家的任意操作。

## 画面与角色

[十处日景](../../实机/15·十处日景.png) 使用山门、报名桌、听竹亭、崖顶、谷口、药庐月门、瀑布、问诊桌、药院、武堂的实机画面。按三像素间隔对截图采样，统计亮度大于 0.85 的比例，门槛为 3%。云海占比较高的崖顶单独保留原测值。

在 84 个站点读取站姿精灵非透明区域的上下沿，投影到屏幕测量实际身高和中心。两种寻路界面各检查 84 次。热区测试用临时全开列表，另以正常剧情输入复核任务限制和按键操作。

[主角面部对比](../../实机/14·主角面部对比.png) 左侧为旧帧，右侧为修正帧。80 个可见脸部的朝向与步态组合同时检查脸部范围之外的像素。实机另测待机、走、跑的 192 种组合与脚底位置。

## 材质

399 个装配实例与分块后的地表、屋舍、植被和水体共用米制采样网格。角色按纹理区域和实际投影平面计量。两个模式均逐图完成，图形模式额外读取标定板。数值是材质采样密度，并非最终屏幕分辨率。

## art/test_actors.gd

```text
演员 18 原图帧 1024 站姿 120 特殊敌人 192 四向兼容 288 脚底行 { 58: 1008, 56: 16 } 脸部 80 问题 0 耗时 866 ms
ACTORS faces=80 FAIL=0
```

## texel_audit.gd

```text
TEXEL GPU cells/metre (24, 24)
TEXEL map 1 meshes 157 errors 0
TEXEL map 2 meshes 175 errors 0
TEXEL map 3 meshes 165 errors 0
TEXEL map 4 meshes 191 errors 0
TEXEL map 5 meshes 108 errors 0
TEXEL map 6 meshes 123 errors 0
TEXEL { "mineral": 399, "surface": 408, "basin": 3, "peaks": 4, "foliage": 30432, &"actor": 20, "water": 3, "cascade_stone": 2, "cascade": 2, "cascade_spray": 2 } triangles=1881963 range=(23.8806, 24.0) px/m FAIL=0
```

## test_views.gd

```text
DAY 1A >0.85 5.08%
DAY 1B >0.85 4.46%
DAY 1H >0.85 12.71%
DAY 1L >0.85 23.02%
DAY 2A >0.85 4.26%
DAY 2D >0.85 4.64%
DAY 2F >0.85 6.41%
DAY 2J >0.85 4.64%
DAY 2O >0.85 3.57%
DAY 4J >0.85 3.98%
VIEWS 84 HERO 0.1341–0.1341 MARKERS 168 FAIL 0
```

## test.gd

```text
map 1 cumulative paths 156 errors 0
map 2 cumulative paths 366 errors 0
map 3 cumulative paths 548 errors 0
map 4 cumulative paths 730 errors 0
map 5 cumulative paths 912 errors 0
map 6 cumulative paths 1094 errors 0
```

## test_physics.gd

```text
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
ISO=true CHECKED=192 UNIQUE=[8, 64, 64] FOOT_ERROR_PX=0.0 FAIL=0
VALLEY CAST [45.0, 46.8430938720703, 43.1569061279297, 48.7000007629395] FAIL=0
```

## render_audit.gd

这里的 center 取脚底上方 1.1 米的世界坐标，和上方按可见像素计算的站姿中心略有不同。draw 包含镜头里可见物体的提交次数，随遮挡和显卡变化。

```text
SHOT 1A center=0.578 draw=175
SHOT 1B center=0.588 draw=165
SHOT 1C center=0.588 draw=159
SHOT 1D center=0.588 draw=162
SHOT 1E center=0.588 draw=166
SHOT 1F center=0.588 draw=184
SHOT 1G center=0.588 draw=190
SHOT 1H center=0.582 draw=138
SHOT 1I center=0.588 draw=191
SHOT 1J center=0.588 draw=184
SHOT 1K center=0.588 draw=156
SHOT 1L center=0.582 draw=113
SHOT 1M center=0.588 draw=171
SHOT 2A center=0.578 draw=355
SHOT 2B center=0.588 draw=285
SHOT 2C center=0.588 draw=270
SHOT 2D center=0.588 draw=257
SHOT 2E center=0.588 draw=269
SHOT 2F center=0.579 draw=432
SHOT 2G center=0.588 draw=305
SHOT 2H center=0.588 draw=329
SHOT 2I center=0.588 draw=369
SHOT 2J center=0.588 draw=389
SHOT 2K center=0.588 draw=340
SHOT 2L center=0.588 draw=296
SHOT 2M center=0.588 draw=255
SHOT 2N center=0.585 draw=408
SHOT 2O center=0.579 draw=446
SHOT 3A center=0.582 draw=325
SHOT 3B center=0.588 draw=296
SHOT 3C center=0.587 draw=354
SHOT 3D center=0.588 draw=284
SHOT 3E center=0.588 draw=388
SHOT 3F center=0.588 draw=387
SHOT 3G center=0.588 draw=424
SHOT 3H center=0.588 draw=368
SHOT 3I center=0.588 draw=381
SHOT 3J center=0.586 draw=323
SHOT 3K center=0.582 draw=263
SHOT 3L center=0.586 draw=223
SHOT 3M center=0.588 draw=290
SHOT 3N center=0.588 draw=236
SHOT 4A center=0.582 draw=219
SHOT 4B center=0.588 draw=251
SHOT 4C center=0.588 draw=292
SHOT 4D center=0.588 draw=407
SHOT 4E center=0.588 draw=384
SHOT 4F center=0.588 draw=390
SHOT 4G center=0.588 draw=378
SHOT 4H center=0.588 draw=399
SHOT 4I center=0.588 draw=452
SHOT 4J center=0.582 draw=287
SHOT 4K center=0.588 draw=391
SHOT 4L center=0.582 draw=294
SHOT 4M center=0.588 draw=439
SHOT 4N center=0.588 draw=450
SHOT 5A center=0.588 draw=133
SHOT 5B center=0.588 draw=189
SHOT 5C center=0.588 draw=143
SHOT 5D center=0.588 draw=97
SHOT 5E center=0.588 draw=108
SHOT 5F center=0.588 draw=164
SHOT 5G center=0.588 draw=133
SHOT 5H center=0.588 draw=159
SHOT 5I center=0.588 draw=89
SHOT 5J center=0.588 draw=121
SHOT 5K center=0.588 draw=112
SHOT 5L center=0.588 draw=99
SHOT 5M center=0.588 draw=133
SHOT 5N center=0.588 draw=77
SHOT 6A center=0.588 draw=118
SHOT 6B center=0.588 draw=146
SHOT 6C center=0.588 draw=98
SHOT 6D center=0.588 draw=130
SHOT 6E center=0.588 draw=138
SHOT 6F center=0.588 draw=128
SHOT 6G center=0.588 draw=143
SHOT 6H center=0.588 draw=64
SHOT 6I center=0.588 draw=88
SHOT 6J center=0.588 draw=107
SHOT 6K center=0.588 draw=87
SHOT 6L center=0.588 draw=77
SHOT 6M center=0.588 draw=83
SHOT 6N center=0.588 draw=70
```

## check_kit.py

```text
MAP 1 parts=52 central_lanes=398 near_pairs=24 overlaps=0
MAP 2 parts=80 central_lanes=534 near_pairs=54 overlaps=0
MAP 3 parts=67 central_lanes=265 near_pairs=20 overlaps=0
MAP 4 parts=108 central_lanes=496 near_pairs=28 overlaps=0
MAP 5 parts=50 central_lanes=213 near_pairs=0 overlaps=0
MAP 6 parts=42 central_lanes=654 near_pairs=14 overlaps=0
```
