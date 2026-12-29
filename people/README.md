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

图录中的 109 人分别映射到不同的像素造型。黄牛、母鸡、公鸡与雏鸡另由 [animal.gd](animal.gd) 绘制。

- [roster.json](roster.json) 记录人物代号、身高和职业。[cast.json](ink/cast.json) 关联图集编号。共用图集和高度表见 [xianxia](../xianxia/)。
- 阿禾每格 80 × 112 像素，脚底位于 (40, 106)。每个方向对应一行，待机 4 帧、走路 8 帧、跑步 8 帧。`hero_basket.png` 负责背篓。[figure.gd](figure.gd) 根据镜头与行走方向之差选择朝向。
- 居民使用正面、背面图和水平翻转。[sheets.gd](ink/sheets.gd) 从原图生成步行、劳作和交谈帧，按编号和朝向缓存。主角、行囊和生活簿的显示共用 [pixel.gdshader](ink/pixel.gdshader)。
- `tools/cast_source/` 保留制作图集用的原始像素画。更新图集后，用 Godot 重新导入再运行下方检查。

## 回归检查

在工程根目录运行以下命令。去掉 `--headless` 并设置可写的 RESULTS 目录可保存动作截图。图录截图可在命令末尾追加 `-- --shots=目录`。

```text
godot --headless --path . --script res://people/check_gallery.gd
godot --headless --path . --script res://people/check_actions.gd
godot --headless --path . --script res://tools/check_cast.gd
```
