# 凡人·唐门诡局　百毒谷篇

**Windows 试玩**　安装 Godot 4.8 后双击 [tangmen_guiju.cmd](tangmen_guiju.cmd)，选「初入蜀中」。若脚本未找到引擎，可设置 GODOT_BIN，或用编辑器导入 [tangmen_guiju/game/project.godot](tangmen_guiju/game/project.godot) 并按 F5。启动时会先检查并导入资源。

三师弟为十两安家银进了百毒谷。每天送到手上的那一碗药，是喝，是藏，还是留一点给自己验过？从青石山道到月圆血室，六处场景、机关潜行和回合战斗贯穿序章与五幕。

[游玩说明](tangmen_guiju/游玩说明.txt) · [工程与复测](tangmen_guiju/game/README.md) · [完整策划案](tangmen_guiju/game/资料/凡人·唐门诡局·完整策划案.md) · [验收记录](tangmen_guiju/game/资料/验收记录.json) · [实机截图](tangmen_guiju/实机)

![青石山道实机](tangmen_guiju/实机/02·青石山道.png)

有箭头的行动先寻路，到达后再次确认。Tab 打开药簿，I 查看行动详情，Esc 存档。离线攻略在 [百毒谷行记](tangmen_guiju/百毒谷行记·通关参考.html)，下载后在浏览器中打开，含剧透。

根目录的 run.cmd 仍启动《青溪初晓》，tangmen.cmd 仍启动此前的唐门场景。新篇章单独导入，存档在 %APPDATA%\TangmenValley\Story。

---

# 青溪初晓 · Godot 4.8

这里是从 Qingxi3D 迁入的开发工程。双击 run.cmd 试玩，双击 open_editor.cmd 打开本机编辑器。也可以在 Godot 4.8 导入 project.godot 后按 F5。运行时无需浏览器、Blender 或 Node.js。

## 版本切换

Windows 用户在完整的 Git 克隆中双击 **versions.cmd**，按数字选择版本。关闭游戏后再次打开菜单即可换版。每版有独立的试玩存档、画质配置和导入缓存。正常游玩已有存档请继续使用各版本自己的 run.cmd。

| 选择 | Git 版本 | 内容 |
| --- | --- | --- |
| 1 | feature/3d-models-lighting | 当前工程。全员 3D、唐门山城、光影与 F5 画质设置 |
| 2 | qingxi-before-remodel | 换模前的原版。保留清河生活、种田、送别与原光影 |
| 3 | qingxi-original | 当时的 main 版本。较早的清河镇与溪桥剧情 |

菜单用 Git 在本机提取历史版本，首次打开需要等待 Godot 4.8 导入资源。历史文件和试玩存档放在 %LOCALAPPDATA% 下的 QingxiVersions 文件夹。若使用浅克隆，可先执行 git fetch origin --tags。也可安装 Godot 4.8 并通过 GODOT_BIN 指定编辑器路径。

开发时可在完整克隆中运行以下命令，将两版放在不同目录，保留手头工作。

~~~powershell
git fetch origin --tags
git worktree add --detach ../qingxi-old qingxi-before-remodel
git worktree add --detach ../qingxi-3d qingxi-remodel-v1
~~~

## 全员三维人物

双击 `people.cmd` 打开独立人物图录，不读写游戏存档。共 28 页，109 名角色各有独立模型。按 F 查看面部近景，再按左右键逐人比较。按 Tab 或 M 打开目录，左右翻页，点选人物后拖动旋转、滚轮缩放。按 R 复位，H 隐藏文字，Esc 回到合影。原有的 `tangmen.cmd` 仍可单独查看唐门四人。

主线、村庄、清河镇、店铺、落霞岭、山田和小院共用三维角色。阿禾的衣装、背篓和武器随穿戴变化。黄牛、母鸡、公鸡和雏鸡也有独立模型。分组、源文件位置、重建命令与检查步骤详见[人物制作与校验](people/README.md)。

## 烟火清河 · 种田与卖菜

从主菜单进入游戏，等到可以自由走动，按 **G** 进山田。第一天就有金星标记的成熟小麦，可以直接试收。

