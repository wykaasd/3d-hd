# 《青溪初晓》归潮篇联调约定

第一、二章使用 [tales.gd](../story/tales.gd) 的台词，沿用 step 0 到 16 的进度。望山亭之后在 step 16 接入 [voyage.json](../story/voyage.json) 的第一个事件。事件执行、寻路、战斗、演出、存档和菜单由归潮篇脚本处理。下方是数据结构示例，当前章节和任务以剧情表为准。

## JSON 格式

```json
{
  "chapters": ["门牌", "云上学徒", "山河倒流", "信至青溪"],
  "events": [
    {"id":"reunion","chapter":3,"title":"来人","task":"到家门口接爹","hint":"回青溪村。","site":"door","actor":"爹","lines":[["爹","…"]],"kind":"talk","after":[["阿禾","…"]]},
    {"id":"path","chapter":3,"title":"同行","task":"去桥头","site":"bridge","kind":"choice","lines":[["阿禾","…"]],"choices":[{"text":"护送","lines":[["阿禾","…"]],"flag":"protect"},{"text":"追查","lines":[],"flag":"trace"}]},
    {"id":"trace_it","chapter":3,"title":"寻踪","task":"找足迹","site":"wheel","kind":"battle","arg":"reed","requires":"trace","lines":[],"after":[]}
  ]
}
```

按数组顺序执行。chapter 从数字 3 递增，chapters 只放第三章及以后。每个事件必有稳定唯一 id、chapter、title、task（不超16字）、site、kind。可选 hint、actor、lines、after、arg、requires（已选中的一个 flag 字符串）、unless（未选中的一个 flag）、flag（完成时记入）、reward（剧情道具名，字符串）。每页 [说话人,内容]，单页建议 48 字以内。choice 固定两个选项，各有 text、flag、lines，选择影响后续 requires 或 unless。两章自带 reply_joke 或 reply_guard 其一。最后一个无条件事件用 ending，完成后播放尾声与结算，开放自由探索。

## 可用地图与地点

- 家内 home（桌前）、stove（灶台）、book（药谱）
- 青溪村 door（家门口）、granny（周婆婆）、bridge（桥心）、wheel（水车）、field（秋收路）、pavilion（望山亭）
- 清河镇 shop（唐掌柜）、bellpost（灯柱）、tower（量灵台）、zhu（小竹）、elder（卫执事）、market（市集）、dock（北门驿站）
- 落霞岭 pass（山口）、herb（兰草）、lake（照枫湖）、falls（听瀑栈道）、cart（药队）、airship（飞舟码头）
- 天柱山宗门与后山天柱墟同在全新大地图。gate（宗门）、west（西灯）、east（东灯）、bell（中央镇钟）、whale（石鲸渡）、heart（峰顶）、archive（藏书处）、school（演武坪）、post（山上信驿）

## kind 与顺序

talk、choice、battle、knock（玉璧仿敲）、breath（节律修炼）、brew（配药）、seal（转环解阵）、flight（乘飞艇上山的过场，site 必为 airship，之后开放上山）、letter（寄信）、ending。小游戏后都有 after。每个事件一个 kind。可在同一 site 连续安排。六场主线战斗的顺序见 [story-notes.md](story-notes.md)。运行 `tools/check_voyage_text.gd` 检查剧情选择和回复页序。
