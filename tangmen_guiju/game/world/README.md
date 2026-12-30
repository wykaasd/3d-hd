# 唐门诡局 · 六图实景交接

关卡入口为 `res://world/field.gd`，根节点是 Node3D。主控创建实例、加入树后调用 `enter_map`。运行时无需 Python、建模软件、网络或原建模包。资源仅在本目录和主控提供的 `res://art/actors.gd`、`res://art/cast8/` 中读取。不要修改旧发布项目。

## 文件与边界

|文件|用途|
|---|---|
|index.json、maps/01～06/blockout.glb、walk-data.json|六图联调版格网、地表及实体阻挡。原许可见 WorldBuilder-LICENSE.txt。|
|kit/valley.glb、sets.json|按总控匹配的青溪初晓 main 版，从 7 份 GLB 提取 66 个具名网格，六图配置 383 组实例。原始节点及哈希在 [SOURCES.md](kit/SOURCES.md)，逐项装配位置在 [ASSEMBLY.md](kit/ASSEMBLY.md)。|
|extract_kit.py、assembly.py|离线拆件和装配表重建源。资源齐备时无需执行。|
|terrain.gd、field.gd|多边形、坡面、8 点足圈、寻路、保存和恢复。|
|stage.gd、people.gd|透视和正交相机、路标、剧情人物、闲人、八向朝向、步态和气泡。|
|architecture.gd、understory.gd|原地替换、地表分块、木石材质、地基、崖岸、药草和船轮。|
|grounds.gd、foothills.gd、stone_gate.gd、hermitage.gd|山门、崖顶旗、药院、院落碰撞、岸线和林下草木。|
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
- `goto_point(letter)` 以当前真实足点接入格网。普通路径逐小步核对阻挡，跨层只沿梯坡。六图共 22 段实体坡梯。MAP_06 的 J、K 间为双向识海切换，悬空间隙不能步行穿越。第四幕远程识海页仅切换表演机位和人物，实际位置、交互点和存档不变。
- `near(letter)` 要求距离不超过 2.75 米、高差不超过 0.78 米且直线可达。`position_data()`、`restore_position(pos)` 统一使用 Godot 的 [X,Y,Z]。地图源表 xyz 是 [X,Z,Y]，应使用格心公式或调用 terrain.target，不可直接交换两者。
- `overview(enable)` 为北上俯览，青色菱形标玩家、金环标当前目标。普通行走时角色位于屏高约 42%，在山门和谷口拉低视角。药院略从东侧拍摄，水面相机跟随主镜头的水平转角。
- 导出保留 `*.json`、`*.txt`、所有 GLB 的 Godot 导入结果和本组着色器。以 GL Compatibility 为基准。

## 复测

下列命令从仓库的 tangmen_guiju/game 目录执行，需先由主控完成资源导入。额外截图写到系统临时目录的 tangmen_world_views，不写入存档。图形测试须在有显示器的 OpenGL 会话中执行。

```powershell
$godot = 'godot'
& $godot --headless --path . --script res://world/test.gd
& $godot --headless --path . --script res://world/test_physics.gd
& $godot --rendering-method gl_compatibility --path . --script res://world/test_actor_views.gd
& $godot --rendering-method gl_compatibility --resolution 1280x720 --path . --script res://world/render_audit.gd
python -B ./world/check_kit.py --list
```

`test.gd` 逐一执行各图所有不同起终点间的导航，逐帧调用 drive，核对 near 与最终格心。物理脚本另测坡道中断、手动接管、真实阻断和走回地标。`check_kit.py` 需 NumPy，以选件三角形和角色沿格心连线扫过的空间做分离轴检测，检查静态装配姿态。它不代替全屏实机复查。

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