- 点金星，收成默认进仓。按 **V** 选中要卖的作物，按标出的铜钱数卖一份或整叠。离开山田后按 **J** 也可以卖。
- 想边收边卖，按 **C** 切到「收获即卖」，再点金星。只卖刚摘下来的这一批，仓里已有的同类作物仍保留。再次按 **C** 或重新进田就会恢复入仓。
- 54 种作物的直接售价固定，无需接单、加工或走到集市。仓里留的作物不会腐坏，点配方才会消耗材料。例如两份小麦可以磨出两份面粉。
- **B** 选种，点空地播种并浇水，**Q** 浇全田，**R** 歇到次日，**H** 查种植说明，**Esc** 返回。
- 在大地图按 **L** 看生活簿、**Y** 回小院、**T** 调节时间流速。田地、小院、库存和人情跟随主线的三个存档位。使用旧版程序前请另存备份。剧情预览和时辰预览不开放田园操作。

生活玩法的测试脚本位于 `living/tests/` 以及 `living` 内各模块的 `tests/` 下。可运行 `godot --headless --path . --script res://living/tests/trade.gd` 检查售卖、留料、跨日和读档。

## 光影与材质

以清河镇为参照，村庄、溪桥、秋收路、望山亭、落霞岭和唐门沿用同一套时辰、天空光和天气变化。检查木料、瓦、墙灰和石岸时可在清晨、雨后与夜间各看一次。七间室内使用单独的局部光照与贴地阴影。

- [画质设置与调用方式](quality/README.md)涵盖三档预设、渲染比例、抗锯齿、材质、阴影及倒影。轻量档关闭实时倒影，均衡档使用 384 × 216，精致档使用 768 × 432。
- `almanac.gd` 调节天光与季节色。`village_surfaces.gd`、`tangmen/finish.gd` 和 `luoxia/mineral.gdshader` 处理不同建筑与地貌的材质。`flow_noise.gdshaderinc` 提供水流噪声。
- `shop_lighting/` 已包含室内所需的光照贴图。改动家具布局后，可在工程根目录用 `python shop_lighting/source/bake.py` 重新生成，再让 Godot 导入图片。仅此步骤需要 NumPy、SciPy 和 Pillow。

## 首次加载和寻路

进入游戏时，章节画面会显示准备进度。程序在这段时间绘制村庄、道路、镇内外、店铺和山岭的代表性视角，提前建立阴影、水面和遮挡所需的着色器缓存。首次启动或显卡驱动更新后可能需要多等一会儿。准备期间禁止写入人物存档，结束后再恢复玩家位置与剧情。无图形测试会跳过这个阶段。

室外鼠标寻路直接恢复 `navigation.json` 中的两张障碍网格，首次绕路无需重新遍历全图。修改地形、建筑、可通行区域后，请在项目根目录重新生成并校验。若修改了 `hero.gd` 中的地面或转角判定代码，先递增 `NAV_VERSION`。数据签名不匹配时，游戏会在加载阶段回退到原有碰撞检测并输出警告。

```text
godot --headless --path . --script res://tools/navigation.gd -- --bake
godot --headless --path . --script res://tools/navigation.gd
```

## 试玩

### 第一章 · 母亲的嘱托

双击 `run.cmd` 进入主菜单，新建存档后从屋前进门。想直接试这段，可以双击 `farewell_preview.cmd`，从粥碗旁开始，不读写人物存档。两个入口都支持 Godot 4.8，也可以用环境变量 `GODOT_BIN` 指定编辑器路径。

走到粥碗旁按 E，绕过桌角从正门出去，在门廊右侧按 E 背上药篓。娘会起身替阿禾松一松背带。送别会自动播完，按 E 可加快当句，长按 Esc 约 0.8 秒可跳过。等界面回来后，用方向键、WASD 或鼠标左键出门。还想听一遍嘱托，可以回到针线筐旁按 E。

本阶段实现到送药指引。过桥、换区、进店或上山都不会把嘱托替换成登记目标。回春堂验收、购买针线和行旅手记留待下一阶段。

开发验证可运行 `godot --headless --path . res://main.tscn -- --check --farewell`，检查取篓、演出、读档及鼠标行走。测试使用独立的 `user://check.json`。

### 清河镇

运行 `town.cmd --view`，或在 Godot 4.8 打开 [qinghe.tscn](qinghe.tscn) 按 F6，从全镇俯瞰开始。此入口单独使用 `user://qinghe_tour.json`。按 V 或移动进入街巷，再按 V 回到俯瞰，H 隐藏界面。直接双击 `town.cmd` 从问仙塔前步行开始，与主线共用进度。

