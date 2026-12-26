# 青溪初晓 · 人物制作与校验

## 预览

在工程根目录双击 `people.cmd`，或在 Godot 4.8 中打开 `people/gallery.tscn` 按 F6。图录按页装载人物，不读写存档。也可运行 `people.cmd --page=23` 直接查看唐门弟子。

| 操作 | 效果 |
| --- | --- |
| Tab 或 M | 开关目录。可在目录中使用方向键和回车 |
| 左右键或 A、D | 合影时翻页，单人时逐个切换 |
| 点击人物或按 1 至 4 | 查看单人 |
| F 或右上角的「看面容」 | 切换正面近景，左右键逐人比较，拖动观察侧脸 |
| 左键拖动、滚轮 | 旋转、缩放。放大后可上下拖动 |
| R、H | 复位、切换文字显示 |
| 右键、Esc 或 0 | 从单人返回合影 |

## 人物与文件

| 页码 | 分组 | 造型数 | 模型代号 |
| --- | --- | ---: | --- |
| 01 | 阿禾、娘、御剑人 | 3 | hero、mother、rider |
| 02 至 04 | 青溪村、秋收路和望山亭 | 12 | village_00 至 village_11 |
| 05 至 22 | 清河镇 | 72 | qh_0 至 qh_71 |
| 23 至 27 | 唐门院落 | 18 | tm_guard、tm_smith、tm_bow 与同组的编号模型 |
| 28 | 唐门四人 | 4 | 沿用 models/tangmen 中的四个模型 |

图录共 109 人，维护 109 个独立的三维人物模型。院中 8 名执枪弟子、2 名锻造弟子和 8 名机弩弟子分别按站位编号，保留各自的脸、发型和身形。远处使用简化三维模型，靠近后切换为带骨架的持械人物。黄牛、母鸡、公鸡和雏鸡另有 ox、hen、rooster、chick 四个动物模型，未计入人物图录。

新模型的可编辑文件在 `blender/people/`，游戏文件在 `models/people/`，同一角色的文件名相同。按名字搜索 `people/roster.json` 可查代号、身高与服饰。唐门四人的合辑源文件仍在 `blender/tangmen.blend`。

人物沿用唐门四人的头身比例、17 骨基础骨架和顶点色材质，按年龄、职业和原造型调整身高、发式、衣装、配色与随身物。模型原点在脚底。身高在游戏内应用。GLB 保存蒙皮和静置姿态，动作由 Godot 驱动，未内嵌动作片段。

- `people/figure.gd` 驱动转身、行走、跑步、坐姿、交谈、劳作与弟子持械动作。唐门四人保留原来的 `tangmen/cast.gd`。两者共用 `tangmen/finish.gd` 和 `tangmen/pigment.gdshader`。
- 阿禾的三套衣装、两种武器和药篓按原装备栏切换。送别中的蓝布包分开控制。行囊预览使用同一份角色模型。生活簿使用所选居民的模型。
- `people/animal.gd` 负责村道、山田和小院里的动物。旧图像和旧模型保留，方便对照。

## 修改人物面容

在 `blender/people_identity.py` 里按姓名定位对应的一行。头宽以百分比记录，双眼间距的一半和眼睛高度用厘米表示。轮廓、眼形、眉形、鼻形、嘴形、肤色、瞳色、体格和细节可分别修改。脸型控制下颌、腮部、颧骨和太阳穴处的宽度，下巴的位置会影响口鼻间距。

- `blender/people_shapes.py` 保存轮廓和五官的曲线参数。`people_faces.py` 生成面部曲面、鼻梁和胡须，`people_features.py` 沿曲面生成眼睑、瞳仁、眉毛、嘴唇和皮肤细节。
- `blender/people_hair.py` 和 `people_heads.py` 负责发际线、分缝、鬓角及头饰。`people.py` 按体格调整肩宽、腰围及骨架位置。手工编辑时可在单人 Blend 中分别选择面部、眼睛、眉毛、嘴唇和发型。
- 原唐门四人沿用原来的独立模型。新增的 105 人各有一条面部记录和一份 Blend。眼眉和嘴形采用静态造型，未添加表情动画。

## 重建

已生成的文件可以直接导入游戏。手工改过 Blend 或 GLB 时请先另存副本，以下命令会覆盖同名文件。人物制作使用 Blender 5.3.1 的 Python 接口。

在 `blender/people_catalog.py` 的 DESIGNS 中维护造型。脚本从 journey.json、townsfolk.json、living/people/daily.gd 和 tools/townsfolk.cjs 读取原人物资料，写出 `people/roster.json`。头发与面部、配件、兵器分别见 people_heads.py、people_props.py 和 people_weapons.py。基础几何与绑定共用 tangmen.py 和 tangmen_rig.py。

在工程根目录执行以下命令可重建新增人物和动物，并刷新导入缓存。

```powershell
blender -b -t 6 --python blender/people.py
blender -b -t 6 --python blender/people_animals.py
godot --headless --path . --import
```

只重建阿禾与一名镇民可执行 `blender -b -t 6 --python blender/people.py -- hero qh_10`，然后重新导入。指定代号时仍然会刷新整份名册。唐门四人的重建步骤见[原模型说明](../tangmen/README.md)。

## 检查

下列命令依次核对图录覆盖、骨架和切页，检查阿禾的装备、朝向和送别剧情，最后复查居民日程与互动。请使用 Godot 4.8，或将 godot 替换为本机的编辑器路径。

```powershell
godot --headless --path . --script res://people/check_gallery.gd
godot --headless --path . --script res://people/check_actions.gd
godot --headless --path . --script res://living/people/tests/verify.gd
```

需要重新生成高清图录时，在有图形界面的环境运行以下命令。图片写入工程外的独立目录。

```powershell
godot --path . --resolution 1920x1080 --script res://people/check_gallery.gd -- --shots=../gallery
```


需要逐人复核五官时，使用下列命令分别渲染正面与 35° 侧面。用 `--codes=hero,mother,rider` 可只看指定人物。

```powershell
godot --path . --script res://people/check_faces.gd -- --shots=../portraits
godot --path . --script res://people/check_faces.gd -- --shots=../portraits --angle=35
```
