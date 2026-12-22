"""Reads the positions, texture coordinates and triangles of the first mesh in a .glb file."""
import json, struct
import numpy as np

KINDS = {5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

def read(path):
    data = open(path, "rb").read()
    n = struct.unpack_from("<I", data, 12)[0]
    head = json.loads(data[20:20 + n])
    body = data[20 + n + 8:]
    def accessor(i):
        a = head["accessors"][i]
        v = head["bufferViews"][a["bufferView"]]
        k, w = KINDS[a["componentType"]], WIDTH[a["type"]]
        at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = v.get("byteStride", 0) or np.dtype(k).itemsize * w
        rows = np.ndarray((a["count"], w), k, body, at, (stride, np.dtype(k).itemsize))
        return rows.astype(np.float64 if k == np.float32 else np.int64)
    p = head["meshes"][0]["primitives"][0]
    return accessor(p["attributes"]["POSITION"]), accessor(p["attributes"]["TEXCOORD_0"]), accessor(p["indices"]).reshape(-1, 3)
