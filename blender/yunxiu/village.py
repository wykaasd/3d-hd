"""Build the editable Qingxi village from the surveyed anchors."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from joinery import *
from home import cottage,hearth
from neighbours import neighbor,sheaves
from shore import shores,hem,roadside
from creek import moon_bridge,water_mill,landing,well,washing

def banks(world):
    for name,x0,x1 in [('West',-19.2,.25),('East',6.75,19.2)]:
        g=Part('Bank_'+name,folder='00 · 溪岸')
        # Natural bank lies to either side of the anchored water edges.
        g.face([P(x,0,z)for x,z in ((x0,-14.4),(x0,14.4),(x1,14.4),(x1,-14.4))],'Grass','b9bb80',Y,X)
        seam=x1 if name=='West' else x0
        g.face([P(seam,0,-14.4),P(seam,0,14.4),P(seam,-1.21,14.4),P(seam,-1.21,-14.4)],'Earth','88735b',X if name=='West' else -X,Z)
    for f in world['floors']:
        if f['name']=='汲水台':landing(f)
def main():
    reset('--gray' in sys.argv)
    data=json.loads((Here/'village/anchors.json').read_text(encoding='utf8'))
    world=json.loads((Here/'village/world.json').read_text(encoding='utf8'))
    banks(world)
    cottage(data);hearth()
    moon_bridge();water_mill(data);well(data);washing(data)
    for row in data['houses']:neighbor(row)
    sheaves(data);shores();hem();roadside()
    publish('yunxiu_village',P(-3.29466,.86,.826805))
if __name__=='__main__':main()
