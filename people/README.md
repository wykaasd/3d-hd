# 青溪初晓 · 人物制作与校验

## 预览

在工程根目录双击 `people.cmd`，或在 Godot 4.8 中打开 `people/gallery.tscn` 按 F6。图录按页装载人物，不读写存档。也可运行 `people.cmd --page=23` 直接查看唐门弟子。

| 操作 | 效果 |
| --- | --- |
| Tab 或 M | 开关目录。可在目录中使用方向键和回车 |
| 左右键或 A、D | 合影时翻页，单人时逐个切换 |
| 点击人物或按 1 至 4 | 查看单人 |
| F 或右上角的「看面容」 | 切换正面近景，左右键逐人比较，拖动切换朝向 |
| 左键拖动、滚轮 | 旋转、缩放。放大后可上下拖动 |
| R、H | 复位、切换文字显示 |
| 右键、Esc 或 0 | 从单人返回合影 |

## 人物与文件

| 页码 | 分组 | 造型数 | 人物代号 |
| --- | --- | ---: | --- |
| 01 | 阿禾、娘、御剑人 | 3 | hero、mother、rider |
| 02 至 04 | 青溪村、秋收路和望山亭 | 12 | village_00 至 village_11 |
| 05 至 22 | 清河镇 | 72 | qh_0 至 qh_71 |
| 23 至 27 | 唐门院落 | 18 | tm_guard、tm_smith、tm_bow 与同组的编号角色 |
| 28 | 唐门四人 | 4 | tang、tan、gu、bo |

主地图共 109 个身份，对应 102 套八向人物。青溪与沿途 15 位、镇上 72 位、唐门 22 位，各区内部造型互不重复。两位铁匠、持枪守卫等 7 组在清河镇与唐门之间共用底图。黄牛、母鸡、公鸡与雏鸡另由 [animal.gd](animal.gd) 绘制。《归潮篇》保留 `xianxia/` 的原有剧情人物。

- [roster.json](roster.json) 记录角色身高与职业。[cast.gd](../tangmen/cast.gd) 另行登记唐门四位常驻角色。[roles.json](../yunxiu/cast/roles.json) 以姓名记录通用像素角色的优先次序。20 张有专用剧情代号的图按代号与身高优先匹配。
- [index.json](../yunxiu/cast/index.json) 收录 120 套通过检验的原稿及其 SHA-256。石青使用美术目录中 `可选替换/莫问天` 的 XX017。其西北、西、西南是单独绘制的 24 帧，转身时保留右臂和收起的左袖。其他角色的西侧三个方向沿用交付图集的镜像帧，非对称配饰会随朝向换边。图集 512 × 512，每格 64 × 64，脚锚点 (32, 58)。从上到下为南、东南、东、东北、北、西北、西、西南。每向 8 帧，停步用第 3 列。游戏中阿禾保留原名与身高，形象取自 XX001 林渊。
- [figure.gd](figure.gd) 用人物方向和相机角度计算图集行。站立呼吸、迈步、跑动、说话、入座依照剧情与人物状态切换。背篓、蓝布、兵器等见 [hero.gdshader](../yunxiu/cast/hero.gdshader)。角色是带透明裁切的 Sprite3D，纹理按最近像素读取。
- 素材在工程里随包分发，游玩无需联网或连接美术工作目录。需要接入同级 `仙侠百人_八向行走/godot_export` 的新批次时，在工程根目录运行 `python -B tools/yunxiu/sync_cast.py` 后执行 `godot --headless --path . --import`。外部补充素材在下一次启动时核对清单、图幅、帧数和摘要。设置环境变量 `QX_EMBEDDED_CAST=1` 可强制只读包内素材。

## 回归检查

在工程根目录运行以下命令。去掉 `--headless` 并设置可写的 RESULTS 目录可保存动作截图。图录截图可在命令末尾追加 `-- --shots=目录`。

```text
godot --headless --path . --script res://people/check_gallery.gd
godot --headless --path . --script res://people/check_actions.gd
godot --headless --path . --script res://tools/yunxiu/check_cast.gd
```
