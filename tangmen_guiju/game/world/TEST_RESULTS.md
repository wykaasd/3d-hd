# 六图与剧情回归记录

Godot 4.8，GL Compatibility，GeForce RTX 4060 Laptop GPU。1280 × 720 和 1920 × 1080 两种分辨率下，84 个站点的取景与 168 个地图热区均通过。下方未单列分辨率的数值取自 1280 × 720。运行时使用独立测试目录。

## 剧情与输入

另用 Windows Desktop 预设导出独立 PCK，在工程目录外用 Godot 4.8 加载。导出包的 37 项窗口操作和四条剧情线通关测试均通过。

- 四线无窗口通关　FULL true 5442 661 2085 140 714 0 0 0
- 联手线窗口通关　FULL true 1546 200 621 74 647 0 0 0
- 序章窗口回放　SMOKE 80 80 百毒谷 · 第一日 80
- 800 × 450 和 1280 × 720 窗口输入　INPUT 37 errors []
- 历史节点与损坏备份　CHECKPOINTS true []

四线合计 5,442 步、661 次寻路、2,085 次棋盘操作、140 次存读检查。测试覆盖预设路线，尚未穷尽玩家的任意操作。

## 画面与角色

[十处日景](../../实机/15·十处日景.png) 使用山门、报名桌、听竹亭、崖顶、谷口、药庐月门、瀑布、问诊桌、药院、武堂的实机画面。按三像素间隔对截图采样，统计亮度大于 0.85 的比例，门槛为 3%。十处均达标。1920 × 1080 下的最低值为药院 3.21%。

在 84 个站点读取站姿精灵非透明区域的上下沿，投影到屏幕测量实际身高和中心。两种寻路界面各检查 84 次。热区测试用临时全开列表，另以正常剧情输入复核任务限制和按键操作。

[主角面部对比](../../实机/14·主角面部对比.png) 左侧为旧帧，右侧为修正帧。80 个可见脸部的朝向与步态组合同时检查脸部范围之外的像素。实机另测待机、走、跑的 192 种组合与脚底位置。

## 材质

399 个装配实例与分块后的地表、屋舍、植被和水体共用米制采样网格。角色按纹理区域和实际投影平面计量。两个模式均逐图完成，图形模式额外读取标定板。数值是材质采样密度，并非最终屏幕分辨率。

## 光影复测

基准为 `3928db1`。两版都用 `render_audit.gd` 不加站点筛选，按相同顺序以 `--fixed-fps 30` 采集原始 PNG。额外对照同一组黄昏、入夜和下雨机位。山门、药院保留日光高亮，半影补光不再把中间调拉向白色。

用固定的地面局部检查细碎明暗。坐标从左上角起，含左上端点，不含右下端点。亮度按 RGB 的 0.213、0.715、0.072 加权，表中为原亮度和 7 × 7 高斯平滑结果的平均绝对差，标准差参数 1.4，单位为 8 位灰阶。指标也会计入缝隙和影子边沿，仅用于相同机位的局部对照。

|机位|取样范围|改前|改后|变化|
|---|---|---:|---:|---:|
|[药院 2O](../../实机/09·药院晒架.png)|(414, 473) 至 (850, 540)|15.72|11.96|−24%|
|[瀑布 2F](../../实机/11·谷北瀑布.png)|(226, 414) 至 (480, 504)|14.85|9.49|−36%|
|[药庐 5F](../../实机/16·药庐灯影.png)|(240, 478) 至 (480, 589)|6.09|5.10|−16%|

`test_lighting.gd` 的两次投影测试保持相机不动，加入只投影的挡板。第一项对同一批可见人物像素采样，第二项在药庐灯旁的地板取 81 个点。其余检查覆盖贴图分层、晒架和灯座落点、同伴避让、[血室](../../实机/17·血室石榻.png)与识海切换及俯视状态。

```text
ACTOR shadow_ratio=0.75 lit=(0.6765, 0.5492, 0.4624, 1.0) shade=(0.5137, 0.4105, 0.3424, 1.0)
LANTERN floor=0.599 blocked=0.426
LIGHTING checks=566 FAIL=0
```

### 局部灯影开销

同一版游戏、同一固定机位，仅切换可见点光源的阴影，方向光保持不变。关闭垂直同步，每组预热 12 帧后采样 180 帧，用相邻两次渲染结束的时间差计时。表内是本机窗口渲染数据，不包含跑图、切图或剧情界面，集显和其他机器的开销尚未实测。

