import math
import os
import struct
import zlib

SIZE = 192

def write_png(path, pixels):
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)
        row_start = y * SIZE * 4
        raw.extend(pixels[row_start : row_start + SIZE * 4])
    compressed = zlib.compress(bytes(raw), 6)

    def chunk(tag, data):
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)

def blend(dst, src):
    sa = src[3] / 255.0
    if sa <= 0:
        return dst
    da = dst[3] / 255.0
    oa = sa + da * (1.0 - sa)
    if oa <= 0:
        return (0, 0, 0, 0)
    r = int((src[0] * sa + dst[0] * da * (1.0 - sa)) / oa)
    g = int((src[1] * sa + dst[1] * da * (1.0 - sa)) / oa)
    b = int((src[2] * sa + dst[2] * da * (1.0 - sa)) / oa)
    return (r, g, b, int(oa * 255))

def render_icon(bg1, bg2, shapes):
    buf = bytearray(SIZE * SIZE * 4)
    cx, cy = SIZE / 2.0, SIZE / 2.0
    rad = SIZE * 0.44
    for y in range(SIZE):
        t = y / (SIZE - 1)
        br = int(bg1[0] * (1 - t) + bg2[0] * t)
        bg = int(bg1[1] * (1 - t) + bg2[1] * t)
        bb = int(bg1[2] * (1 - t) + bg2[2] * t)
        for x in range(SIZE):
            dx = abs(x - cx) - (rad - 26)
            dy = abs(y - cy) - (rad - 26)
            dist = math.hypot(max(dx, 0), max(dy, 0)) + min(max(dx, dy), 0) - 26
            alpha = max(0.0, min(1.0, 0.5 - dist))
            col = (br, bg, bb, int(alpha * 255))
            if alpha > 0:
                for kind, params, color in shapes:
                    a = 0.0
                    if kind == "circle":
                        sx, sy, sr = params
                        d = math.hypot(x - sx, y - sy) - sr
                        a = max(0.0, min(1.0, 0.5 - d))
                    elif kind == "rect":
                        rx, ry, rw, rh, rr = params
                        qx = abs(x - rx) - (rw / 2.0 - rr)
                        qy = abs(y - ry) - (rh / 2.0 - rr)
                        d = math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - rr
                        a = max(0.0, min(1.0, 0.5 - d))
                    elif kind == "tri":
                        (x1, y1), (x2, y2), (x3, y3) = params
                        d1 = (x - x2) * (y1 - y2) - (x1 - x2) * (y - y2)
                        d2 = (x - x3) * (y2 - y3) - (x2 - x3) * (y - y3)
                        d3 = (x - x1) * (y3 - y1) - (x3 - x1) * (y - y1)
                        inside = (d1 >= 0 and d2 >= 0 and d3 >= 0) or (d1 <= 0 and d2 <= 0 and d3 <= 0)
                        a = 1.0 if inside else 0.0
                    if a > 0:
                        col = blend(col, (color[0], color[1], color[2], int(color[3] * a)))
            idx = (y * SIZE + x) * 4
            buf[idx : idx + 4] = bytes(col)
    return buf

