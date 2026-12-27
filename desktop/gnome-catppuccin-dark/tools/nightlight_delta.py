"""Estimate how GNOME Night Light changes colour differences (CIEDE2000) for theme colour pairs.

Night Light scales the display gamma ramp by a blackbody RGB factor. The factor is approximated
from the Planckian locus (Kim et al. cubic fit), converted to sRGB and normalised to 6500 K.
Optionally writes a simulated Night Light copy of a screenshot (original on top, simulated below).

    python3 nightlight_delta.py                          # table for 4500 K and 5000 K
    python3 nightlight_delta.py --temps 4000 5500        # other temperatures
    python3 nightlight_delta.py --image in.png out.png --image-temp 5000
"""
import argparse
import math


def planck_xy(t):
    if t >= 4000:
        x = -3.0258469e9 / t**3 + 2.1070379e6 / t**2 + 0.2226347e3 / t + 0.240390
    else:
        x = -0.2661239e9 / t**3 - 0.2343589e6 / t**2 + 0.8776956e3 / t + 0.179910
    if t < 2222:
        y = -1.1063814 * x**3 - 1.34811020 * x**2 + 2.18555832 * x - 0.20219683
    elif t < 4000:
        y = -0.9549476 * x**3 - 1.37418593 * x**2 + 2.09137015 * x - 0.16748867
    else:
        y = 3.0817580 * x**3 - 5.87338670 * x**2 + 3.75112997 * x - 0.37001483
    return x, y


def xy_to_lin_rgb(x, y):
    X, Y, Z = x / y, 1.0, (1 - x - y) / y
    r = 3.2406 * X - 1.5372 * Y - 0.4986 * Z
    g = -0.9689 * X + 1.8758 * Y + 0.0415 * Z
    b = 0.0557 * X - 0.2040 * Y + 1.0570 * Z
    return r, g, b


def encode(c):
    c = max(c, 0.0)
    return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055


def factors(t):
    ref = [encode(v) for v in xy_to_lin_rgb(*planck_xy(6500))]
    cur = [encode(v) for v in xy_to_lin_rgb(*planck_xy(t))]
    f = [c / r for c, r in zip(cur, ref)]
    m = max(f)
    return [v / m for v in f]


def hex2rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def to_lab(rgb):
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    X = (0.4124 * lin[0] + 0.3576 * lin[1] + 0.1805 * lin[2]) / 0.95047
    Y = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
    Z = (0.0193 * lin[0] + 0.1192 * lin[1] + 0.9505 * lin[2]) / 1.08883

    def f(v):
        return v ** (1 / 3) if v > 216 / 24389 else (24389 / 27 * v + 16) / 116
    fx, fy, fz = f(X), f(Y), f(Z)
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


def de2000(lab1, lab2):
    L1, a1, b1 = lab1
    L2, a2, b2 = lab2
    C1, C2 = math.hypot(a1, b1), math.hypot(a2, b2)
    Cb = (C1 + C2) / 2
    G = 0.5 * (1 - math.sqrt(Cb**7 / (Cb**7 + 25**7)))
    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = math.hypot(a1p, b1), math.hypot(a2p, b2)
    h1p = math.degrees(math.atan2(b1, a1p)) % 360
    h2p = math.degrees(math.atan2(b2, a2p)) % 360
    dLp, dCp = L2 - L1, C2p - C1p
    dhp = 0 if C1p * C2p == 0 else (h2p - h1p if abs(h2p - h1p) <= 180 else h2p - h1p - 360 * math.copysign(1, h2p - h1p))
    dHp = 2 * math.sqrt(C1p * C2p) * math.sin(math.radians(dhp / 2))
    Lbp, Cbp = (L1 + L2) / 2, (C1p + C2p) / 2
    if C1p * C2p == 0:
        hbp = h1p + h2p
    elif abs(h1p - h2p) <= 180:
        hbp = (h1p + h2p) / 2
    else:
        hbp = (h1p + h2p + 360) / 2 if h1p + h2p < 360 else (h1p + h2p - 360) / 2
    T = (1 - 0.17 * math.cos(math.radians(hbp - 30)) + 0.24 * math.cos(math.radians(2 * hbp))
         + 0.32 * math.cos(math.radians(3 * hbp + 6)) - 0.20 * math.cos(math.radians(4 * hbp - 63)))
    dtheta = 30 * math.exp(-(((hbp - 275) / 25) ** 2))
    Rc = 2 * math.sqrt(Cbp**7 / (Cbp**7 + 25**7))
    Sl = 1 + 0.015 * (Lbp - 50) ** 2 / math.sqrt(20 + (Lbp - 50) ** 2)
    Sc, Sh = 1 + 0.045 * Cbp, 1 + 0.015 * Cbp * T
    Rt = -math.sin(math.radians(2 * dtheta)) * Rc
    return math.sqrt((dLp / Sl) ** 2 + (dCp / Sc) ** 2 + (dHp / Sh) ** 2 + Rt * (dCp / Sc) * (dHp / Sh))


