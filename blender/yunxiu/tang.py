from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from chimes import *
reset('--gray' in sys.argv)
recover('tang_school','Forecourt',("AncestralHall","AncestralRoof"),furniture)
publish("yunxiu_tang",P(0,2.42,5),23.,.282)
