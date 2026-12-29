"""Build a reusable Godot storefront library in Blender. Local +Z faces the lane."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shopfronts import *

def main():
    reset('--gray' in sys.argv)
    data=json.loads((Here/'town/parcels.json').read_text(encoding='utf8'))
    seen=set()
    for row in data['houses']:
        code=row['model']
        if code in seen:continue
        n=len(seen)
        shop(row,data['widths'][row['style']],P(13*(n%6),0,11*(n//6)))
        seen.add(code)
    publish('yunxiu_streets',P(13,2.946,1.63),20.9,.486,-.135)
if __name__=='__main__':main()