|机位|投影灯数|关闭时中位耗时|开启时中位耗时|开启时第 90 百分位|
|---|---:|---:|---:|---:|
|5F 药庐|7|1.73 ms|3.19 ms|5.24 ms|
|5H 暗阶|7|1.36 ms|2.72 ms|4.73 ms|
|6J 石榻|4|1.20 ms|1.97 ms|2.99 ms|
|3A 后山|1|1.76 ms|2.21 ms|2.73 ms|

## art/test_actors.gd

```text
演员 18 原图帧 1024 站姿 120 特殊敌人 192 四向兼容 288 脚底行 { 58: 1008, 56: 16 } 脸部 80 问题 0 耗时 644 ms
ACTORS faces=80 FAIL=0
```

## texel_audit.gd

```text
TEXEL GPU cells/metre (24, 24)
TEXEL map 1 meshes 157 errors 0
TEXEL map 2 meshes 175 errors 0
TEXEL map 3 meshes 165 errors 0
TEXEL map 4 meshes 193 errors 0
TEXEL map 5 meshes 108 errors 0
TEXEL map 6 meshes 123 errors 0
TEXEL { "mineral": 399, "surface": 410, "basin": 3, "peaks": 4, "foliage": 30468, &"actor": 20, "water": 3, "cascade_stone": 2, "cascade": 2, "cascade_spray": 2 } triangles=2042053 range=(23.8806, 24.0) px/m FAIL=0
```

## test_views.gd

```text
DAY 1A >0.85 5.98%
DAY 1B >0.85 3.71%
DAY 1H >0.85 16.8%
DAY 1L >0.85 26.11%
DAY 2A >0.85 5.47%
DAY 2D >0.85 3.7%
DAY 2F >0.85 4.69%
DAY 2J >0.85 4.17%
DAY 2O >0.85 3.27%
DAY 4J >0.85 3.47%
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
SHOT 3A center=0.582 draw=457
SHOT 3B center=0.588 draw=678
SHOT 3C center=0.587 draw=591
SHOT 3D center=0.588 draw=697
SHOT 3E center=0.588 draw=666
SHOT 3F center=0.588 draw=661
SHOT 3G center=0.588 draw=640
SHOT 3H center=0.588 draw=474
SHOT 3I center=0.588 draw=617
SHOT 3J center=0.586 draw=1059
SHOT 3K center=0.582 draw=908
SHOT 3L center=0.586 draw=650
SHOT 3M center=0.588 draw=694
SHOT 3N center=0.588 draw=667
SHOT 4A center=0.582 draw=232
SHOT 4B center=0.588 draw=256
SHOT 4C center=0.588 draw=297
SHOT 4D center=0.588 draw=409
SHOT 4E center=0.588 draw=388
SHOT 4F center=0.588 draw=391
SHOT 4G center=0.588 draw=379
SHOT 4H center=0.588 draw=399
SHOT 4I center=0.588 draw=452
SHOT 4J center=0.582 draw=287
SHOT 4K center=0.588 draw=391
SHOT 4L center=0.582 draw=294
SHOT 4M center=0.588 draw=441
SHOT 4N center=0.588 draw=450
SHOT 5A center=0.588 draw=297
SHOT 5B center=0.588 draw=562
SHOT 5C center=0.588 draw=362
SHOT 5D center=0.588 draw=377
SHOT 5E center=0.588 draw=298
SHOT 5F center=0.588 draw=467
SHOT 5G center=0.588 draw=408
SHOT 5H center=0.588 draw=477
SHOT 5I center=0.588 draw=199
SHOT 5J center=0.588 draw=306
SHOT 5K center=0.588 draw=477
SHOT 5L center=0.588 draw=352
SHOT 5M center=0.588 draw=557
SHOT 5N center=0.588 draw=298
SHOT 6A center=0.588 draw=234
SHOT 6B center=0.588 draw=300
SHOT 6C center=0.588 draw=161
SHOT 6D center=0.588 draw=205
SHOT 6E center=0.588 draw=346
SHOT 6F center=0.588 draw=259
SHOT 6G center=0.588 draw=285
SHOT 6H center=0.588 draw=92
SHOT 6I center=0.588 draw=132
SHOT 6J center=0.588 draw=234
SHOT 6K center=0.588 draw=182
SHOT 6L center=0.588 draw=171
SHOT 6M center=0.588 draw=184
SHOT 6N center=0.588 draw=172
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
