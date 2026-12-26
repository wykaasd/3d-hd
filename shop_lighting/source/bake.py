"""Bake local contact shadows for the seven interiors (Python, NumPy, SciPy, Pillow).

Run again after changing these specific Blender exports. No resources are read
at runtime except the generated PNGs. Model coordinates are in Godot metres.
"""
import json
import struct
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

DEST = Path(__file__).resolve().parents[1]
MODELS = DEST.parent / 'models'
ROOMS = {'pharmacy': ['Pharmacy'], 'trades': ['Feast', 'Forge', 'Silk'],
         'hospitality': ['Inn', 'Suite', 'Tea']}


def triangles(source):
    """Read positions and indices from static, untransformed Blender primitives."""
    with (MODELS / (source+'.glb')).open('rb') as stream:
        stream.seek(12)
        size, _ = struct.unpack('<II', stream.read(8))
        data = json.loads(stream.read(size))
        stream.read(8)
        payload = stream.read()

    def array(slot):
        info = data['accessors'][slot]
        view = data['bufferViews'][info['bufferView']]
        kind = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}[info['componentType']]
        amount = info['count'] * (3 if info['type'] == 'VEC3' else 1)
        offset = view.get('byteOffset', 0) + info.get('byteOffset', 0)
        return np.frombuffer(payload, dtype=kind, offset=offset, count=amount)

    result = {name: [] for name in ROOMS[source]}
    for mesh in data['meshes']:
        # The two front tables in the pharmacy disappear as the player enters.
        if source == 'pharmacy' and mesh['name'] == 'Front':
            continue
        room = next(k for k in ROOMS[source] if source == 'pharmacy' or mesh['name'].startswith(k))
        for piece in mesh['primitives']:
            v = array(piece['attributes']['POSITION']).reshape(-1, 3)
            ids = array(piece['indices']).reshape(-1, 3)
            faces = v[ids]
            result[room].append(faces[faces[:, :, 1].max(axis=1) > .08])
    return {room: np.vstack(chunks) for room, chunks in result.items()}


def shell(faces):
    """Surface splats with adaptive sample rates. World axes stored as Y, Z, X."""
    out = np.zeros((64, 108, 160), np.float32)
    faces = faces / .08 + np.array([80., 0., 54.], np.float32)
    counts = np.ceil(np.log2(np.maximum(2, np.ptp(faces, axis=1).max(axis=1)*1.8))).astype(int)
    for power in np.unique(counts):
        count = 2**power
        a, b = np.triu_indices(count+1)
        u, v = (a.astype(np.float32)/count)[:, None], 1-(b.astype(np.float32)/count)[:, None]
        block = faces[counts == power]
        for start in range(0, len(block), max(1, 350000//len(u))):
            batch = block[start:start+max(1, 350000//len(u))]
            p = batch[:, 0:1]
            pts = p + u*(batch[:, 1:2]-p) + v*(batch[:, 2:3]-p)
            x, y, z = np.floor(pts.reshape(-1, 3)).astype(np.int32).T
            out[y.clip(0, 63), z.clip(0, 107), x.clip(0, 159)] = 1
    return out


def bake(name, triangles_):
    vox = shell(triangles_)
    # Broad skylight blocking above shelves plus two scales of ambient occlusion.
    overhead = np.empty_like(vox)
    sky = np.zeros_like(vox[0])
    for i in reversed(range(64)):
        overhead[i] = sky
        sky = .91 * gaussian_filter(np.maximum(sky, vox[i]), 1.05)
    fine = gaussian_filter(vox, 1.24)
    broad = gaussian_filter(vox, 4.1)
    visibility = np.clip(1 - .4*overhead - .78*fine - .8*broad, .26, 1.)
    atlas = visibility.reshape(8, 8, 108, 160).transpose(0, 2, 1, 3).reshape(864, 1280)
    Image.fromarray(np.round(255*atlas).astype('uint8')).save(DEST/(name.lower()+'.png'))
    print('Baked', name, len(triangles_), flush=True)


def fibers():
    """Repeatable grain. Red = wood, green = stipple, blue = woven damask."""
    rng = np.random.default_rng(23071)
    width = 512
    v, u = np.mgrid[:width, :width] / width * (2*np.pi)

    def octave(x, y):
        p = gaussian_filter(rng.normal(size=u.shape), [y, x], mode='wrap')
        return p / p.std()

    # Knots, earlywood and latewood with different spatial frequencies.
    warp = v + .071*octave(37, 15) + .028*octave(36, 6) + .008*octave(18, 2)
    rings = np.sin(warp*23 + 2*np.sin(u*2.0+warp))
    timber = .53 + .083*rings-.17*np.maximum(rings, 0)**6
    timber += .086*octave(20, 1.2) + .074*octave(5, .55) + .045*octave(1, .65)
    mineral = .49 + .11*octave(17, 14) + .09*octave(5, 4) + .07*octave(2, 2) + .095*octave(1, 1)
    r = np.cos(u*6) + np.cos(v*6)
    flowers = np.cos(u*12)*np.cos(v*12) * np.cos(u*6) * np.cos(v*6)
    silk = .39 + .32*np.exp(-np.square((np.abs(r)-.27)/.10)) + .31*flowers
    silk += .12*np.sin(106*u)*np.sin(106*v)+.08*octave(.65, 2.5)
    data = np.stack([timber, mineral, silk], axis=-1)
    Image.fromarray((np.clip(data, 0., 1.)*255).astype('uint8')).save(DEST/'fibers.png')


if __name__ == '__main__':
    fibers()
    for model in ROOMS:
        for room_name, tri in triangles(model).items():
            bake(room_name, tri)
