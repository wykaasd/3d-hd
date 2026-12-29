# 唐门院落 · 像素人物

宗主唐明伟、大师兄谭祥贵、二师兄顾嘉诚和三师妹谭博之常驻[落霞岭](../luoxia/README.md)的唐门院落。四人和十八名习武弟子共用[像素人物图集](../people/README.md)。站位、身高、名牌和朝向见 [cast.gd](cast.gd) 和 [disciples.gd](disciples.gd)。院中央 x = 164 留给玩家通行。

## 预览

Windows 双击工程根目录的 `tangmen.cmd`，也可用 Godot 4.8 打开 `tangmen.tscn` 后按 F6。启动脚本支持指定环境变量 `GODOT_BIN` 为 Godot 编辑器完整路径。预览不会读取或写入原游戏存档。

- 点击人物或按 1–4 单独查看，左右键切换。按 0、Esc 或鼠标右键返回合影。
- 按住左键横拖旋转，滚轮放大后竖拖平移。R 复位，H 隐藏或恢复标注。
- 在院落看四人，请运行 `ridge_view.cmd` 或 `luoxia/preview.tscn`。站位、朝向、名牌和待机动作保存在 `cast.gd`。移动人物时须保留院落中央的通道。
