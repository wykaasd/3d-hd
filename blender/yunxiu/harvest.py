"""Bake the autumn road without mutating a single gameplay outline."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from timber import *
from crosswinds import watchtower
from watergarden import wetland
from belvedere import wangshan
from turnpike import roadside

def approaches(world):
    g=Part('Path_Banks',folder='01 · 秋收路')
    f=world['floors'][0]
    g.face([P(x,0,z)for x,z in [(f['x'],-16.),(f['x'],16.),(89.0,16.),(89.0,-16.)]],'Grass','b7b574',Y,X)
    g=Part('Path_Rises',folder='01 · 秋收路')
    for i in [1,2,3,7,8,9,10,11,16,17,18]:
        footpath(g,world['floors'][i],i in (10,11,16,18))
    for x,z,z1 in [(24.81,-4.95,-.82),(26.84,-4.52,-1.73),(45.35,-4.81,-1.56),(47.55,-3.71,-.47),(65.44,7.4,10.75),(67.83,7.02,11.32)]:
        guard(g,P(x,.157,z),P(x,.157,z1),2)
def main():
    reset('--gray' in sys.argv)
    world=json.loads((Root/'trails/world.json').read_text(encoding='utf8'))
    approaches(world)
    watchtower(world)
    wetland(world)
    wangshan(world)
    roadside(world)
    publish('yunxiu_harvest',P(35.28,2.423,-7.14),13.76,.262,-.196)
if __name__=='__main__':main()
