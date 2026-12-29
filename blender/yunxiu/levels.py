"""Read the same half-metre grid as the main camera and player."""
from pathlib import Path
from array import array
from math import floor
import json,sys

Folder=Path(__file__).resolve().parent/'ridge'
Data=json.loads((Folder/'survey.json').read_text(encoding='utf8'))
WIDTH,DEPTH,scale=Data['width'],Data['depth'],Data['density']
PLOTS={}
with (Folder/'levels.f32').open('rb') as stream:
    for label in Data['profiles']:
        field=array('f')
        field.fromfile(stream,WIDTH*DEPTH)
        if sys.byteorder!='little':field.byteswap()
        PLOTS[label]=field

def sample(x,z,what='ground'):
    field=PLOTS[what]
    x=max(0,min(WIDTH-1.001,(x-Data['x'])*scale))
    z=max(0,min(DEPTH-1.001,(z-Data['z'])*scale))
    i=floor(z)*WIDTH+floor(x)
    tx=x%1;tz=z%1
    return (field[i]*(1.-tx)+field[i+1]*tx)*(1.-tz)+(field[i+WIDTH]*(1.-tx)+field[i+WIDTH+1]*tx)*tz

def road(x,z):return sample(x,z,'road_y')
def margin(x,z):return min(sample(x,z,'distance'),sample(x,z,'reservations'))