ASSETS = {
    "prod_tostada_tomate.png": ((58, 36, 24), (32, 20, 14), [
        ("rect", (96, 102, 112, 92, 18), (217, 155, 82, 255)),
        ("rect", (96, 102, 96, 76, 14), (245, 214, 163, 255)),
        ("rect", (96, 102, 82, 62, 12), (224, 62, 45, 255)),
        ("circle", (82, 90, 8), (118, 184, 67, 255)),
        ("circle", (112, 112, 6), (255, 213, 79, 255)),
    ]),
    "prod_tostada_mixta.png": ((58, 36, 24), (32, 20, 14), [
        ("rect", (96, 102, 112, 92, 18), (217, 155, 82, 255)),
        ("rect", (96, 102, 94, 74, 14), (255, 202, 64, 255)),
        ("rect", (96, 102, 78, 56, 12), (235, 134, 148, 255)),
    ]),
    "prod_tostada_aguacate.png": ((30, 56, 38), (18, 34, 24), [
        ("rect", (96, 102, 112, 92, 18), (217, 155, 82, 255)),
        ("rect", (96, 102, 92, 72, 14), (132, 204, 88, 255)),
        ("circle", (84, 96, 12), (255, 255, 255, 240)),
        ("circle", (110, 108, 11), (255, 255, 255, 240)),
    ]),
    "prod_bocadillo_jamon.png": ((64, 38, 22), (35, 20, 12), [
        ("rect", (96, 98, 128, 56, 26), (224, 164, 88, 255)),
        ("rect", (96, 98, 118, 18, 8), (214, 72, 82, 255)),
        ("rect", (96, 86, 122, 20, 10), (242, 194, 122, 255)),
    ]),
    "prod_bocadillo_tortilla.png": ((64, 48, 20), (35, 26, 12), [
        ("rect", (96, 98, 128, 56, 26), (224, 164, 88, 255)),
        ("rect", (96, 98, 116, 22, 10), (255, 210, 63, 255)),
        ("rect", (96, 85, 122, 18, 9), (242, 194, 122, 255)),
    ]),
    "prod_bocadillo_pollo.png": ((52, 44, 24), (28, 24, 14), [
        ("rect", (96, 98, 128, 56, 26), (224, 164, 88, 255)),
        ("rect", (96, 94, 120, 10, 5), (112, 196, 84, 255)),
        ("rect", (96, 103, 114, 14, 7), (245, 225, 185, 255)),
    ]),
    "prod_pizza_margarita.png": ((68, 28, 24), (36, 14, 14), [
        ("tri", ((96, 42), (44, 144), (148, 144)), (235, 174, 82, 255)),
        ("tri", ((96, 54), (54, 136), (138, 136)), (255, 212, 74, 255)),
        ("circle", (96, 92, 9), (224, 58, 48, 255)),
        ("circle", (82, 118, 8), (224, 58, 48, 255)),
        ("circle", (112, 118, 8), (98, 184, 72, 255)),
    ]),
    "prod_pizza_barbacoa.png": ((62, 26, 22), (34, 14, 12), [
        ("tri", ((96, 42), (44, 144), (148, 144)), (235, 174, 82, 255)),
        ("tri", ((96, 54), (54, 136), (138, 136)), (245, 188, 66, 255)),
        ("circle", (96, 90, 10), (122, 54, 38, 255)),
        ("circle", (80, 120, 9), (122, 54, 38, 255)),
        ("circle", (112, 120, 9), (122, 54, 38, 255)),
    ]),
    "prod_pizza_4quesos.png": ((64, 52, 22), (34, 28, 12), [
        ("tri", ((96, 42), (44, 144), (148, 144)), (235, 174, 82, 255)),
        ("tri", ((96, 54), (54, 136), (138, 136)), (255, 232, 125, 255)),
        ("circle", (96, 94, 8), (94, 138, 158, 255)),
        ("circle", (84, 120, 7), (255, 250, 224, 255)),
        ("circle", (110, 118, 7), (94, 138, 158, 255)),
    ]),
    "prod_bebida_agua.png": ((22, 48, 74), (12, 26, 44), [
        ("rect", (96, 104, 48, 92, 14), (130, 212, 255, 235)),
        ("rect", (96, 52, 24, 16, 5), (56, 152, 236, 255)),
        ("rect", (96, 104, 48, 26, 4), (41, 128, 218, 255)),
    ]),
    "prod_bebida_zumo.png": ((74, 44, 16), (42, 24, 10), [
        ("rect", (96, 104, 56, 82, 12), (255, 255, 255, 90)),
        ("rect", (96, 112, 48, 62, 10), (255, 168, 38, 255)),
        ("circle", (118, 66, 16), (255, 145, 24, 255)),
    ]),
    "prod_bebida_refresco.png": ((68, 22, 28), (38, 12, 16), [
        ("rect", (96, 102, 54, 88, 14), (229, 57, 53, 255)),
        ("rect", (96, 102, 54, 22, 2), (255, 255, 255, 230)),
        ("rect", (96, 56, 44, 8, 4), (207, 216, 220, 255)),
    ]),
    "prod_desayuno_cafe.png": ((54, 36, 26), (30, 20, 14), [
        ("rect", (94, 106, 66, 62, 16), (245, 245, 245, 255)),
        ("rect", (94, 84, 56, 14, 7), (141, 91, 56, 255)),
        ("rect", (96, 142, 92, 10, 5), (210, 215, 222, 255)),
    ]),
    "prod_desayuno_croissant.png": ((66, 42, 20), (36, 22, 12), [
        ("circle", (96, 100, 38), (235, 164, 68, 255)),
        ("circle", (96, 118, 24), (36, 22, 12, 255)),
        ("circle", (96, 90, 22), (248, 194, 104, 255)),
    ]),
    "prod_desayuno_combo.png": ((46, 38, 64), (24, 20, 36), [
        ("rect", (72, 108, 46, 48, 12), (245, 245, 245, 255)),
        ("rect", (72, 90, 38, 10, 5), (141, 91, 56, 255)),
        ("rect", (122, 102, 46, 60, 10), (255, 174, 48, 255)),
    ]),
}

os.makedirs("lib/miscellaneous/assets", exist_ok=True)
for filename, (c1, c2, shapes) in ASSETS.items():
    write_png(os.path.join("lib/miscellaneous/assets", filename), render_icon(c1, c2, shapes))
print(f"Generate {len(ASSETS)} immagini PNG in assets/")