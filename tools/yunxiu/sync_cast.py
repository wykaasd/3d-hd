"""Copy accepted sprites, byte for byte. No modification of the artist's folder."""
from pathlib import Path
from hashlib import sha256
import json
import shutil
import struct
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path(sys.argv[1]).resolve() if len(sys.argv)>1 else ROOT.parent/'仙侠百人_八向行走'/'godot_export'
DEST = ROOT/'yunxiu/cast'
ROWS = 'S SE E NE N NW W SW'.split()

def accepted(path, key):
    info = json.loads(path.read_text(encoding='utf-8-sig'))
    qc = info['qc']
    assert info['id'] == key and info['output'] == key+'_walk_iso8.png'
    assert info['cellSize'] == [64,64] and info['sheetSize'] == [512,512] and info['cols']==8
    assert info['rows']==ROWS and info['footAnchor']==[32,58] and info['idleColumn']==2
    assert qc['pass'] and not qc['totalEmptyFrames'] and not qc['totalClipFrames']
    assert not qc['floatingFootRows'] and qc['footY']==58 and qc.get('pinkPixels',0)==0
    assert len(qc['perRow'])==8
    for r,d in zip(qc['perRow'], ROWS):
        assert r['dir']==d and r['frames']==8 and r['y1PerFrame']==[58]*8
        assert 42 <= r['minH'] <= r['maxH'] <= 60
    data = path.with_name(info['output']).read_bytes()
    assert data.startswith(b'\x89PNG\r\n\x1a\n') and struct.unpack('>2I',data[16:24])==(512,512)
    assert data[25]==6 and data[-8:-4]==b'IEND'
    return info,sha256(data).hexdigest()

def main():
    if not SOURCE.is_dir():
        raise FileNotFoundError(SOURCE)
    DEST.mkdir(exist_ok=True, parents=True)
    found = {}
    skipped = []
    manifest=json.loads((SOURCE.parent/'iso8_ready.json').read_text(encoding='utf-8-sig'))
    roster=json.loads((ROOT/'people/roster.json').read_text(encoding='utf-8'))
    actors={p['code']:p for p in roster.values()}
    for row in manifest['assets']:
        key=row['id']
        if not re.fullmatch(r'[XQ]X[0-9]{3}',key):continue
        if row['metadata']!=key+'_walk_iso8.meta.json' or row['image']!=key+'_walk_iso8.png':
            skipped.append(key)
            continue
        file=SOURCE/row['metadata']
        try:
            info,digest = accepted(file,key)
            assert digest==row['sha256']
            if key.startswith('QX'):
                code=info['gameCode']
                assert row['gameCode']==code and abs(actors[code]['height']-info['height'])<.001

        except (KeyError, AssertionError, OSError, ValueError, struct.error):
            skipped.append(key)
            continue
        for item in (file,file.with_name(info['output'])):
            target = DEST/item.name
            if not target.exists() or item.read_bytes()!=target.read_bytes():
                shutil.copyfile(item,target)
        assert sha256((DEST/info['output']).read_bytes()).hexdigest()==digest
        found[key] = {k:row[k] for k in ('name','image','metadata','sha256','gameCode','height') if k in row}
    assert 'XX001' in found and 'XX002' in found
    (DEST/'index.json').write_bytes((json.dumps(found, ensure_ascii=False, indent=2)+'\n').encode())
    print(len(found),'approved;', 'latest',list(found)[-1],'; skipped:',skipped)

if __name__ == '__main__':
    main()
