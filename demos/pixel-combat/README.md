# 像素风战斗 Demo

用 Godot 4.8 导入本目录的 `project.godot`，按 F5 进入演武台。Windows 上如果 Godot 安装在启动脚本指定的默认路径，也可以双击 `启动验证.cmd`。

主角由同一套骨骼驱动像素和三维两种呈现。按 V 可以切换对照。人物的分层绘制和服饰在 `pixels.gd`，步态、摆臂与攻击姿势在 `actor.gd`，移动、命中与连招输入在 `arena.gd`。

| 按键 | 自由练习 |
| --- | --- |
| WASD | 按镜头方向移动 |
| J | 每按一次出一招，依次为刺拳、后手直拳、侧踢。间隔超过 0.55 秒重新起手 |
| O | 巨剑术 |
| Q / R | 旋转镜头 |
| Tab | 切换俯视与侧面 |
| V / F | 切换人物风格 / 开关特效 |
| P / H | 暂停 / 隐藏界面 |
| B | 切换回放与自由练习 |

在本目录执行 `godot --headless --import` 后，运行 `godot --headless --script smoke.gd --quit-after 55`。检查输出中出现 `CONTROLS OK`。
