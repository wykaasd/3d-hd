# 落霞岭

清河镇以北的山路，全程与村、镇共用一个世界。场景取材于南京栖霞山的青石登山道、临水栈道、秋林和寺墙。栖云楼、丹枫台和路线属于游戏设计。树冠由海拔决定色调，林中同一高度的树也保留枝叶明暗和物候差异。

## 试玩

要实机走动验收，打开 `luoxia/review.tscn` 按 F6。开场俯瞰整座唐门，用 WASD 落回山门前，主键盘 0 可随时在山中切回全景。按 1 至 9 依次前往山门、练武场、旧药道口、落霞山口、百炼坊、千机殿、天机阁、栖云楼和丹枫台。该入口不读取或改写角色存档。按 H 隐藏界面，F6 在游戏窗口内切换时辰，F9 返回当前时刻。

山路树冠在生成时依据路面和高差分层。靠近镜头的树叶只在人物轮廓附近让开。建筑和路牌先检查外框，再用实际模型检测头、胸和下身三条视线。连续遮挡 0.18 秒才扩大范围，空隙短于 0.46 秒时保持原状态。唐门山门内外采用不同的过门位置，跨过门槛后门楼和前墙一起让开。V 全山视角恢复建筑。

重建唐门建筑时，从工程根目录用 Blender 的 Python 运行 `blender/tang_school.py`。入口调用同目录的 `tang_gate.py`、`tang_flanks.py`、`tang_hall.py` 和 `tang_court.py`，输出 `blender/tang_school.blend` 和 `models/tang_school.glb`。再运行同目录的 `estate.py` 重建两翼、主殿、弟子、桥梁与长阶，输出 `estate.blend` 和 `models/estate.glb`。千机殿及山门题字和入院镜头由 `tangmen/school.gd` 控制。

用 Godot 4.8 打开 `luoxia/preview.tscn` 按 F6，或在 Windows 上双击 `ridge_view.cmd`，直接查看地图和四人。← / → 切换景点，0 看全山，1 回唐门，2–5 依次查看唐明伟、谭祥贵、顾嘉诚、谭博之。按住左键旋转视角，滚轮缩放，H 隐藏名牌和操作提示。独立查看使用秋日光照，不读写存档。

## 在完整工程中步行

Godot 4.8 打开项目。F5 从青溪村开始。单独打开 `luoxia.tscn` 按 F6 从山口开始。Windows 也可双击 `luoxia.cmd`，支持把 `GODOT_BIN` 设为编辑器可执行文件的完整路径。首次导入需要等待纹理和模型转换。运行只需要 Godot。

1. 走出清河镇北门。青黄枫林中有一方山碑。照枫湖可以过石拱桥，也能走西岸洗心亭或东岸山寺旧址。三条路线在古道入口相接。
2. 走过金黄的栖霞古道，向西绕过山壁，经过听瀑栈道。丹砂谷往东可探断桥，桥尽头需折返。
3. 高处的石阶通向丹枫台。按 E 看云散楼现，移动、旋转或再按 E 返回。V 可切换全景，H 隐藏界面。
4. 栖霞古道中段可转入旧药道，丹砂谷以西可进唐门。院中常驻[唐门四人](../tangmen/README.md)，可自由走近观察。
5. 按 M 查看十五处地点、地图和行路目标。点左侧地名或图上印记，选择“循路前往”。行走中按 Shift 加速，WASD 取消自动行走。山路没有进度门槛。

## 交接坐标

| 地点 | Godot X | 地面 Y | Godot Z |
| --- | ---: | ---: | ---: |
| 清河镇北门牌楼 | 182 | 7.19 | -67 |
| 城墙和山路的交界 | 182 | 7.19 | -70 |
| 旧镇地面网格北端 | 182 | 7.19 | -74 |
| 照枫湖拱桥顶 | 174 | 10.26 | -99 |
| 听瀑栈道中央 | 134 | 19 | -133 |
| 旧药道谷底 | 164 | 15.95 | -132 |
| 唐门练武场 | 164 | 23.3 | -154 |
| 百炼坊 | 121 | 27.6 | -152 |
| 千机殿 | 164 | 40.8 | -184 |
| 天机阁 | 203 | 43.8 | -184 |
| 丹枫台 | 161 | 35.8 | -169 |
| 栖云楼庭院 | 139 | 43 | -187 |

