# 关卡组收版回归记录

Godot 4.8，独立副本，图形复测使用 GL Compatibility / OpenGL 3.3，1280 × 720。四项 Godot 测试标准错误均为空。84 个站点的图像文件逐项核对通过。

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

PHYSICS 1 cumulative cells=246 edges=394 blocked=186 stairs=3 failures=0
PHYSICS 2 cumulative cells=588 edges=973 blocked=384 stairs=7 failures=0
PHYSICS 3 cumulative cells=774 edges=1238 blocked=598 stairs=11 failures=0
PHYSICS 4 cumulative cells=1071 edges=1734 blocked=786 stairs=15 failures=0
PHYSICS 5 cumulative cells=1220 edges=1947 blocked=944 stairs=18 failures=0
PHYSICS 6 cumulative cells=1602 edges=2601 blocked=1129 stairs=22 failures=0
SUMMARY cells=1602 edges=2601 walls=1129 portals=1 ramps=22 rejoin=88 interruptions=84 errors=0
```

## test_actor_views.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 - Build 32.0.101.6795 - Compatibility - Using Device: Intel - Intel(R) Arc(TM) A770 Graphics

ISO=true CHECKED=192 UNIQUE=[8, 64, 64] FOOT_ERROR_PX=0.0 FAIL=0
```

## render_audit.gd

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 - Build 32.0.101.6795 - Compatibility - Using Device: Intel - Intel(R) Arc(TM) A770 Graphics

SHOT 1A center=0.413 draw=81
SHOT 1B center=0.413 draw=130
SHOT 1C center=0.413 draw=133
SHOT 1D center=0.413 draw=144
SHOT 1E center=0.413 draw=139
SHOT 1F center=0.413 draw=141
SHOT 1G center=0.413 draw=139
SHOT 1H center=0.413 draw=115
SHOT 1I center=0.413 draw=152
SHOT 1J center=0.413 draw=138
SHOT 1K center=0.413 draw=132
SHOT 1L center=0.413 draw=100
SHOT 1M center=0.413 draw=133
SHOT 2A center=0.413 draw=94
SHOT 2B center=0.413 draw=79
SHOT 2C center=0.413 draw=75
SHOT 2D center=0.413 draw=91
SHOT 2E center=0.413 draw=80
SHOT 2F center=0.413 draw=121
SHOT 2G center=0.413 draw=86
SHOT 2H center=0.413 draw=95
SHOT 2I center=0.413 draw=94
SHOT 2J center=0.413 draw=130
SHOT 2K center=0.413 draw=129
SHOT 2L center=0.413 draw=108
SHOT 2M center=0.413 draw=94
SHOT 2N center=0.413 draw=118
SHOT 2O center=0.413 draw=123
SHOT 3A center=0.413 draw=88
SHOT 3B center=0.413 draw=111
SHOT 3C center=0.413 draw=119
SHOT 3D center=0.413 draw=100
SHOT 3E center=0.413 draw=140
SHOT 3F center=0.413 draw=126
SHOT 3G center=0.413 draw=142
SHOT 3H center=0.413 draw=114
SHOT 3I center=0.413 draw=117
SHOT 3J center=0.413 draw=115
SHOT 3K center=0.413 draw=103
SHOT 3L center=0.413 draw=91
SHOT 3M center=0.413 draw=98
SHOT 3N center=0.413 draw=84
SHOT 4A center=0.413 draw=89
SHOT 4B center=0.413 draw=113
SHOT 4C center=0.413 draw=116
SHOT 4D center=0.413 draw=143
SHOT 4E center=0.413 draw=107
SHOT 4F center=0.413 draw=150
SHOT 4G center=0.413 draw=142
SHOT 4H center=0.413 draw=137
SHOT 4I center=0.413 draw=153
SHOT 4J center=0.413 draw=101
SHOT 4K center=0.413 draw=136
SHOT 4L center=0.413 draw=90
SHOT 4M center=0.413 draw=132
SHOT 4N center=0.413 draw=154
SHOT 5A center=0.413 draw=77
SHOT 5B center=0.413 draw=112
SHOT 5C center=0.413 draw=88
SHOT 5D center=0.413 draw=87
SHOT 5E center=0.413 draw=72
SHOT 5F center=0.413 draw=115
SHOT 5G center=0.413 draw=93
SHOT 5H center=0.413 draw=130
SHOT 5I center=0.413 draw=82
SHOT 5J center=0.413 draw=110
SHOT 5K center=0.413 draw=98
SHOT 5L center=0.413 draw=78
SHOT 5M center=0.413 draw=120
SHOT 5N center=0.413 draw=62
SHOT 6A center=0.413 draw=63
SHOT 6B center=0.413 draw=90
SHOT 6C center=0.413 draw=59
SHOT 6D center=0.413 draw=84
SHOT 6E center=0.413 draw=86
SHOT 6F center=0.413 draw=83
SHOT 6G center=0.413 draw=92
SHOT 6H center=0.413 draw=59
SHOT 6I center=0.413 draw=79
SHOT 6J center=0.413 draw=102
SHOT 6K center=0.413 draw=78
SHOT 6L center=0.413 draw=74
SHOT 6M center=0.413 draw=81
SHOT 6N center=0.413 draw=58
```

## check_kit.py

```text
MAP 1 parts=65 central_lanes=394 near_pairs=60 overlaps=0
MAP 2 parts=77 central_lanes=579 near_pairs=70 overlaps=0
MAP 3 parts=67 central_lanes=265 near_pairs=20 overlaps=0
MAP 4 parts=108 central_lanes=496 near_pairs=29 overlaps=0
MAP 5 parts=50 central_lanes=213 near_pairs=0 overlaps=0
MAP 6 parts=42 central_lanes=654 near_pairs=14 overlaps=0
```
