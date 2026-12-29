"""Produce the West Market stall and street furniture set."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from bazaar import *

def main():
    reset('--gray' in sys.argv)
    data=json.loads((Here/'town/parcels.json').read_text(encoding='utf8'))
    seen=set()
    for row in data['stalls']:
        name=row['model']
        if name in seen:continue
        i=len(seen)
        g=Part(name,P(4.8*(i%4),0,4.08*(i//4)),folder='01 · 百铺街')
        stall(g,name[5:],i)
        seen.add(name)
    for i,kind in enumerate(['Teahouse','Wine','Steamer','Remedies','Cargo','Handcart','Awning0','Awning1','Awning2','Awning3']):
        g=Part(kind,P(4.131*(i%4),0,13.71+4.24*(i//4)),folder='02 · 檐下小物')
        props(g,kind)
    for i,(kind,draw) in enumerate([('Parasol',umbrella),('Lamp',streetlamp),('Banner',banner),('Wall',wall),('Garden',garden),('Festival',procession)]):
        draw(Part(kind,P(22+8*(i%2),0,(i//2)*6.719),folder='03 · 街灯花木'))
    publish('yunxiu_fair',P(4.63,.91,.448),14.31,.52,.19)
if __name__=='__main__':main()
