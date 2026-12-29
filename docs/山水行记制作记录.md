# 青溪初晓 · 山水行记

本工程基于本地 `main` 的 `812e71b`。默认的青溪村、秋收路、清河镇与落霞岭使用像素人物。主线、溪桥过场、出入口和日夜系统保留。新增的五处风景沿原路网串联。原工作目录里的八章《归潮篇》已接到同一个主菜单，三格存档各自独立。

## 已完成的基线

- `tools/hd2d/capture.gd` 复用玩家镜头。原版实机在同级目录 `青溪初晓-HD2D验收/main`，首批换角在 `pixel`。
- `trails/world.json`、`trails/wharf/world.json` 及同级 `routes.json` 使用米，平面坐标为 X、Z，第三项为高程。原主路和三座旧码头作为接缝基准保留。山路沿用落霞山自己的连续高度场。
- `node <skill>/scripts/check-world.mjs <world.json>` 和 `node <skill>/scripts/check-views.mjs <world.json> --route all` 已通过两处白模。牛车后两棵树的树冠曾遮住侧路，已将它们移到风车后侧。旧栈桥前两条船在规划中分向内湾。
- 同级验收目录的白模存档中 `白模-秋收路` 与 `白模-清河埠` 由 `blockout.mjs` 输出，保留原始 JSON、离线 HTML、平面图、GLB 和 Godot 预览。这些只用来评估走法和视线。
- 复用同一项目已有的像素主角、居民与动物图集。主角 8 向，每向待机 4、走 8、跑 8 帧。居民前后图按身份分配，在运行时派生走路和手势。图录、唐门远景也使用像素人物。Godot 4.8 上人物动作 211 项与 109 人图录 28 页通过。

## 模型与引擎

- 货船依时辰进出，泊在码头之间会横穿木桥。因此把两艘船的航路移到外侧，重新生成 `白模-清河埠-外泊` 并保留初稿。以外泊版本校验最终几何。
- Blender 工程 `blender/trails.blend`，导出 `models/trails.glb`。13 个新网格组分别组织田埂、岸坡、台阶、桨叶、荷叶、灯盏等。运行 `blender -b --factory-startup --python-exit-code 1 -P blender/trails.py` 可从源码重建。脚本会覆盖这两个派生文件，手动编辑原生场景后先另存。原主路和旧栈桥用 Reference 集合线框校准高度，未重复导出。落霞岭地形由游戏已有的连续高度场生成。
- 编号 UV1.x 区分木、石、土、铜、纸灯、绸、草叶、草坡、花瓣和水。模型文件用顶点色。Godot 材质读取项目已有纹理和共用反射视口，灯光与雨雪日夜同步。空地按原图集的树和麦垄局部让路。游戏里保留三维场景，玩家、居民和动物用二维像素图显示。
- `check-modeling.mjs` 将两套白模与当前 JSON、GLB 对比，布局一致。`check-views.mjs <world.json> --route all --model models/trails.glb` 修正风车轴、灯穗和芦苇遮挡后，442 + 192 个机位及 4 个目标均无报告。`blender -b blender/trails.blend -P <skill>/scripts/check-clearance.py -- <world.json> <routes.json> --spacing 0.07 --step 0.14` 两组 3244 与 1345 个采样通过。以上范围只包括田间、栈道和旧地面接缝，支点检查与游戏内碰撞分开。
- `godot --headless --path . --script res://tools/navigation.gd -- --bake` 已烘焙，去掉末尾两个参数重检通过 271566 格。曾因模型颜色过深重新校正 glTF 的线性顶点色，还移动了外岸遮镜的树带。
- 行记界面插图由 Godot 实机生成。目标位置、镜头与五景文字见 `trails/journey.gd`。每景的标识写到原有的 seen 数组，预览不写入存档。

## 运行和检查

- Godot 4.8 兼容渲染器，默认进入 `dawn/title.tscn`。开始游戏和继续游戏都指向 `main.tscn`。山水试玩走同一个场景，不读写主线进度。归潮篇从 `diorama/game.tscn` 进入，使用 `story/tales.gd`、`story/voyage.json`。场景、通行和存档坐标保持各自原有的单位。
- `tools/hd2d/check_trails.gd` 复查 56 次跨区寻路、27 次点选、键盘往返、边界、视角和五景收录。总计 115897 步，约 10.02 公里，单步最大高度变化 0.193 米。有显示设备时另查麦田和风车轴。设置 RESULTS 目录后增加读档检查。
- `tools/check_qinghe.gd` 复查 805 条路。原主线图形检查 228 项通过，送别与落霞岭使用各自独立的测试存档。测试脚本见 README。
- `tools/hd2d/check_menu.gd` 检查首次开局、主线继续、临时游览、八章菜单和旧像素档迁移。测试需要一个新建的绝对路径 RESULTS，Windows 下将测试进程的 APPDATA 设为其下的 profile 目录。若发现已有人物存档会中止。附加 `-- --trails` 也会检查直接试玩及返回主线。
- `tools/check_river.gd` 实跑两条互补路线，共覆盖 67 个事件、五项托付和十二处藏物。另用 `tools/check_voyage_text.gd` 遍历六次选择的 64 个文本组合。两者检查的范围不同。
- 原角色骨架与独立的三维人物启动方式已移除。保留 `blender/` 下的地形、建筑和道具源文件，`models/` 中是场景资源。旧版 Windows 包和工程导入缓存无需参与导出。安装 Windows 模板后使用工程根目录的 `export_presets.cfg`。Godot 4.8 可用 `--main-pack 发行包路径 --script 测试脚本绝对路径` 直接验证导出资源。
