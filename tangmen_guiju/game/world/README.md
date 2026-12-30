# 唐门诡局 · 六图实景交接

关卡入口为 `res://world/field.gd`，根节点是 Node3D。主控创建实例、加入树后调用 `enter_map`。运行时无需 Python、建模软件、网络或原建模包。资源仅在本目录和主控提供的 `res://art/actors.gd`、`res://art/cast8/` 中读取。不要修改旧发布项目。

## 文件与边界

|文件|用途|
|---|---|
|index.json、maps/01～06/blockout.glb、walk-data.json|六图联调版格网、地表及实体阻挡。原许可见 WorldBuilder-LICENSE.txt。|
|kit/valley.glb、sets.json|按总控匹配的青溪初晓 main 版，从 7 份 GLB 提取 66 个具名网格，六图配置 413 组实例。原始节点及哈希在 [SOURCES.md](kit/SOURCES.md)，逐项装配位置在 [ASSEMBLY.md](kit/ASSEMBLY.md)。|
|extract_kit.py、assembly.py|离线拆件和装配表重建源。资源齐备时无需执行。|
|terrain.gd、field.gd|多边形、坡面、8 点足圈、寻路、保存和恢复。|
|passages.gd、journey.gd、../ui/roads.gd|成对出口、分段步行、剧情往返和宗门舆图。|
|court.gd、valley_road.gd、moon_gate.gd|演武院、入谷廊桥与月门的模型和碰撞。|
|duties.gd、../art/discipline.gd|站岗、巡逻、练剑、采药和在场交谈。|
|tiles/、tiles.gd、tiles.gdshaderinc、trails.gd|五色或六色贴图、灰度高度图、叶簇与土草边界。|
|stage.gd、framing.gd、people.gd|跟随与俯看的透视相机、路标、剧情人物、闲人、八向朝向、步态和气泡。|
|architecture.gd、understory.gd、outcrop.gd|模型装配、地表分块、地基、崖岸、岩层和血室石台。|
|contact.gd、relief.gdshaderinc、actor.gdshader|楼层分离的接触影、砖缝和瓦垄的法线、墙根潮痕、人物受光。|
|grounds.gd、foothills.gd、stone_gate.gd、hermitage.gd|山门、崖顶旗、药院、院落碰撞、岸线和林下草木。|
|landscaping.gd、dressing.gd|台阶、花台、坡脚、溪岸、药秤、丹炉与血室铁索。|
|texels.gdshaderinc、paint.gdshaderinc、texel_layout.gd|24 格/米的投影基准，分区主色板和接缝亮边。|
|../ui/scroll_map.gd、../ui/scroll_ground.gdshader|以地形、路网、台阶、院落和地标坐标绘制地图卷轴。|
|cascade.gd、peaks.gd、foliage.gd、reflection.gd|瀑布与水雾、远山、枝叶实例与水面反射。|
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

动画没有给出建筑施工尺寸。开间、房深与相机距离按人物脚底和三米格网调整，延用本篇的任务地点、解谜和章节锁。山门补了两格通路。谷前院从步行网格中划出 16 格给三间房与东岸，旧位置被覆盖时由 terrain.restore 重新选取可落脚点。装配表只列 GLB 实例，程序化模型另由 foothills.gd 装配。

## 接口和存档

- `enter_map(number,spawn)` 支持 1～6 及地图字母。切图消除旧导航，落地默认 A。无效地图请求被忽略。
- `set_stage(target,cast,fx,cue)` 只处理场景。主控决定任务、角色、局部棋盘、章程锁和奖惩。地图不会生成剧情奖励、写入怀疑值或重复扣道具。
- `drive(dir,dt,run)` 每帧调用。零方向继续自动行走，手动非零方向立即打断，暂停停止传入。额外的 `cancel_walk()` 可由主控主动清路。当前目的地为 `destination`，已停下时为空字符串。
- `goto_point(letter)` 以当前真实足点接入格网。普通路径逐小步核对阻挡，跨层只沿梯坡。六图共 30 段实体坡梯。MAP_06 的 J、K 间为双向识海切换，悬空间隙不能步行穿越。第四幕远程识海页仅切换表演机位和人物，实际位置、交互点和存档不变。
- `near(letter)` 要求距离不超过 2.75 米、高差不超过 0.78 米且直线可达。`position_data()`、`restore_position(pos)` 统一使用 Godot 的 [X,Y,Z]。地图源表 xyz 是 [X,Z,Y]，应使用格心公式或调用 terrain.target，不可直接交换两者。
- `overview(enable, overlay, labels)` 开启北向 40° 透视。主控传入 `overlay=true` 给右侧列表留位，隐藏场景内的重叠标记。独立预览不占右栏，`labels` 控制字母显隐。全景按路点、主要模型包围盒、崖顶和入口边界拟合。
- 剧情中按 B 打开卷轴，M 切至实景。两种模式都交给 `can_route` 确认开放状态，再调用同一套寻路。青色指针表示当前位置，金线标路线。卷轴底图仅在换区后绘制一次，人物、路径和目标在 UI 层实时更新。
- 常规机位俯角 32.5°，观景点 22°。为留出完整屋脊和瀑布水头，山门与谷口分别为 8.2° 和 3.5°，药院和瀑布近景为 13°，药院水平转角上限 11.5°。视野角 26.5～28°，按 17.8 米的视野高度反算距离，站姿中心约在屏高 57%。移动期间纵向死区为上下各 1.5 米，停步后归中。
- `grounds.gd` 定义报名桌、问诊桌、毒窑和外堡药盘所在的石台。可走踏面与渲染共用一级高度，花台、窑火和药架单独登记阻挡。入地窖后，挡在经架前的上层药柜和上层灯光一起退场。
- `TEXEL_PER_M` 在 project.godot 注册。石木、泥地与瓦面按米制坐标量化，叶片按实际卡片尺寸量化。六个区域各有 28 个基础色样，受光、雾、泛光和源模型色共同形成画面。主角的修正由 `art/hero_face.gd` 在角色贴图首次缓存时应用，原角色图集不变。
- 导出保留 `*.json`、`*.txt`、所有 GLB 的 Godot 导入结果和本组着色器。以 GL Compatibility 为基准。

