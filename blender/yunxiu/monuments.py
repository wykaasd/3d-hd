"""Library of measured gates, Wenxian and the Qinghe river craft."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from wenxian import *
from punted import BOATS,barge

def main():
    reset('--gray' in sys.argv)
    for i,row in enumerate(PORTALS):
        gate(Part(row[0],P(13*(i%2),0,11*(i//2)),folder='01 · 四坊'),i)
    tower(Part('SevenStoreys',P(32,0,2),folder='02 · 问仙塔'))
    for i,name in enumerate(BOATS):
        barge(Part(name,P(i*11,0,23),folder='03 · 河上'),i)
    publish('yunxiu_monuments',P(1.093,2.626,.131),19.537,.34,-.381)
if __name__=='__main__':main()
