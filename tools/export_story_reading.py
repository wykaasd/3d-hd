"""Build the standalone Chinese reading copy with python tools/export_story_reading.py."""

import json
import re
from html import escape
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "归潮篇剧本.html"


def read(path):
    return (ROOT / path).read_text(encoding="utf-8-sig")


def literal(source, name):
    """Only read constants containing JSON literals. Never evaluate GDScript."""
    start = re.search(r"(?m)^const\s+" + name + r"\s*=\s*", source)
    if not start:
        raise ValueError("缺少常量 " + name)
    return json.JSONDecoder().raw_decode(source, start.end())[0]


def prologue():
    tales = read("story/tales.gd")
    c = read("pixel/chronicle.gd")
    game = read("pixel/adventure.gd")
    titles, tasks, actions, hints, maps, names = (
        literal(c, key) for key in ("STEPS", "TASKS", "ACTION", "HINTS", "REALMS", "NAMES")
    )
    blocks = "WAKE - - GOODBYE CROSS PICK FOUND OPEN HOME LIST TICKET TOKEN RETURN TRIAL SHAME END"
    events = []
    for i, key in enumerate(blocks.split()):
        source = c if key in ("GOODBYE", "CROSS") else tales
        events.append(dict(id="opening" + str(i), chapter=1 if i < 9 else 2, title=titles[i],
                           task=tasks[i], action=actions[i], hint=hints[i], place=names[maps[i]],
                           lines=literal(source, key) if key != "-" else []))

    # Breakfast, two travel prompts and the trial variants live in the controller.
    bowl = re.search(r'talk\((\[\[.*?\]\])\s*,\s*"out"\)', game)
    if bowl:
        events[1]["lines"] = json.loads(bowl[1])
    options = game.split("func options()", 1)[1].split("\nfunc ", 1)[0]
    # Other prompts may be added to this match block. Only take our two named
    # branches and the default (answer) prompt, all of which are literal pairs.
    pairs = re.findall(r'(?:"(\w+)"\s*:\s*)?return\s+(\[\s*".*?"\s*,\s*".*?"\s*\])', options)
    prompts = {name: json.loads(value) for name, value in pairs}
    ride, dry = prompts["ride"], prompts["dry"]
    reply = prompts["answer"] if "answer" in prompts else prompts[""]
    events[7]["prompt"] = ride
    events[8]["prompt"] = dry
    events[8]["days"] = literal(c, "DRY")
    events[9]["before"] = literal(tales, "NEXT")
    events[14]["choices"] = [
        dict(text=text, flag=flag, lines=pages)
        for text, flag, pages in zip(reply, ("reply_joke", "reply_guard"), literal(tales, "REPLIES"))
    ]
    quiet = literal(tales, "QUIET")
    variants = [dict(text="定住一至两息", lines=quiet[:1])]
    for n, words in re.findall(r'if hits\s*==\s*(\d):\s*quiet\[0\]\[1\]\s*=\s*(".*?")', game):
        variants.append(dict(text="三息全中" if n == "3" else "一息也没定住",
                             lines=[[quiet[0][0], json.loads(words)]]))
    events[14]["variants"] = variants
    events[14]["after"] = quiet[1:]
    return literal(c, "CHAPTER"), events


