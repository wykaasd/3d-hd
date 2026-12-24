# 青溪初晓 · Godot 4.8

这里是从 Qingxi3D 迁入的开发工程。双击 run.cmd 试玩，双击 open_editor.cmd 打开本机编辑器。也可以在 Godot 4.8 导入 project.godot 后按 F5。运行时无需浏览器、Blender 或 Node.js。

## 试玩
从屋前进门，床边木箱可领长袍和木剑。靠近右边的粥碗按 E 喝粥，在门廊右边取药篓，到溪桥中央远眺，再向东走过石井、牛车和稻田，直到望山亭。沿路向东过清河桥进入清河镇，沿百铺街走到广场，向北找卫执事。绕过问仙塔可沿坡道走到书院和北门，向东穿过商会到东门，向南经戏园、三座跨河桥到渔市、清河埠和仓街。可原路返回。竹林、店铺室内及塔内测灵暂未开放。

双击 market.cmd 直接从百铺街醉月楼前开始，向东走可看回春堂和问仙塔。清河镇有 72 位具名居民。百铺街、东市、山坡和南岸共用实时日光、局部灯光和景深。临街摊位、桌椅与手推车参与碰撞，药材、蒸笼和茶具暂为场景装饰。

双击 town.cmd 可直接从问仙塔前广场试玩，与正常入口共用进度。过望山亭后按 V 俯瞰全镇，再按 V 或移动返回，H 隐藏界面。村庄与城镇在同一场景内，当前启动时载入模型，行走时按距离切换显示。

- WASD、方向键或左键点击地面移动。按住 Shift 跑步。走到人物或物品旁按 E、空格、回车或点击提示互动。
- 按住 Q / R 或按住鼠标右键、左键横拖，连续 360° 环绕。移动方向随镜头变化，小地图上方始终朝北。滚轮调整距离，C 复位。F 全屏，H 隐藏界面，N 静音，Esc 或 P 暂停。
- B 行囊。点击或方向键选择，回车穿卸。全部页可拖放换位。拖动模型旋转，滚轮缩放。Z / X 切换衣装和武器。
- M 舆图。滚轮或加减键缩放，拖动平移，悬停和点击查看地块，Home 定位。最细一级随场景切换。
- 进度、物品、穿戴、领取和探索记录保存在 Godot 的 user://qingxi_v1.json。重启从屋前出发。重温清晨保留物品和已发现地点。网页版 localStorage 不会自动导入。

## 工程
- 清河镇场景在 main.tscn 中的 Qinghe 节点。layout.json 定义街道、地标与建筑坐标。qinghe.gd 负责组装街区、桥梁、地形、遮挡和碰撞。blender/qinghe.py 构建模块并导出 blender/quarters.blend 和 models/quarters.glb。修改路网后在工程根目录运行 node tools/chart.cjs 重新生成 art/ways.png 和 art/qinghe.png，再用 Godot 导入。townsfolk.json 保存镇民路线与对白。node tools/townsfolk.cjs --new 只重绘新增的 36 位镇民，并保留现有路线和对白。省略 --new 则重绘全部镇民。使用 Godot 重新导入生成的 PNG 和 GLB 后运行检查。
- main.tscn 挂载村庄、外道和望山亭。models/geometry.scn 是按材质合批的原生场景，Mill 是水车，Roof 是进屋隐藏的屋顶和外墙。角色、动效、光照与互动在运行时生成。
- main.gd 管理场景、任务、对话、进度、NPC、镜头和音频。hero.gd 管理碰撞、寻路、八方向精灵。interface.gd 绘制 HUD、行囊和舆图。journey.json 记录原始坐标、路点、物品和区域。
- blender/ 下保留望山亭源模型和构建脚本。models/avatar.scn 是行囊和舆图共享的分层角色模型。
- audio/ 包含一条由原网页合成器录制的 42 秒循环环境音乐以及七条提示及动作音效。画面使用 Godot 兼容渲染器，界面、雾、倒影和景深经过重新适配。
- 只需更新原版素材时才运行 tools/export.cjs 和 tools/audio.cjs，它们依赖同级 Qingxi3D 源码、Node.js、Playwright 与 Chrome。重新转换会覆盖导出数据。导入资产后使用 Godot 图形模式运行 --path . --script tools/build.gd 重建两个 scn，不能用 headless 构建 MultiMesh。
- 用本机 Godot 控制台程序运行 --path . -- --check 执行回归检查。使用 user://check.json 隔离存档，实机图保存在 screenshots。
