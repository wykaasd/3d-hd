"""Rebuild the coarse sight-line masks after editing town/village scenery."""
import json
import struct
import zlib
from pathlib import Path

import numpy as np

SETS = Path(__file__).resolve().parents[2] / "diorama" / "sets"


def bake(name, mask, indoor=False):
    depth, width = mask.shape[:2]
    with (SETS / (name + ".meshbin")).open("rb") as stream:
        def size():
            return struct.unpack("<I", stream.read(4))[0]

        parts = json.loads(stream.read(size()))["parts"]
        for group, kind, vertices, indices in parts:
            raw = size()
            buf = stream.read(size())
            if kind in ("grass", "water", "glow") or group.startswith(("hide_lid", "hide_skiff")):
                continue
            if indoor and group in ("portico", "neighbours"):
                continue
            data = zlib.decompress(buf)
            assert len(data) == raw
            points = np.frombuffer(data, "<f4", vertices * 3).reshape(-1, 3) / .16
            if indoor:
                points[:, (0, 2)] += (width // 2, depth // 2)
            faces = np.frombuffer(data, "<i4", indices, vertices * 40).reshape(-1, 3)
            triangles = points[faces]
            triangles = triangles[triangles[:, :, 1].max(1) >= 1.]
            if not len(triangles):
                continue
            # Sample the surfaces, leaving open doorways and clear air under
            # tree crowns intact. Four map units fit in each cell.
            lengths = np.ptp(triangles, axis=1).max(1)
            for count in (1, 2, 4, 8, 16, 32, 64):
                chosen = triangles[(lengths <= (count if count < 64 else np.inf))
                                   & (lengths > (count / 2 if count > 1 else -1))]
                if not len(chosen):
                    continue
                v, u = np.tril_indices(count + 1)
                weights = np.stack((count - v, v - u, u), axis=1).astype(np.float32) / count
                for chunk in np.array_split(chosen, 1 + len(chosen) * len(weights) // 500000):
                    x, y, z = np.floor(weights @ chunk).reshape(-1, 3).astype(np.int32).T
                    valid = (x >= 0) & (z >= 0) & (x < width) & (z < depth) & (y >= 1) & (y < 64)
                    mask[z[valid], x[valid], y[valid]] = 1


def write(zone, mask):
    packed = np.packbits(mask, axis=2, bitorder="little")
    output = SETS / f"dialogue{zone}.bin"
    output.write_bytes(zlib.compress(packed.tobytes(), 7))
    print(output.name, output.stat().st_size)


if __name__ == "__main__":
    rooms = np.zeros((46 * 80, 96, 64), np.uint8)
    for i in range(46):
        bake(f"rooms/unit{i:02d}", rooms[i * 80:(i + 1) * 80], True)
    write(0, rooms)
    for index, name in enumerate(("village", "town"), 1):
        outdoor = np.zeros((544, 768, 64), np.uint8)
        bake(name, outdoor)
        write(index, outdoor)