def manuscript():
    titles, events = prologue()
    doc = json.loads(read("story/voyage.json"))
    route = read("river/route.gd")
    names = literal(read("pixel/chronicle.gd"), "NAMES")
    places = {key: names[int(n)] + " · " + label for key, n, label in re.findall(
        r'"(\w+)"\s*:\s*\[(\d+),[^\n"]*?"([^"]+)"\]', route)}
    for key, label in literal(read("river/ruins/sites.gd"), "LABELS").items():
        places[key] = names[4] + " · " + label
    actions = literal(route, "TITLES")
    rivals = dict(literal(route, "RIVALS"))
    for event in doc["events"]:
        event["place"] = places[event["site"]]
        event["action"] = actions[event["kind"]]
        if event["kind"] == "battle":
            event["action"] += " · " + rivals[event["arg"]]
        events.append(event)
    extras = []
    stories = doc.get("side_stories")
    if stories:
        actions.setdefault("night", "夜间探查")
        actions.setdefault("search", "调查")
        for i, (title, hint, _, stages, reward) in enumerate(literal(route, "QUESTS")):
            parts = []
            for j, (site, task, kind, *args) in enumerate(stages):
                key = f"side{i}_{j}"
                if key not in stories:
                    continue
                action = actions[kind]
                if kind == "battle":
                    action += " · " + rivals[args[0]]
                parts.append('<article><h3>' + escape(task) + '</h3><div class="place">' +
                             escape(places[site]) + '</div>' + pages(stories[key].get("lines", [])) +
                             '<p class="action">' + escape(action) + '</p>' +
                             pages(stories[key].get("after", [])) + '</article>')
            if parts:
                extras.append('<details><summary>' + escape(title) + '</summary><p class="hint">' +
                              escape(hint) + '</p>' + "".join(parts) + '<p class="reward">获得　' +
                              escape(reward) + '</p></details>')
    nights = []
    encounters = literal(read("river/village.gd"), "RIVALS")
    for name, fight in encounters.items():
        story = doc["night_stories"][name]
        nights.append('<details><summary>' + escape(name) + '</summary><p class="hint">' +
                      escape(rivals[fight]) + ' · 初次取胜后</p>' + pages(story["after"]) + '</details>')
    return titles + doc["chapters"], events, "".join(extras), "".join(nights)


def pages(lines):
    return "".join(
        '<p class="line"><b>{}</b><span>{}</span></p>'.format(escape(actor), escape(words))
        for actor, words in lines
    )


def options(choices, label):
    result = ['<fieldset><legend>' + label + '</legend><div class="buttons">']
    for i, opt in enumerate(choices):
        result.append('<button type="button" data-flag="{}" aria-pressed="{}">{}</button>'.format(
            escape(opt.get("flag", "")), "false" if i else "true", escape(opt["text"])))
    result.append("</div>")
    for opt in choices:
        result.append('<div class="response"><small>' + escape(opt["text"]) + '</small>'
                      + pages(opt.get("lines", [])) + '</div>')
    return "".join(result) + "</fieldset>"


def letter(event, labels):
    """The eighth chapter reuses the earlier choice. It adds no new decision."""
    lines = event["lines"]
    at = event["reply_at"]
    if not 0 <= at <= len(lines):
        raise ValueError("回信的插入位置超出台词范围")
    parts = [pages(lines[:at])]
    for flag in ("study", "truth"):
        parts.append(f'<div class="response" data-reply="{flag}"><small>家书选了「' +
                     escape(labels[flag]) + '」</small>' + pages(event["replies"][flag]) + '</div>')
    if at < len(lines):
        parts.append('<div class="response"><small>回信下文</small></div>')
    return "".join(parts) + pages(lines[at:])


def scene(event, labels):
    attrs = " ".join('data-{}="{}"'.format(k, escape(event[k]))
                     for k in ("requires", "unless", "flag", "kind") if event.get(k))
    condition = []
    for key, prefix in [("requires", "已选"), ("unless", "未选")]:
        trigger = event.get(key)
        if trigger:
            condition.append(prefix + "「" + labels[trigger] + "」")
    result = ['<article id="scene-{}" {}>'.format(escape(event["id"]), attrs)]
    if event.get("before"):
        result += ['<h3>三日后</h3>', pages(event["before"])]
    if condition:
        result.append('<small>' + escape("，".join(condition)) + '</small>')
    result += ['<h3>' + escape(event["title"]) + '</h3>',
               '<div class="place">' + escape(event["place"]) + '</div>',
               '<p class="task">' + escape(event["task"]) + '</p>']
    if event.get("hint"):
        result.append('<p class="hint">' + escape(event["hint"]) + '</p>')
    lines = event.get("lines", [])
    if event["id"] == "opening5":
        for note, part in zip(("第一株", "第二株", "第三株"), (lines[:1], lines[1:2], lines[2:])):
            result += ['<p class="action">采照夜兰 · ' + note + '</p>', pages(part)]
    else:
        action = '<p class="action">' + escape(event["action"]) + '</p>'
        if event.get("kind") in ("battle", "seal", "brew", "knock", "flight", "breath", "letter"):
            result += [pages(lines), action]
        else:
            result += [action, letter(event, labels) if event.get("replies") else pages(lines)]
    if event.get("prompt"):
        result.append('<p class="hint">可选　' + escape("　/　".join(event["prompt"])) + '</p>')
    for day, speaker, line in event.get("days", []):
        result += ['<p class="action">' + escape(day) + '</p>', pages([(speaker, line)])]
    if event.get("choices"):
        result.append(options(event["choices"], "阿禾的选择"))
    if event.get("variants"):
        result.append(options(event["variants"], "测灵时的表现"))
    result.append(pages(event.get("after", [])))
    if event.get("reward"):
        result.append('<p class="reward">获得　' + escape(event["reward"]) + '</p>')
    return "".join(result) + "</article>"


