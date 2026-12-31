# 凡人·唐门诡局　Windows 试玩版 0.1

Godot 4.8，GL Compatibility。将源码解压后把 project.godot 导入 Godot，第一次导入需要转换贴图、模型和音频。按 F5 进入题屏，选「初入蜀中」。全部运行资源随工程提供。Godot 运行与本地存读档均无需联网。

## 一张地图走遍宗门

![宗门实机正俯视](../实机/22·全宗俯视.png)

[山势与楼阁](../实机/23·全宗斜俯.png) · [宗门舆图](../实机/21·宗门舆图.png) · [祖师台](../实机/24·祖师台.png) · [山门渡](../实机/25·山门渡.png) · [演武院](../实机/18·演武院.png)

在题屏选「游历宗门」，从石坊往南走到渡口，或一路向北登上百机坪。六处地界共用一个三维场景。过门、上桥、下坡时保持行走，人物和镜头都沿着路移动。桥上也能折返，沿途有守卫、演武弟子、药师和商贩。

- **WASD** 行走，**Shift** 加速。走到门前继续前进即可。**F** 让主角沿指示方向自动走，**C** 和附近的门人交谈。
- **N** 打开全宗实景舆图。按 **H** 隐去标注，按 **M** 在垂直和斜俯视角间切换，再按 **N** 返回。
- 在舆图上点选地界和地标，或按数字 **1～6** 和 **↑ ↓** 选点，按 **Enter** 循路前往。按 **N → 2 → Enter** 可穿过入谷长桥去前院。按 **N → 4** 点选「O 祖师台」可去上院。WASD 随时接管，Esc 停步。
- **B** 在院内打开卷轴地图，**M** 切换本区实景。行至长桥、山道和新院落时，B 直接打开全图。
- 题屏游历不写入主线。剧情行动时也可按 N 出发。主线与游历位置分别保存，按 G 走回当前任务，抵达后按 E 继续。机关棋局和远程演出由章节控制。

路线、实机大图导出和美术资源重建详见[地图说明](world/README.md)及[测试记录](world/TEST_RESULTS.md)。

## 试玩与场景预览

完整游戏用仓库根目录的 [tangmen_guiju.cmd](../../tangmen_guiju.cmd) 启动。只看建模可双击 [查看场景.cmd](../查看场景.cmd)，按数字 1～5 到山门、崖顶、谷口、药院或瀑布，6～9 和 0 依次到毒窑、武堂、药庐、血室和识海。按 N、H 看全宗，M 切换角度。按 B 查看本区，M 显隐地标。WASD 移动，Shift 跑步，T 切换室外时辰，H 隐藏提示，Esc 退出。预览共用正式地图、灯光和地形，不会加载或改写剧情档位。

- 序章从雨后清晨开始，穿过石坊中间一跨可向东上阶。抵达百毒谷时尚有夕照，铁门落锁后入夜。[山门实机](../实机/02·青石山道.png) · [暮色入谷](../实机/07·暮入百毒谷.png) · [日间药院](../实机/09·药院晒架.png)
- B 打开[卷轴](../实机/12·百机坪卷轴.png)，M 切换[实景俯看](../实机/13·百机坪俯看.png)，点击图上或右侧列表中的高亮地标寻路。G 前往当前选项的地点。抵达后再确认行动。F5 覆盖存档一之前需要确认，F9 读取存档一。损坏的记录可从有效备份恢复。
- 暂停后选「回到节点」可回到已记录的清晨或战斗阶段。旧档缺少的历史节点无法追补。第三幕可继续外堡铜筹支线，片尾可以翻阅本轮试药、同门与行囊记录。

[主角面部对比](../实机/14·主角面部对比.png) 和 [十处日景](../实机/15·十处日景.png) 可直接查看。十处日景按行分别是山门与报名桌、听竹亭与崖顶、谷口与药庐月门、瀑布与问诊桌、药院与武堂。

[药庐灯影](../实机/16·药庐灯影.png) 可以看两排药柜间的灯光与木板接缝。[血室石榻](../实机/17·血室石榻.png) 可以看墙脚、岩层和人物受光。具体机位、光影测试和性能数据见 [全图回归记录](world/TEST_RESULTS.md)。

## 开发入口