在镇内按 M 打开本地舆图。左边选 15 处街坊之一，再按「循路前往」，或点右边的六家店，角色会走到门外。手动移动可随时接管。建议从西门沿百铺街走到问仙塔，在银杏树下向南转，过石拱桥到清河埠。沿南岸往西是渔市和木桥，往东是仓街和廊桥。回到塔前向北上石阶，经过书院可以继续去落霞岭。

在回春堂转动镜头可近看木门、窗棂和布幌。在石拱桥上按 F6 切换晨昏，按 F8 切换天气，可查看水面倒影、湿瓦和雨圈。按 F9 恢复正常时间。

### 主线与其他入口

双击 `bridge_preview.cmd` 可单独试玩「云海仙门」，从桥心开始，试玩不会读取或写入角色存档。

玩家走到溪桥桥心时，镜头和对白会自行推进。观看或跳过均会自动保存进度。旧档已取篓时沿用原位置和桥上进度，不补播送别。新档在送别中途退出会从刚取篓的门廊继续。

双击 `ridge_view.cmd` 直接查看[落霞岭地图](luoxia/README.md)与[唐门四人模型](tangmen/README.md)。方向键左右换景，0 查看全山，1 回到唐门，2–5 近看四人。单独查看人物可运行 `tangmen.cmd`。

双击 `luoxia.cmd` 从清河镇北门外上山，也可从镇内步行出北门。M 打开舆图后选择“唐门”，点击“循路前往”即可走到练武场。地图沿用主工程的时辰、季节和天气。

床边木箱可领长袍和木剑。出村向东走过石井、牛车和稻田，直到望山亭。沿路向东过清河桥进入清河镇，沿百铺街找回春堂。竹林及塔内测灵暂未开放。

双击 market.cmd 直接从百铺街醉月楼前开始，向东走可看回春堂和问仙塔。清河镇有 72 位具名居民。百铺街、东市、山坡和南岸共用实时日光、局部灯光和景深。临街摊位、桌椅与手推车参与碰撞，药材、蒸笼和茶具暂为场景装饰。

村庄与城镇在同一场景内，启动时载入模型，行走时按距离切换显示。

- WASD、方向键或左键点击地面移动。按住 Shift 跑步。走到人物或物品旁按 E、空格、回车或点击提示互动。
- 按住 Q / R 或按住鼠标右键、左键横拖，连续 360° 环绕。移动方向随镜头变化，小地图上方始终朝北。滚轮调整距离，C 复位。F 全屏，H 隐藏界面，N 静音，Esc 或 P 暂停。
- B 行囊。点击或方向键选择，回车穿卸。全部页可拖放换位。拖动模型旋转，滚轮缩放。Z / X 切换衣装和武器。
- M 舆图。滚轮或加减键缩放，拖动平移，悬停和点击查看地块，Home 定位。最细一级随场景切换。
- 进度、物品、穿戴、领取和探索记录保存在 Godot 的 user://qingxi_v1.json。重启从屋前出发。重温清晨保留物品和已发现地点。网页版 localStorage 不会自动导入。

## 时辰、四季和歇脚
- 初次进入为天元 1073 年七月初三辰时。现实 1 秒经过游戏 1 分钟。每月 30 天，三个月为一季，一年 360 天。暂停、行囊、舆图、休息选择期间不走时，退出后不计算离线时间。自动保存间隔 30 秒，旧档读取时沿用原有物品和任务。
- 到家中床边或清河镇西市长风驿门前按 E。打开木箱等近距离任务优先。按 1 小憩两小时，2 到下一个傍晚，3 到次日早七点。也可点选，Esc 取消。主角目前为凡人。
- F6 分时段预览，F7 切换季节，F8 循环天气，F9 退出预览并恢复世界时间。预览允许走动和旋转，暂停探索解锁、对话和时间推进。H 隐藏界面。天气每四个游戏小时按季节计算，同一日期读档保留天气。预览可跨季强制指定天气。
- 镇民按职业分班出摊和收工，部分人物会尝试就近避雨。离岗时人物和小地图标记一起隐藏。卫执事、守门人等保留。季节变化主要通过着色、花瓣落叶、麦田高度和雪层表现。
- 使用 Godot 图形模式运行 `--path . -- --check --seasons`，复查原有流程与新增时间测试，只写入 season_ 开头的实机图，使用独立测试存档。