def memories():
    c = read("pixel/chronicle.gd")
    parts = []
    for name, place, lines in zip(*(literal(c, key) for key in ("TITLES", "ECHO_PLACES", "MEMORIES"))):
        parts.append('<article><h3>' + escape(name) + '</h3><div class="place">' +
                     escape(place) + '</div>' + pages(lines) + '</article>')
    parts.append('<article><h3>集齐五声</h3>' + pages(literal(c, "EXTRA")) + '</article>')
    parts.append('<article><h3>沿途闲谈</h3>' + pages(literal(c, "CHAT").items()) + '</article>')
    return "".join(parts)


def exchange(label, lines):
    return '<p class="action">' + escape(label) + '</p>' + pages(lines)


def fold(title, parts):
    return '<details><summary>' + escape(title) + '</summary>' + "".join(parts) + '</details>'


def opening_extras(labels):
    """Read the optional encounters and inspections from the opening controller."""
    game = read("pixel/adventure.gd")
    block = game.split("func activate(", 1)[1].split("\nfunc ", 1)[0]
    gate = re.search(r'talk\((\[\["娘",.*?\]\])\)', block)
    chats = [exchange("没喝粥就出门", json.loads(gate[1]))]
    conditions = {"step<2": "喝粥前", "step==3": "背篓前", "step>=9": "晒药后",
                  "step>=10": "看榜后", "step==11": "找签时", "step>=15": "测灵后",
                  "best==6": "打水漂跳了六下"}
    quoted = r'"(?:[^"\\]|\\.)*"'
    actor = ""
    for line in block.splitlines():
        npc = re.search(r'nameplate\s*==\s*(' + quoted + ')', line)
        if npc:
            actor = json.loads(npc[1])
        speech = re.search(r':\s*line\s*=\s*(".*)', line)
        if not speech:
            continue
        trigger = re.search(r'(?:step|best)\s*[=<>]+\s*\d+', line[:speech.start()])
        label = conditions.get(trigger[0].replace(" ", ""), "再访") if trigger else "再访"
        texts = re.findall(quoted, speech[1])
        for i, text in enumerate(texts):
            note = label
            if len(texts) == 2:
                flag = ("reply_joke", "reply_guard")[i]
                note += " · 已选「" + labels[flag] + "」"
            chats.append(exchange(note, [(actor, json.loads(text))]))
    actions = {key: label for label, key in re.findall(r',"([^"]+)","(\w+)"\]\)', game)}
    inspect = []
    objects = re.search(r"var extra\s*=\s*\{(.*?)\}", block, re.S)[1]
    for key, value in re.findall(r'"(\w+)"\s*:\s*(.*?)(?=,\s*"\w+"\s*:|$)', objects, re.S):
        texts = re.findall(quoted, value)
        for i, text in enumerate(texts):
            note = actions[key]
            if len(texts) == 2:
                note += (" · 拾玉后", " · 拾玉前")[i]
            inspect.append(exchange(note, [("阿禾", json.loads(text))]))
    return fold("出门与重访", chats) + fold("屋里与山上", inspect)


def streets():
    source = read("river/streets.gd")
    people = literal(source, "PEOPLE")

    def dialogue(person, script):
        lines = [script] if isinstance(script, str) else script
        return [("阿禾" if t.startswith("~") else people[person][0], t.lstrip("~")) for t in lines]

    parts = []
    tasks = literal(source, "DELIVERY")
    for i, (title, stops, reward) in enumerate(literal(source, "RUNS")):
        route = [exchange(people[person][0], dialogue(person, tasks[i][j]))
                 for j, person in enumerate(stops)]
        route.append('<p class="reward">获得　' + escape(reward) + '</p>')
        parts.append(fold("捎话 · " + title, route))
    visits = [(label, literal(source, key)) for label, key in (
        ("白天", "DAY"), ("白天再聊", "AGAIN"), ("夜里", "NIGHT"), ("夜里再聊", "LATE"))]
    for i, person in enumerate(people):
        parts.append(fold(person[0], [exchange(label, dialogue(i, scripts[i]))
                                      for label, scripts in visits]))
    return "".join(parts)