## 宗门路网

N 打开舆图，按数字选区域，上下选地标，Enter 动身。区域内沿格网、楼梯和桥面行走，在成对出口加载下一处地形。宽阶把横廊和演武院连起来，从报名桌可以上讲武楼，再经归门道到鸣钟廊。B 打开本区地图，M 切换实景。金色菱形标注出口。

|起点|通道|对岸|
|---|---|---|
|百机坪 L 入谷窄门|入谷山道|前院 A 接引栅门|
|百机坪 K 退场道驿柜|驿船|外堡 K 系舟石|
|前院 B 谷口铁门|回谷车|外堡 A 回谷车|
|前院 C 后山栅口|后山栈道|后山 A 后山门|
|前院 D 药庐月门|药庐月门|内室 A 月门内槛|
|后山 N 卸炭小门|运炭船|外堡 L 货船跳板|
|内室 N 血室石门|地下石门|血室 A 血室石闸|

所有通道均可双向使用。向出口走或靠近按 F。两条船线只接受明确的登船操作。第六区 J 和 K 保留识海转换。按 C 询问身边的门人，交谈期间对方停步，告辞后继续原来的巡逻或操练。前五区共有 59 个常驻角色，其中 14 位弟子在两处练剑，10 人按路径巡行。血室保留剧情演出。

题屏「游历宗门」不写入剧情进度。主线游历用独立的 `excursion` 保存区域与足点。按 G 沿路回到任务地标，抵达时恢复人物和任务文字。旧存档没有此字段时按普通剧情档读取。

## 光影与材质

- 镜头使用 Godot Filmic 色调映射，取消白昼向白色混合的补光。实体表面以入射光和环境光受光，灯笼、金饰和特效保留局部发光。
- 五幅 48×48 索引色底稿分别画瓦、木、土、草、石。高度图按同序横排成 240×48。最近邻循环采样，左右上下各取一格高度差。高度采样在各自的 48 格内回绕。每米 24 格的基准上，贴图一像素占 2×2 格，实际每米 12 个着色像素。
- 灰泥和木墙沿 UV2 的外框取 4×4 Bayer 点阵。檐下 5～8 格加深，墙脚 4～6 格加苔和水痕，门窗洞口保持暗色。山道以暖赭短笔为底，草边保留一格暗沿。
- 松针、阔叶、竹叶各有一张 32×32 透明卡。剪影、腹部阴影与叶尖亮阶由底稿决定。低动态模式下保留练功姿态，减少循环动作。
- 修改贴图时编辑[像素底稿](../../tools/paint_tiles.gd)，从 game 目录运行 `godot --headless --script ../tools/paint_tiles.gd`，再执行 `godot --headless --import`。`test_tiles.gd` 检查导入后尺寸、调色板、透明边缘和每个像素的高度对应。
- 切图时以每米 12 个样本烘出静态接触影。地面、2.4 米和 4.8 米层分别存入 R、G、B，上传纹理后释放 CPU 图像。棚架、旗和伞从模型最低 18 厘米提取支脚，药院晒架按实际四个落点单独绘制。主角与同伴的脚影随位置更新。
- 人物按环境色混合日间 16%、夜间 25%，再读取方向光遮挡和点光衰减。纹理保持最近邻采样。两人重叠时前方同伴临时半透明，离开后恢复当前朝向的受光材质。
- 室内可见灯使用立方体阴影，室外夜灯在距人物 9 至 14 米间淡出阴影。灯壳放在第 3 层，避开自身点光，保留太阳投影和水面倒影。俯看时关闭局部灯。血室和识海的地板、石壁与支撑按所属房间成组显隐，近景互不穿插，俯看时同时显示。

## 复测

下列命令从仓库的 tangmen_guiju/game 目录执行，需先由主控完成资源导入。额外截图写到系统临时目录的 tangmen_world_views，不写入存档。图形测试须在有显示器的 OpenGL 会话中执行。

```powershell
$godot = 'godot'
& $godot --headless --path . --script res://world/test.gd
& $godot --headless --path . --script res://world/test_physics.gd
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
|06 血室|A → B → C → D → F → J ⇄ K → N|两层祭坛、识海切换与回身，回到肉身后仍由章节控制进度。|

局部棋盘坐标属于章节事件，地图地标是入口。地形测试覆盖调整后的格网，隐蔽机关与阶段性通行资格由章节判定。

完整跨图复测从 game 目录执行。每次用不同地标作为起点载入地图，到达终点时核对地图编号、足点与待走路线是否清空。

```powershell
foreach ($zone in 1..6) {
    & $godot --headless --script res://world/test_journeys.gd -- "--from=$zone"
    if ($LASTEXITCODE) { throw "Region $zone failed" }
}
```

地图缩略图取自实际场景。在有图形界面的环境运行 `godot --resolution 1280x720 --script res://world/render_audit.gd -- --cards`，再执行一次资源导入。
