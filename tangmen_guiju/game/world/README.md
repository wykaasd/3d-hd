# 唐门诡局 · 宗门大地图

关卡入口为 `res://world/field.gd`，根节点是 Node3D。主控创建实例、加入树后调用 `enter_map`。六个区域一次装配，共用一张碰撞面、一张 A* 图、一个跟随镜头和一套常驻门人。运行时无需 Python、建模软件、网络或原建模包。资源仅在本目录和主控提供的 `res://art/actors.gd`、`res://art/cast8/` 中读取。不要修改旧发布项目。

## 文件与边界

|文件|用途|
|---|---|
|index.json、maps/01～06/blockout.glb、walk-data.json|分区源格网、地表及实体阻挡。原许可见 WorldBuilder-LICENSE.txt。|
|kit/valley.glb、sets.json|按总控匹配的青溪初晓 main 版，从 7 份 GLB 提取 66 个具名网格，各区合计 414 组基础实例。原始节点及哈希在 [SOURCES.md](kit/SOURCES.md)，逐项装配位置在 [ASSEMBLY.md](kit/ASSEMBLY.md)。|
|extract_kit.py、assembly.py|离线拆件和装配表重建源。资源齐备时无需执行。|
|layout.gd、realm.gd|区域原点、三米路格、坡度、院落、共享 A* 图及全局寻路。|
|causeways.gd、precincts.gd|桥廊、石阶、栏杆、路亭、堂前石坪、牌楼与渡口。|
|watershed.gd、hillside.gdshader、woodland.gd|同一高度场上的山脊、河道、树林和浅滩。|
|terrain.gd、field.gd|多边形、坡面、8 点足圈、寻路、保存和恢复。|
|passages.gd、journey.gd、../ui/roads.gd|路牌、连续步行、剧情往返和实时宗门舆图。|
|court.gd、valley_road.gd、moon_gate.gd|演武院、入谷廊桥与月门的模型和碰撞。|
|duties.gd、../art/discipline.gd|站岗、巡逻、练剑、采药和在场交谈。|
|tiles/、tiles.gd、tiles.gdshaderinc、trails.gd|五色或六色贴图、灰度高度图、叶簇与土草边界。|
|stage.gd、framing.gd、people.gd|跟随透视、正交全景和斜俯视、路标、剧情人物、闲人、八向朝向、步态和气泡。|
|architecture.gd、understory.gd、outcrop.gd|模型装配、地表分块、地基、崖岸、岩层和血室石台。|
|contact.gd、relief.gdshaderinc、actor.gdshader|楼层分离的接触影、砖缝和瓦垄的法线、墙根潮痕、人物受光。|
|grounds.gd、foothills.gd、stone_gate.gd、hermitage.gd|山门、崖顶旗、药院、院落碰撞、岸线和林下草木。|
|landscaping.gd、dressing.gd|台阶、花台、坡脚、溪岸、药秤、丹炉与血室铁索。|
|texels.gdshaderinc、paint.gdshaderinc、texel_layout.gd|24 格/米的投影基准，分区主色板和接缝亮边。|
|../ui/scroll_map.gd、../ui/scroll_ground.gdshader|以地形、路网、台阶、院落和地标坐标绘制地图卷轴。|
|cascade.gd、foliage.gd、reflection.gd|瀑布与水雾、枝叶实例和全域共享的水面反射。|
|look.gd、atmosphere.gd 与着色器|主光、灯位、薄雾、水面、雨、毒、魂火、血室、镜头景深和遮挡。|

用户指定的人物包为 `yunxiu/cast`。主控负责提取和映射。本组优先调 `iso(who,heading,walking,running,step)`，方向为东正南正。64×64 原帧使用像素脚底 (32,58)，沿相机上轴对齐，旧接口回退至 animate 或 frame。美术脚本缺失时有独立调试用色块人物。

## 山门和药院的取景依据

参考 B 站《凡人风起天南》重制版正片。时间按含片头的单集播放器标记。模型用脚本生成，画面、原声和角色素材均未从动画导入。