def houses():
    areas = {}
    for home in json.loads(read("river/houses.json")):
        place, host = home["name"], home["host"]
        areas.setdefault(home["area"], []).append(
            '<article><h3>' + escape(place) + '</h3>' +
            exchange("白天", [(host, home["day"])]) +
            exchange("夜里", [(host, home["night"])]) +
            exchange(home["use"], [(place, home["desc"]), (place, home["result"])]) + '</article>')
    return "".join(fold(name + " · " + str(len(rows)) + " 户", rows) for name, rows in areas.items())


def itinerary():
    plan = ROOT / "docs" / "归潮篇三小时流程.md"
    if not plan.is_file():
        return ""
    rows = re.findall(r"^\| (\d+–\d+) \| (.*?) \| (.*?) \|", plan.read_text(encoding="utf-8-sig"), re.M)
    if not rows or rows[0][0].split("–")[0] != "0" or rows[-1][0].split("–")[1] != "180":
        raise ValueError("剧本导出时未找到完整的三小时路线")
    parts = ['<details class="plan"><summary>三小时首玩路线</summary>',
             '<p class="hint">各段时间是含探索、夜谈和支线的设计目标。只走主线会更快。</p>']
    for n, (minutes, chapter, words) in enumerate(rows, 1):
        parts.append(f'<a href="#ch{n}"><b>{escape(minutes)} 分钟</b> {escape(chapter)} ↗</a>'
                     f'<p>{escape(words)}</p>')
    return "".join(parts) + "</details>"


def build():
    titles, events, extras, nights = manuscript()
    labels = {"airborne": "登上飞艇"}
    for event in events:
        if event.get("flag"):
            labels[event["flag"]] = event["title"]
        for choice in event.get("choices", []):
            labels[choice["flag"]] = choice["text"]
    links, jumps, chapters = [], [], []
    sections = [("第" + "一二三四五六七八九十"[i] + "章", title,
                 "".join(scene(e, labels) for e in events if e["chapter"] == i+1))
                for i, title in enumerate(titles)]
    if extras:
        sections.append(("支线", "沿途的委托", extras))
    if nights:
        sections.append(("夜谈", "借影试心", nights))
    sections.append(("附录", "山河五声与沿途闲谈", memories()))
    sections.append(("附录", "开场岔路与重访", opening_extras(labels)))
    sections.append(("附录", "清河镇街坊与捎话", streets()))
    sections.append(("附录", "清河镇入户见闻", houses()))
    for n, (number, title, content) in enumerate(sections, 1):
        title = escape(title)
        links.append(f'<a href="#ch{n}"><span>{number}</span>{title}</a>')
        jumps.append(f'<option value="ch{n}">{number}　{title}</option>')
        chapters.append(f'<section id="ch{n}"><h2><small>{number}</small>{title}</h2>{content}</section>')
    return (PAGE.replace("@LINKS@", "".join(links)).replace("@JUMPS@", "".join(jumps))
            .replace("@PLAN@", itinerary())
            .replace("@CHAPTERS@", "".join(chapters)))


