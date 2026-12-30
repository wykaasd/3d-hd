"""Rebuild kit/valley.glb from named native Blender-exported nodes, offline.
Supply the original source models directory as argv[1].
No full city or scene transforms, cameras, or source scripts are carried over.
"""
from pathlib import Path
import json
import struct
import sys
import hashlib

if len(sys.argv) < 2:
    raise SystemExit("Usage: python extract_kit.py <original-models-directory>")
BASE = Path(sys.argv[1])
OUT = Path(__file__).resolve().parent / "kit"
SOURCES = {
    'tang_school': 'MountainGate RegisterFrame RegisterBoard StaffRack BucketL AncestralHall AncestralRoof EastBelfry WestBelfry WestStandard EastStandard Infirmary InfirmaryRoof Kitchen KitchenRoof',
    'luoxia': 'MaplePavilion OldPine StoneLamp StonePagoda Tablet TempleWall',
    'pharmacy': 'Counter East North West',
    'trades': 'ForgeWest ForgeNorth SilkNorth FeastNorth',
    'qinghe': 'WestGate',
    'quarters': 'Awning0 Awning2 Banner Barge Cargo Festival Garden Handcart House0 House1 House2 House3 Lamp Parasol Remedies Stand0 Stand1 Stand2 Steamer Teahouse Wine Wall Parapet',
    'estate': 'EastAxle EastRotor EastTimeBell Incense1 PalaceLamp1 ProcessionLamp1 WestWindlass WestForge WestForgeRoof WestRange WestFletcher BannerMapleEast BannerMapleWest',
}
def padded(data, value=b"\0"):
    return data + value * (-len(data) % 4)

def export():
    doc = dict(asset={"version":"2.0","generator":"Tangmen valley | named component extraction"},
               scene=0, scenes=[dict(name="ValleyKit",nodes=[])], nodes=[], meshes=[], accessors=[],
               bufferViews=[], materials=[dict(name="Mineral",doubleSided=True,pbrMetallicRoughness={"metallicFactor":0,"roughnessFactor":.89})])
    buff = bytearray()
    log = []
    for source, names in SOURCES.items():
        data = (BASE / (source+".glb")).read_bytes()
        size = int.from_bytes(data[12:16], "little")
        src = json.loads(data[20:size+20])
        binary = memoryview(data)[size+28:]
        nodes = {i["name"]: i for i in src["nodes"]}
        log.append("## "+source+".glb\n\nSHA256 `"+hashlib.sha256(data).hexdigest()+"`\n")
        log.append("|子节点|顶点|三角面|\n|---|---:|---:|")
        def accessor(idx):
            a = dict(src["accessors"][idx])
            b = dict(src["bufferViews"][a["bufferView"]])
            offset = b.get("byteOffset",0)
            sub = binary[offset:offset+b["byteLength"]]
            b["byteOffset"] = len(buff)
            buff.extend(padded(bytes(sub)))
            a["bufferView"] = len(doc["bufferViews"])
            doc["bufferViews"].append(b)
            doc["accessors"].append(a)
            return len(doc["accessors"])-1
        for name in names.split():
            node = nodes[name]
            assert "children" not in node
            primitive, = src["meshes"][node["mesh"]]["primitives"]
            attrs = {k: accessor(v) for k,v in primitive["attributes"].items()}
            ia = accessor(primitive["indices"])
            assert "COLOR_0" in attrs
            mesh = {"name":name, "primitives":[dict(attributes=attrs,indices=ia,material=0)]}
            assert name not in [i["name"] for i in doc["nodes"]]
            doc["scenes"][0]["nodes"].append(len(doc["nodes"]))
            doc["nodes"].append({"name":name,"mesh":len(doc["meshes"])})
            doc["meshes"].append(mesh)
            log.append(f'|{name}|{doc["accessors"][attrs["POSITION"]]["count"]}|{doc["accessors"][ia]["count"]//3}|')
        log.append("")
    doc["buffers"] = [{"byteLength":len(buff)}]
    text = padded(json.dumps(doc,separators=(",",":")).encode(),b" ")
    head = struct.pack("<4s4I", b"glTF", 2, len(text)+len(buff)+28,len(text),0x4e4f534a)
    OUT.mkdir(parents=True,exist_ok=True)
    (OUT/"valley.glb").write_bytes(head + text + struct.pack("<II",len(buff),0x004e4942) + buff)
    print("Selected nodes",len(doc["nodes"]),"bytes",len(buff))
    desc = "# 原建模包选件清单\n\n按总控匹配的青溪初晓 main 版，源目录 `"+BASE.as_posix()+"`。仅复制下列静态节点的顶点、法线、顶点色与三角索引。旧场景平移、关卡、控制器、剧情均未导入。各图实例位置和缩放由本组装配表控制。\n\n"
    (OUT/"SOURCES.md").write_text(desc+"\n".join(log),encoding="utf-8")
if __name__ == "__main__":
    export()
