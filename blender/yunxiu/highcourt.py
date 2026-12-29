from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from chimes import *
reset('--gray' in sys.argv)
recover('estate','Terrace',("Ascension","UpperStair"),furniture)
publish("yunxiu_highcourt",P(164,45,-186),28.,.287)