## 工程

### 清河镇的材质与光照

- `qinghe_facades.gd` 给原有房屋添加第二个网格表面，64 栋房屋共用 8 套组合。构件和主体共用材质与遮挡过渡。替换房屋模型时请保留 `blender/qinghe.py` 的局部原点、顶点颜色与楼层高度。
- `tools/materials.cjs` 生成三张可平铺的数据贴图。木纹、灰泥和雨痕分别存入 `qinghe_fibres.png` 的红、绿、蓝通道，瓦片与石板的三通道存储高度、接缝明暗和色差。贴图已提交，安装与 chart.cjs 相同的依赖后可用 `node tools/materials.cjs` 重新生成。导入时保留多级纹理，材质按非颜色数据读取。
- `qinghe_gardens.gd` 在开局生成接触阴影、树冠和灯笼的覆盖图。街道与人物共用它。水面使用渲染层 2，倒影相机只看层 1，避免水面自反射。俯瞰时关闭镜面视口，保留桥船、岸石的接触阴影和低频水纹。
- 默认均衡档使用 120% 的 3D 渲染比例和 4× MSAA。行走时按 F5 可调至 60% 至 150%，界面与舆图单独绘制。

### 场景与路网

- 清河镇场景在 main.tscn 中的 Qinghe 节点。layout.json 定义路网、河岸、房屋、树木和街坊。建筑朝向的单位是四分之一圈，可以取小数。qinghe.gd 组装街区、地形、遮挡和碰撞。qinghe_banks.gd 构建驳岸与桥梁，qinghe_landmarks.gd、qinghe_gardens.gd、qinghe_fishing.gd 分别生成地标、植被与滨水陈设。blender/qinghe.py 构建房屋等模块并导出 blender/quarters.blend 和 models/quarters.glb。
- 路面和舆图已生成。若修改路网，先在工程外安装 Node.js 依赖 `@napi-rs/canvas@1.2.1` 并把依赖目录 node_modules 加入 NODE_PATH，在工程根目录运行 `node tools/chart.cjs` 重新生成 art/ways.png 和 art/qinghe.png，再用 Godot 导入。检查 qinghe_atlas.gd 里的街坊落点，运行图形模式 `godot --path . -- --check` 检查 15 个街坊和 6 个店铺的引路。
- townsfolk.json 保存镇民路线与对白。node tools/townsfolk.cjs --new 只重绘新增的 36 位镇民，并保留现有路线和对白。省略 --new 则重绘全部镇民。使用 Godot 重新导入生成的 PNG 和 GLB 后运行检查。
- 使用图形模式运行 `godot --path . --script res://tools/check_qinghe.gd`，可复查镇民路线、避雨点、店铺出入、桥面、码头与各地标间的寻路。报告写入 `user://qinghe_routes.json`，发现问题时进程返回非零退出码。
- main.tscn 挂载村庄、外道和望山亭。models/geometry.scn 是按材质合批的原生场景，Mill 是水车，Roof 是进屋隐藏的屋顶和外墙。角色、动效、光照与互动在运行时生成。
- main.gd 管理场景、任务、对话、进度、NPC、镜头和音频。hero.gd 管理碰撞、寻路和朝向，people/figure.gd 驱动三维人物骨架。interface.gd 绘制 HUD、行囊和舆图。journey.json 记录原始坐标、路点、物品和区域。
- blender/ 下保留场景和角色源模型与构建脚本。阿禾的实机与换装预览共用 models/people/hero.glb，models/avatar.scn 随旧素材保留。
- audio/ 包含一条由原网页合成器录制的 42 秒循环环境音乐以及七条提示及动作音效。画面使用 Godot 兼容渲染器，界面、雾、倒影和景深经过重新适配。
- 只需更新原版素材时才运行 tools/export.cjs 和 tools/audio.cjs，它们依赖同级 Qingxi3D 源码、Node.js、Playwright 与 Chrome。重新转换会覆盖导出数据。导入资产后使用 Godot 图形模式运行 --path . --script tools/build.gd 重建两个 scn，不能用 headless 构建 MultiMesh。
- 用本机 Godot 控制台程序运行 --path . -- --check 执行回归检查。使用 user://check.json 隔离存档，实机图保存在 screenshots。