PAGE = """<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>青溪初晓 · 归潮篇｜分支剧本</title>
<style>
:root{--paper:#f8f6ef;--ink:#202f2b;--teal:#215b52;--soft:#55675d;--rust:#924226;--rule:#d7d8c9;
  --song:"Songti SC","Noto Serif CJK SC",SimSun,serif}
*{box-sizing:border-box} [hidden]{display:none!important}
body{margin:0;background:var(--paper);color:var(--ink);font:16px/1.8 "Microsoft YaHei","PingFang SC",sans-serif}
.sheet{max-width:1100px;margin:auto;display:grid;grid-template-columns:225px 1fr;gap:7%;padding:0 4vw}
aside{position:sticky;top:0;height:100vh;overflow:auto;align-self:start;padding:52px 0 30px}
a{color:inherit;text-decoration:none}
.brand{color:var(--teal);font: bold 22px var(--song);letter-spacing:.14em}
nav{margin:24px 0;border-top:1px solid var(--rule);padding-top:14px}
nav a{display:flex;align-items:baseline;gap:12px;font-size:14px;padding:7px 0;color:var(--soft)}
nav span{color:var(--rust);font-size:12px;min-width:3em}
nav a:hover,nav a[aria-current]{color:var(--teal);font-weight:bold}
button,select{appearance:none;font:inherit;cursor:pointer;background:transparent;color:var(--teal);
  border:1px solid #95aba0;border-radius:4px;padding:8px 15px;font-size:14px}
button:hover{border-color:var(--teal);background:#e2ebe1}
button[aria-pressed=true]{color:white;background:var(--teal);border-color:var(--teal)}
:focus-visible{outline:3px solid var(--rust);outline-offset:3px}
select{display:none}
main{min-width:0;padding-bottom:20vh;max-width:680px}
header{padding:58px 0 36px;border-bottom:1px solid var(--teal)}
h1,h2,h3{margin:0;font-family:var(--song);line-height:1.4}
h1{font-size:clamp(40px,5vw,58px);letter-spacing:.12em;color:var(--teal)}
header p,.hint,.place,.reward,.action,small,legend,#status{font-size:14px;color:var(--soft)}
header p{margin:12px 0 0} #status{display:block;margin-top:10px;font-size:13px}
h2{font-size:31px;padding:46px 0 22px;color:var(--teal)}
small,legend,.action{color:var(--rust)}small{display:block;margin-bottom:5px;font-family:sans-serif}
h2 small{letter-spacing:.24em;margin-bottom:8px}
article{border-top:1px solid var(--rule);padding:30px 0 34px}
details{border-top:1px solid var(--rule);padding:18px 0}
summary{cursor:pointer;font:bold 21px/1.6 var(--song);color:var(--teal)}
details .hint{margin-top:12px}details article:last-of-type{padding-bottom:0}
.plan{border:0;padding:20px 0 0}.plan summary{font:600 16px/1.6 "Microsoft YaHei",sans-serif}
.plan a{display:block;color:var(--teal);font-weight:600;margin-top:20px;font-size:15px}
.plan b{margin-right:12px;color:var(--rust);font-variant-numeric:tabular-nums}
.plan a:hover{text-decoration:underline}.plan p{margin-top:4px}
h3{display:inline;font-size:23px;letter-spacing:.05em}
.place{display:inline-block;margin-left:16px}
p{margin:0}.task{margin-top:7px;color:var(--teal);font-weight:600}
.hint{margin:2px 0 16px}.action,.reward{margin-top:16px}
.action::before{content:"◇";margin-right:8px}.reward{color:var(--teal)}
.line{display:grid;grid-template-columns:6em 1fr;gap:16px;align-items:baseline;margin:12px 0 0;
  font:18px/1.9 var(--song);overflow-wrap:anywhere}
.line b{color:var(--teal);font:600 14px/1.65 "Microsoft YaHei","PingFang SC",sans-serif}
.line span{white-space:pre-line}
fieldset{min-width:0;padding:18px 0 12px;margin:24px 0 4px;border:0;border-top:1px solid var(--rule)}
legend{padding:0 14px 0 0}.buttons{display:flex;flex-wrap:wrap;gap:8px}
.response small{display:none}.full .response small{display:block;margin-top:24px}
@media(min-width:851px) and (max-height:800px){
  aside{padding:24px 0 16px}nav{margin:14px 0;padding-top:8px}nav a{padding:4px 0}
}
@media(max-width:850px){
  .sheet{display:block;padding:0 5vw}main{margin:auto}
  aside{display:flex;align-items:center;justify-content:space-between;height:auto;gap:10px;
    padding:12px 0;background:var(--paper);border-bottom:1px solid var(--rule);z-index:1}
  section{scroll-margin-top:68px}
  .brand,nav,#status{display:none}select{display:block;appearance:auto;min-width:0;max-width:62%;padding:8px 5px}
  #full{padding:8px 10px;white-space:nowrap}
  header{padding:34px 0 24px}h2{padding-top:32px;font-size:27px}
  .line{grid-template-columns:4em 1fr;gap:10px;font-size:17px}
}
@media(max-width:520px){
  .place{display:block;margin:6px 0 0}.line{display:block;margin-top:16px}.line b{display:block}
}
@media print{
  body{background:white}.sheet{display:block;padding:0}aside,.buttons{display:none}
  main{padding:0;max-width:none}header{padding-top:0}
  section+section{break-before:page}h2,h3,.action,.place{break-after:avoid}
  .line{break-inside:avoid;margin-top:6px;font-size:12pt}article{padding:15px 0}
}
</style>
</head>
<body>
<div class="sheet">
<aside>
<a href="#top" class="brand">青溪初晓</a>
<nav aria-label="章节">@LINKS@</nav>
<select aria-label="跳转到章节">@JUMPS@</select>
<button id="full" type="button" aria-pressed="false">展开全稿</button>
<output id="status" aria-live="polite"></output>
</aside>
<main id="top">
<header>
<small>青溪初晓　／　分支剧本 · 含结局</small>
<h1>归潮篇</h1>
<p>点选阿禾的回答，后面的场景会随之改变。展开全稿可对照所有分支。</p>
@PLAN@
</header>
@CHAPTERS@
</main>
</div>
<script>
const full=document.querySelector("#full"), jump=document.querySelector("select");
const sections=[...document.querySelectorAll("section")], links=[...document.querySelectorAll("nav a")];
const scenes=[...document.querySelectorAll("article[id]")];
function render(){
  const all=document.body.classList.contains("full"), flags=new Set();
  let count=0;
  for(const article of scenes){
    const {requires,unless,flag,kind}=article.dataset;
    const active=(!requires||flags.has(requires))&&(!unless||!flags.has(unless));
    article.hidden=!active&&!all;
    if(active)count++;
    for(const part of article.querySelectorAll("[data-reply]")){
      part.hidden=!all&&part.dataset.reply!==(flags.has("truth")?"truth":"study");
    }
    for(const group of article.querySelectorAll("fieldset")){
      const buttons=group.querySelectorAll("button");
      group.querySelectorAll(".response").forEach((line,i)=>{
        const chosen=buttons[i].getAttribute("aria-pressed")==="true";
        line.hidden=!chosen&&!all;
        if(active&&chosen&&buttons[i].dataset.flag)flags.add(buttons[i].dataset.flag);
      });
    }
    if(active&&flag)flags.add(flag);
    if(active&&kind==="flight")flags.add("airborne");
  }
  full.setAttribute("aria-pressed",String(all));
  full.textContent=all?"按选择阅读":"展开全稿";
  document.querySelector("#status").textContent=all?"主线全稿 · "+scenes.length+" 场":"当前主线 · "+count+" 场";
}
function setFull(all){
  document.body.classList.toggle("full",all);
  for(const story of document.querySelectorAll("section details")){
    if(all)story.dataset.open=String(story.open);
    story.open=all||story.dataset.open==="true";
  }
  render();
}
full.onclick=()=>{
  const target=scenes.find(s=>!s.hidden&&s.getBoundingClientRect().bottom>100);
  const y=target?.getBoundingClientRect().top;
  setFull(!document.body.classList.contains("full"));
  if(target&&!target.hidden)window.scrollBy(0,target.getBoundingClientRect().top-y);
};
document.querySelector("main").addEventListener("click",event=>{
  const btn=event.target.closest("button");
  if(!btn)return;
  for(const other of btn.parentNode.children)other.setAttribute("aria-pressed",String(other===btn));
  if(document.body.classList.contains("full")){
    const y=btn.getBoundingClientRect().top;
    setFull(false);
    window.scrollBy(0,btn.getBoundingClientRect().top-y);
  }else render();
});
jump.onchange=()=>document.getElementById(jump.value).scrollIntoView();
function track(){
  const first=sections.findIndex(s=>s.getBoundingClientRect().top>110);
  const current=first<0?sections.length-1:Math.max(0,first-1);
  links.forEach((a,i)=>i===current?a.setAttribute("aria-current","location"):a.removeAttribute("aria-current"));
  jump.selectedIndex=current;
}
render();track();window.addEventListener("scroll",track,{passive:true});
</script>
</body>
</html>
"""


if __name__ == "__main__":
    OUTPUT.write_text(build(), encoding="utf-8")
    print(OUTPUT)