def de(h1, h2, f=(1, 1, 1)):
    c1 = [v * k for v, k in zip(hex2rgb(h1), f)]
    c2 = [v * k for v, k in zip(hex2rgb(h2), f)]
    return de2000(to_lab(c1), to_lab(c2))


PAIRS = {
    "Frappé (đang dùng)": [
        ("nền cửa sổ / sidebar", "#292c3c", "#24273a"),
        ("nền cửa sổ / thẻ, ô nhập", "#292c3c", "#303446"),
        ("xanh nhấn / chữ", "#8caaee", "#c6d0f5"),
        ("xanh / tím", "#8caaee", "#ca9ee6"),
        ("xanh / xanh ngọc", "#8caaee", "#81c8be"),
        ("đỏ / cam", "#e78284", "#ef9f76"),
        ("đỏ / hồng", "#e78284", "#f4b8e4"),
        ("xanh lá / vàng", "#a6d189", "#e5c890"),
    ],
    "Mocha (đối chiếu)": [
        ("nền cửa sổ / sidebar", "#1e1e2e", "#181825"),
        ("nền cửa sổ / thẻ, ô nhập", "#1e1e2e", "#313244"),
        ("xanh nhấn / chữ", "#89b4fa", "#cdd6f4"),
        ("xanh / tím", "#89b4fa", "#cba6f7"),
        ("xanh / xanh ngọc", "#89b4fa", "#94e2d5"),
        ("đỏ / cam", "#f38ba8", "#fab387"),
        ("đỏ / hồng", "#f38ba8", "#f5c2e7"),
        ("xanh lá / vàng", "#a6e3a1", "#f9e2af"),
    ],
}

def chroma(h, f=(1, 1, 1)):
    _, a, b = to_lab([v * k for v, k in zip(hex2rgb(h), f)])
    return math.hypot(a, b)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--temps", type=int, nargs="+", default=[4500, 5000], help="Night Light temperatures in K")
    ap.add_argument("--image", nargs=2, metavar=("IN", "OUT"), help="write a simulated Night Light copy")
    ap.add_argument("--image-temp", type=int, default=5000, help="temperature used for --image")
    args = ap.parse_args()
    temps = args.temps
    for t in temps:
        print(f"{t}K factor R,G,B =", [round(v, 3) for v in factors(t)])
    head = " | ".join(f"{t}K" for t in temps)
    for name, pairs in PAIRS.items():
        print(f"\n{name}: ΔE2000  tắt NL | {head}")
        for label, a, b in pairs:
            base = de(a, b)
            cells = " | ".join(f"{v:5.1f} ({v / base - 1:+.0%})" for v in (de(a, b, factors(t)) for t in temps))
            print(f"  {label:26s} {base:5.1f} | {cells}")
    print("\nĐộ đậm (chroma) màu xanh nhấn: tắt NL | " + head)
    for name, acc in (("Frappé #8caaee", "#8caaee"), ("Mocha  #89b4fa", "#89b4fa")):
        print(f"  {name}  {chroma(acc):5.1f} | " + " | ".join(f"{chroma(acc, factors(t)):5.1f}" for t in temps))
    if args.image:
        from PIL import Image
        src, dst = args.image
        im = Image.open(src).convert("RGB")
        f = factors(args.image_temp)
        r, g, b = im.split()
        out = Image.merge("RGB", [ch.point(lambda v, k=k: round(v * k)) for ch, k in zip((r, g, b), f)])
        both = Image.new("RGB", (im.width, im.height * 2 + 16), "#000000")
        both.paste(im, (0, 0))
        both.paste(out, (0, im.height + 16))
        both.save(dst)
        print("\nsaved", dst)