|正片位置|场景中可见的细节|游戏内查看|
|---|---|---|
|[第一话约 11 分 10 秒](https://www.bilibili.com/bangumi/play/ep733316?t=670)|竹林间四柱三间，侧檐较低，匾额内凹，下面挂短雕板。|01 A 的石柱、瓦垄与瓦当均有独立几何，匾额保留游戏的唐门名称。|
|[第一话约 17 分 39 秒](https://www.bilibili.com/bangumi/play/ep733316?t=1059)|碎石崖顶、白底黑边长旗、远处云海。|01 L 的山顶视野和立旗。|
|[第一话约 18 分 17 秒](https://www.bilibili.com/bangumi/play/ep733316?t=1097)|谷中瀑布从夕照转入夜色。|02 A 报签时为黄昏，过门落锁时入夜。|
|[第二话约 2 分 02 秒至 2 分 08 秒](https://www.bilibili.com/bangumi/play/ep733317?t=122)|直瀑在后，竹林下方为灰瓦长屋，两间小屋面向空院，右侧为岩岸和水面。|02 A 看院落与瀑布，02 O 看格窗和晒架，02 F 走近瀑布。|

动画没有给出建筑施工尺寸。开间、房深与相机距离按人物脚底和三米格网调整，沿用本篇的任务地点、解谜和章节锁。山门补了两格通路。谷前院从步行网格中划出 16 格给三间房与东岸，旧位置被覆盖时由 terrain.restore 重新选取可落脚点。装配表只列 GLB 实例，程序化模型另由 foothills.gd 装配。

## 接口和存档

- `enter_map(number,spawn)` 只负责开局、读档、预览和测试定位。区域编号为 1～6，地标字母缺失时默认 A。行走时 `select_region` 更新地址、路标和剧情上下文，保留场景、跟随镜头、队列和门人。
- `set_stage(target,cast,fx,cue)` 只处理场景。主控决定任务、角色、局部棋盘、章程锁和奖惩。地图不会生成剧情奖励、写入怀疑值或重复扣道具。
- `drive(dir,dt,run)` 每帧调用。零方向继续自动行走，手动非零方向立即打断，暂停停止传入。额外的 `cancel_walk()` 可由主控主动清路。当前目的地为 `destination`，已停下时为空字符串。
- `goto_point(letter,region)` 从当前足点接入全图路网。目标区域省略时使用当前区域。移动逐步核对碰撞，沿实物梯坡跨层。第六区 J、K 间从石榻西侧的照心阶往返。第四幕远程识海页仅切换表演机位和人物，实际位置、交互点和存档不变。
- `near(letter)` 要求距离不超过 2.75 米、高差不超过 0.78 米且直线可达。`position_data()`、`restore_position(pos)` 用所属区域的局部 [X,Y,Z] 保持旧档兼容。`field.point`、`address(letter,region)` 和行走队列统一采用全局坐标。主线翻页改变目的区域时，以两个区域原点之差换算存档坐标，保留同一落脚点。地图源表 xyz 是 [X,Z,Y]，应使用格心公式或调用 terrain.target，不可直接交换两者。
- `overview(enable, overlay, labels)` 开启北向 40° 透视。主控传入 `overlay=true` 给右侧列表留位，隐藏场景内的重叠标记。独立预览不占右栏，`labels` 控制字母显隐。全景按路点、主要模型包围盒、崖顶和入口边界拟合。
- 剧情中按 B 打开卷轴，M 切至实景。两种模式都交给 `can_route` 确认开放状态，再调用同一套寻路。青色指针表示当前位置，金线标路线。卷轴底图仅在换区后绘制一次，人物、路径和目标在 UI 层实时更新。
- 常规机位俯角 32.5°，观景点 22°。为留出完整屋脊和瀑布水头，山门与谷口分别为 8.2° 和 19°，药院和瀑布近景为 13°，药院水平转角上限 11.5°。视野角 26.5～28°，按 17.8 米的视野高度反算距离，站姿中心约在屏高 57%。移动期间纵向死区为上下各 1.5 米，停步后归中。
- `grounds.gd` 定义报名桌、问诊桌、毒窑和外堡药盘所在的石台。可走踏面与渲染共用一级高度，花台、窑火和药架单独登记阻挡。入地窖后，挡在经架前的上层药柜和上层灯光一起退场。
- `TEXEL_PER_M` 在 project.godot 注册。石木、泥地与瓦面按米制坐标量化，叶片按实际卡片尺寸量化。六个区域各有 28 个基础色样，受光、雾、泛光和源模型色共同形成画面。主角的修正由 `art/hero_face.gd` 在角色贴图首次缓存时应用，原角色图集不变。
- 导出保留 `*.json`、`*.txt`、所有 GLB 的 Godot 导入结果和本组着色器。以 GL Compatibility 为基准。

- `aerial(90)` 和 `aerial(55)` 让当前相机改用正交投影。`aerial(90,true)` 为右侧地标栏保留空间。`ui/roads.gd` 依照相机比例投出当前位置、目标和 A* 路径。全景暂时隐藏人物，关闭后回到原机位。

## 宗门路网

在山门按 N 打开[实时宗门图](../../实机/21·宗门舆图.png)，H 进入[垂直俯视](../../实机/22·全宗俯视.png)，M 可查看[斜俯视](../../实机/23·全宗斜俯.png)。舆图内按数字选地界，上下选地标，Enter 动身。WASD 可在任意时刻接管、停下或原路折返。院内 B 查看本区卷轴，M 切至实景。在连接道路上按 B 直接查看全宗。

下表是路牌推荐的十对目的地。沿路直接走即可通过，F 会自动走向路牌所指的地标。分岔处走哪条路由方向或全图选点决定。

|起点|通道|对岸|
|---|---|---|
|百机坪 L|入谷长桥|前院 A|
|百机坪 B|松风古道|外堡 K|
|百机坪 K|驿道、东廊|药庐 A|
|前院 B|西市水桥|外堡 L|
|前院 C|后山栈道|后山 A|
|前院 D|月门药径、风室连廊|药庐 E|
|前院 L|柴棚小桥、东廊|药庐 A|
|后山 L|北岭吊桥|血室 H|
|后山 N|西峰石径|外堡 H|
|药庐 N|藏灯石廊|血室 A|

全宗包含原有 88 个任务地标和 6 个游历地标。百机坪 R 听松台、S 临水台、T 山门渡，后山 O 西岭亭，外堡 O 祖师台、P 上院门庭。观云径与上院石阶从两侧汇入门庭，循中间宽阶可登祖师堂。临水长廊与荷塘曲桥围成回路。

90 名门人分布在院落、路口和桥上，其中 18 人巡行。跨区的 8 名巡逻者沿同一个路网行走，在直道上靠边让行。走近按 C 交谈，告辞后对方从原处继续巡逻或操练。

题屏「游历宗门」不写入剧情进度。主线游历用独立的 `excursion` 保存区域与足点。按 G 沿路回到任务地标，抵达时恢复人物和任务文字。旧存档没有此字段时按普通剧情档读取。

## 光影与材质

- 镜头使用 Godot Filmic 色调映射，取消白昼向白色混合的补光。实体表面以入射光和环境光受光，灯笼、金饰和特效保留局部发光。
- 五幅 48×48 索引色底稿分别画瓦、木、土、草、石。高度图按同序横排成 240×48。最近邻循环采样，左右上下各取一格高度差。高度采样在各自的 48 格内回绕。每米 24 格的基准上，贴图一像素占 2×2 格，实际每米 12 个着色像素。
- 灰泥和木墙沿 UV2 的外框取 4×4 Bayer 点阵。檐下 5～8 格加深，墙脚 4～6 格加苔和水痕，门窗洞口保持暗色。山道以暖赭短笔为底，草边保留一格暗沿。
- 松针、阔叶、竹叶各有一张 32×32 透明卡。剪影、腹部阴影与叶尖亮阶由底稿决定。低动态模式下保留练功姿态，减少循环动作。
- 修改贴图时编辑[像素底稿](../../tools/paint_tiles.gd)，从 game 目录运行 `godot --headless --script ../tools/paint_tiles.gd`，再执行 `godot --headless --import`。`test_tiles.gd` 检查导入后尺寸、调色板、透明边缘和每个像素的高度对应。
- 首次建场时以每米 12 个样本烘出静态接触影。地面、2.4 米和 4.8 米层分别存入 R、G、B，上传纹理后释放 CPU 图像。棚架、旗和伞从模型最低 18 厘米提取支脚，药院晒架按实际四个落点单独绘制。主角与同伴的脚影随位置更新。
- 人物按环境色混合日间 16%、夜间 25%，再读取方向光遮挡和点光衰减。纹理保持最近邻采样。两人重叠时前方同伴临时半透明，离开后恢复当前朝向的受光材质。
- 室内可见灯使用立方体阴影，室外夜灯在距人物 9 至 14 米间淡出阴影。灯壳放在第 3 层，避开自身点光，保留太阳投影和水面倒影。俯看时关闭局部灯。血室与识海同时保留，照心阶连接两层。行至新的地界后，天光、水色、雾与角色染色逐帧过渡。

## 复测

下列命令从仓库的 tangmen_guiju/game 目录执行，需先由主控完成资源导入。额外截图写到系统临时目录的 tangmen_world_views，不写入存档。图形测试须在有显示器的 OpenGL 会话中执行。

```powershell
$godot = 'godot'
& $godot --headless --path . --script res://world/test.gd
& $godot --headless --path . --script res://world/test_physics.gd
& $godot --headless --path . --script res://world/test_journeys.gd
& $godot --headless --path . --script res://world/test_clearance.gd
& $godot --path . --script res://world/test_roads_ui.gd
& $godot --headless --path . --script res://world/texel_audit.gd
& $godot --path . --script res://world/texel_audit.gd
& $godot --path . --script res://world/test_views.gd
& $godot --path . --script res://world/test_lighting.gd
& $godot --rendering-method gl_compatibility --path . --script res://world/test_actor_views.gd
& $godot --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 --path . --script res://world/render_audit.gd
python -B ./world/check_kit.py --list
```

`test.gd` 逐一执行各图所有不同起终点间的导航，逐帧调用 drive，核对 near 与最终格心。物理脚本另测坡道中断、手动接管、真实阻断和走回地标。`check_kit.py` 需 NumPy，以选件三角形和角色沿格心连线扫过的空间做分离轴检测，检查静态装配姿态。它不代替全屏实机复查。

Windows 也可运行 `./tests/verify_world.ps1 -Graphics -Engine $godot`。不加 `-Graphics` 时只检查角色帧、路径、物理和材质坐标。图形检查会在系统临时目录下新建独立文件夹，可通过 `-OutputDirectory` 改路径。脚本同时检查日志中的运行时和着色器错误。

`texel_audit.gd` 对有图像 UV 的网格核算纹素面积与三角面世界面积之比。没有贴图 UV 的程序材质按它真实使用的世界、局部或卡片坐标检查，偏离 24 px/m 超过 10% 时失败。图形模式还读取一米标定板的横纵格数。

`test_lighting.gd` 在有显卡的窗口中运行。脚本读取药院的接触影贴图，分别为太阳和药庐的灯加入只投影的挡板，对比实际渲染亮度，并检查同伴重叠、切换房间与俯看时的模型和灯光。只测某个机位时，可在上方 `render_audit.gd` 命令末尾追加 `-- 2O 2F 5F 6J`。两版对比请使用相同参数和顺序，并分开保存输出，保证水波与树影的时刻一致。

`test_views.gd` 在 88 个站点检查身高与构图，在选定的十处白天机位测量亮度大于 0.85 的像素占比。另存无界面全景、仅供核对布局的 90° 顶视图、卷轴、实景地图及归一化坐标。检查点击热区时临时开放所有地标。正常剧情存档和任务锁不受影响。

## 人工重放

从 A 进入后，用主控的目标寻路抵达指定字母，在路中用任一方向键接管，再重新选点。按主控提示操作当地事件。以下为导航复核序列，不会绕过章节限制。全剧情通关操作见 opening、middle、finale 各自的 replay.gd 和主控测试。

|地图|验证顺序|观察项|
|---|---|---|
|01 百机坪|A → B → D → F → I → M → K → L|入山台阶、机关廊、测骨碑和退场道，角色在门下可见。|
|02 谷前院|A → J → E → O → G → K → M → D → C|水车、诊桌、丹房坡、绞盘、药庐与后山口。|
|03 后山|A → B → D → E → G → I → K → M → N → A|雾桥、废药坑、双向梯、毒窑与运炭回路。|
|04 外堡|A → B → D → F → H → J → I → K → L → M → E → A|水岸、桥、武堂高台、码头栈板和市场返程。|
|05 药庐|A → B → D → E → F → G → H → I → L → K → J → N|双侧廊、夹柜、地窖、铜喉和血门。|
|06 血室|A → B → C → D → F → J ⇄ K → N|两层祭坛、照心阶与识海，回到肉身后仍由章节控制进度。|

局部棋盘坐标属于章节事件，地图地标是入口。地形测试覆盖调整后的格网，隐蔽机关与阶段性通行资格由章节判定。

完整复测先执行 `test.gd` 核对原有地标的 1,210 条区内路线。再从 game 目录按出发地执行以下六批，覆盖所有跨区路线和新增地标的区内路线。每次核对目的地、足点与待走队列，共计 94 × 93 条路线。

```powershell
foreach ($zone in 1..6) {
    & $godot --headless --script res://world/test_journeys.gd -- "--from=$zone"
    if ($LASTEXITCODE) { throw "Region $zone failed" }
}
```

## 导出全宗俯视和实机步行

`TANG_TEST_DIR` 可指定输出目录。`--print` 在独立渲染目标中使用同一台游戏相机，一次得到 3840×2880 的 `sect.png` 和 `ridge.png`。两幅图均检查所有格心是否落入画面。步行脚本在 30 帧下持续向北行走，逐帧检查位移、镜头、路网和门人实例。加 `--inspect` 只存每五帧中的一帧。

```powershell
$env:TANG_TEST_DIR = Join-Path $env:TEMP 'tangmen-realm'
& $godot --script res://world/render_realm.gd -- --print
& $godot --resolution 1920x1080 --fixed-fps 30 --script res://world/render_realm.gd -- --walk
```