- 地图和路线点使用 `[x,z]`，北方为负 Z。建模坐标沿用项目转换 `Blender (x,-z,y)`。地表坐标与角色脚下的 0.02 偏移分开。
- `main.tscn` 中的 Luoxia 节点负责运行时组装。`luoxia.tscn` 继承主场景，只覆盖起点。村镇脚本保留原有场景、物品、任务与玩家。山口以北使用山地高度和同一张半单位间距的 A* 网格。
- `luoxia.json` 保存地名、行路、平台和池塘。各段顶点采用 `[x,z,地面高度]`，宽度为全宽。木栈道和石拱桥按桥面计算高度。断桥、楼台、题字、互动半径和山壁装饰另在 `luoxia.gd`、`luoxia/masonry.gd` 中定位。移景时同步核对它们。
- `luoxia/land.gd` 提供地表网格、可行走区域、桥面及台阶高度。`luoxia/forest.gd` 按区批量绘制树、草与落叶。色阶由 `luoxia.gd` 的 `autumn(y)` 归一化，配色在 `maple.gdshader` 和 `forest_floor.gdshader`。
- 地图使用 `luoxia/atlas.gd` 的投影。改动路网后用安装了 Playwright Core 和 Chrome 的 Node 环境执行 `node tools/luoxia_chart.cjs`，再运行 `godot --headless --path . --script tools/estate_chart.gd` 写入唐门各院，最后让 Godot 重新导入 `art/luoxia.png`。城镇路网无需重绘。
- 到访标记 `ridge_*` 随原存档的 `seen` 保存。山林、草地、湖水、建筑跟随主工程日历变化。F6–F9 预览期间保留原进度。

## Blender 资产

山门与练武场的基础模型见 `blender/tang_school.blend`，人物及骨架见 `blender/tangmen.blend`。对应运行时资源为 `models/tang_school.glb` 和 `models/tangmen/` 下的四个 GLB。前庭以 `luoxia.json` 中的 `school` 为原点，山城其它建筑采用全局坐标。地台、楼梯与桥面由 `tangmen/terraces.gd` 定义，弟子和工匠由 `tangmen/disciples.gd` 摆放。改动行走范围后运行 `godot --headless --path . --script tools/navigation.gd -- --bake`。

用 Blender 打开 `blender/luoxia.blend` 可查看七个可编辑模块。运行时加载 `models/luoxia.glb` 中每个对象的局部网格。建筑正面朝 Godot +Z，地面中心为原点。保持对象名、单位缩放和顶点色属性 `Paint`。地形、石阶、桥和林木由 Godot 按路线生成，Blender 文件内只摆放模型库。

| 对象 | 用途 |
| --- | --- |
| MistLodge / MaplePavilion | 栖云楼、洗心亭 |
| TempleWall / StonePagoda | 六米漏窗红墙、五层石塔 |
| StoneLamp / Tablet / OldPine | 路灯、题字山碑、古松 |

下面的命令在工程根目录执行。重建脚本会覆盖同名 Blend 和 GLB，手工修模前另存副本。建模已用 Blender Python 5.3.1 测试。

```sh
blender -b -t 4 --python blender/luoxia.py
godot --headless --path . --import
```

## 检查

把 `godot` 换成本机 Godot 4.8 控制台程序。落霞岭检查使用独立的 `user://ridge_check.json`。图形模式可设置 `RIDGE_CAPTURE_DIR` 为已存在的截图目录，默认写入 `screenshots/luoxia_*.png`。原工程的 `--check` 另会重写村镇截图，建议在临时工作副本运行。

```sh
godot --headless --path . -- --check-ridge
godot --path . -- --check-ridge
godot --path . -- --check
```

场景参考来自[江苏省林业局的栖霞山虎山森林步道介绍](https://lyj.jiangsu.gov.cn/art/2024/5/22/art_88444_11250365.html)与[南京市文联的栖霞秋景记录](https://wl.nanjing.gov.cn/wlzx/202512/t20251209_5709911.html)。项目保留原有角色、树木贴图和音频。未引入景区照片。