| 文件 | 工作内容 |
|---|---|
| main.gd / main.tscn | 题屏、行走、操作、选项分页、暂停、设置、读写档和退回节点 |
| core/run.gd | 三段剧情共用状态、怀疑满百的中断、章节交接、手动与自动存档 |
| world/ | 一张地图、94 个地标、414 组基础装配实例、山水、上院、亭台、道路、全局寻路、90 名门人和环境光 |
| art/actors.gd / art/hero_face.gd / art/cast8/ | 15 组普通角色与三种特殊单位。人物素材包的映射见《行走图来源.md》 |
| opening/ | 序章与第一幕，机关竹林、七日试药、外堡与顾嘉诚破冰 |
| middle/ | 第二幕与第三幕，密格、证物、联手与隐瞒、每日行动、修炼和营救 |
| finale/ | 第四幕与第五幕，血室三阶段、搜证、离谷与两种结局 |
| ui/ | scroll_map.gd 以实际道路和高差绘制六张卷轴，ink.gd 绘制地标、菜单、对白、药簿，board.gd 将局部战场与机关的格子绑定到当步指令 |
| sound/ / score/ | 32 个合成声音片段及三首原创配乐，切换与淡入淡出 |
| tests/ | 新档回放、窗口输入与四线通关回归 |

每次交互先读取 view 并核实动作可用性。需要到场的指令先交给 field 寻路，玩家抵达后再次确认才会调用 apply。地图数字 1～6 依次对应总案中的 MAP_01_BAIJI、MAP_02_VALLEY_FRONT、MAP_03_VALLEY_BACK、MAP_04_OUTER_FORT、MAP_05_SECRET_STUDY 和 MAP_06_BLOOD_CHAMBER。

新档的 VAR_SUSPICION 为 0，VAR_TRUST_GU 为 −20，VAR_KARMA_TAN 为 0。FLAG_ROUTE_ALLY 在第二幕抉择后判定。七项战备保留总案 ID。各组的 module.gd 为剧情入口，replay.gd 给出通关操作。原始分工记录在《协作.md》。角色动作表以 art/行走图来源.md 为准。

## 导出 Windows x86_64

安装与编辑器版本一致的 Godot 导出模板。本分支的 Windows Desktop 预设使用标准模板。自定义输出路径时先创建目标目录。以下命令约定当前目录为项目根，godot 为 4.8 控制台可执行程序。

```powershell
godot --headless --path . --import
godot --headless --path . --export-release "Windows Desktop" "../唐门诡局.exe"
```

## 复测

先导入，再执行下列命令。图形测试需要有显卡的窗口环境。Windows 可先运行 `./tests/verify_world.ps1 -Graphics`，一次检查像素密度、路径、物理、角色、取景和地图输入，日志与截图保存在独立临时目录。可用 `-Engine` 指定 Godot 控制台程序。测试读写使用 review、integration 等独立测试目录。可将环境变量 TANG_TEST_DIR 指向单独的空目录来保存截图和回放记录，避免同时运行两份通关回放。

```powershell
godot --headless --path . -- --verify --campaign
godot --headless --path . --script res://tests/checkpoints.gd
godot --headless --path . --script res://world/test.gd
godot --headless --path . --script res://world/test_physics.gd
godot --headless --path . --script res://world/test_clearance.gd
godot --headless --path . --script res://world/test_journeys.gd
godot --path . --script res://world/render_realm.gd -- --print
godot --headless --path . --script res://art/test_actors.gd
godot --headless --path . --script res://world/texel_audit.gd
godot --path . --script res://world/test_actor_views.gd
godot --path . --script res://world/test_views.gd
godot --path . -- --verify --buttons
```

第一项逐步提交正常行动，在关键节点将存档写入磁盘再读回，检查两个退回节点和结局。成功时输出 FULL true。窗口输入检查成功时输出 INPUT 37 errors []。使用图形方式运行 --verify --campaign --line=A 可截取联手线实机画面。测试模式只有显式传入 --verify 才启用。

地图已包含编译前的 GLB 和寻路数据，普通运行与重新导出均无需重建。world/kit/SOURCES.md 记录原有建筑来源，art/图像来源.md 记录新绘的题屏与四人立绘。旧工程、人物原包和完整总案是制作参考，不随游戏启动。更多分组测试见各子目录 README.md 和 world/TEST_RESULTS.md。
