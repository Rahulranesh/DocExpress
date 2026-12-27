#!/usr/bin/env python3
"""Generate two 30s Instagram Reels (1080x1920, 30fps) for Docxpress.

Usage:
  python3 make_reels.py            # render both reels
  python3 make_reels.py preview    # contact sheets of key frames only
"""
import math, os, subprocess, sys, wave
from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import signal

W, H, FPS, DUR = 1080, 1920, 30, 30.0
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SHOTS = os.path.join(ROOT, "app_store_screenshots_6.5")
ICON = os.path.join(ROOT, "flutter_app/assets/icons/app_icon.png")
AVENIR = "/System/Library/Fonts/Avenir Next.ttc"
WEIGHTS = {"bold": 0, "demi": 2, "medium": 5, "regular": 7, "heavy": 8}

BLUE, RED, GREEN, ORANGE = "#2F5BFF", "#EF4444", "#22C55E", "#F59E0B"
PURPLE, CYAN, YELLOW = "#8B5CF6", "#06B6D4", "#FFD43B"


# ---------------------------------------------------------------- helpers
@lru_cache(None)
def F(size, w="heavy"):
    return ImageFont.truetype(AVENIR, size, index=WEIGHTS[w])


def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def prog(t, a, b):
    return clamp((t - a) / (b - a))


def eo(x):
    x = clamp(x)
    return 1 - (1 - x) ** 3


def eback(x):
    x = clamp(x)
    c1 = 1.9
    return 1 + (c1 + 1) * (x - 1) ** 3 + c1 * (x - 1) ** 2


def rgba(h, a=255):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


@lru_cache(None)
def gradient(c1, c2, glow=None):
    y = np.linspace(0, 1, H)[:, None, None]
    a, b = np.array(rgba(c1)[:3], float), np.array(rgba(c2)[:3], float)
    img = np.broadcast_to(a * (1 - y) + b * y, (H, W, 3)).copy()
    if glow:
        gx, gy, gr, gc, ga = glow
        yy, xx = np.mgrid[0:H, 0:W]
        m = np.clip(1 - np.sqrt((xx - gx) ** 2 + (yy - gy) ** 2) / gr, 0, 1) ** 2 * ga
        img = img * (1 - m[..., None]) + np.array(rgba(gc)[:3], float) * m[..., None]
    return Image.fromarray(img.astype(np.uint8)).convert("RGBA")


def bg(c1, c2, glow=None):
    return gradient(c1, c2, glow).copy()


@lru_cache(None)
def text_layer(txt, size, w="heavy", color="#FFFFFF", shadow=True):
    f = F(size, w)
    bb = f.getbbox(txt)
    pad = 40
    im = Image.new("RGBA", (bb[2] - bb[0] + pad * 2, bb[3] - bb[1] + pad * 2), (0, 0, 0, 0))
    org = (pad - bb[0], pad - bb[1])
    if shadow:
        sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
        ImageDraw.Draw(sh).text((org[0], org[1] + 8), txt, font=f, fill=(0, 0, 0, 140))
        im = Image.alpha_composite(im, sh.filter(ImageFilter.GaussianBlur(10)))
    ImageDraw.Draw(im).text(org, txt, font=f, fill=rgba(color))
    return im


@lru_cache(None)
def pill(txt, size, bgc, fg, w="heavy", padx=44, pady=24):
    f = F(size, w)
    bb = f.getbbox(txt)
    pw, ph = bb[2] - bb[0] + padx * 2, bb[3] - bb[1] + pady * 2
    im = Image.new("RGBA", (pw + 40, ph + 40), (0, 0, 0, 0))
    sh = Image.new("L", im.size, 0)
    ImageDraw.Draw(sh).rounded_rectangle((20, 26, 20 + pw, 26 + ph), ph // 2, fill=110)
    shadow = Image.new("RGBA", im.size, (0, 0, 0, 255))
    shadow.putalpha(sh.filter(ImageFilter.GaussianBlur(8)))
    im = Image.alpha_composite(im, shadow)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((20, 20, 20 + pw, 20 + ph), ph // 2, fill=rgba(bgc))
    d.text((20 + padx - bb[0], 20 + pady - bb[1]), txt, font=f, fill=rgba(fg))
    return im


def place(c, layer, cx, cy, s=1.0, a=1.0, rot=0.0, maxw=None):
    if maxw and layer.width * s > maxw:
        s = maxw / layer.width
    if a <= 0.01 or s <= 0.01:
        return
    L = layer
    if abs(s - 1) > 0.004:
        L = L.resize((max(1, int(L.width * s)), max(1, int(L.height * s))), Image.BILINEAR)
    if rot:
        L = L.rotate(rot, resample=Image.BILINEAR, expand=True)
    if a < 0.999:
        L = L.copy()
        L.putalpha(L.getchannel("A").point(lambda v: int(v * a)))
    x, y = int(cx - L.width / 2), int(cy - L.height / 2)
    x0, y0 = max(0, -x), max(0, -y)
    x1, y1 = min(L.width, W - x), min(L.height, H - y)
    if x1 <= x0 or y1 <= y0:
        return
    if (x0, y0, x1, y1) != (0, 0, L.width, L.height):
        L = L.crop((x0, y0, x1, y1))
    c.alpha_composite(L, (x + x0, y + y0))


@lru_cache(None)
def card(n, width=860, radius=52):
    """Content band of an App Store screenshot as a rounded, shadowed card."""
    im = Image.open(os.path.join(SHOTS, f"ios_6.5_screenshot_{n}.png")).convert("RGBA")
    im = im.crop((0, 700, 1242, 1990))
    h = int(im.height * width / im.width)
    im = im.resize((width, h), Image.LANCZOS)
    m = Image.new("L", im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, width - 1, h - 1), radius, fill=255)
    im.putalpha(m)
    pad = 60
    out = Image.new("RGBA", (width + pad * 2, h + pad * 2), (0, 0, 0, 0))
    sh = Image.new("L", out.size, 0)
    ImageDraw.Draw(sh).rounded_rectangle((pad, pad + 24, pad + width, pad + h + 24), radius, fill=160)
    shadow = Image.new("RGBA", out.size, (0, 0, 0, 255))
    shadow.putalpha(sh.filter(ImageFilter.GaussianBlur(30)))
    out = Image.alpha_composite(out, shadow)
    out.alpha_composite(im, (pad, pad))
    return out


@lru_cache(None)
def icon(size):
    im = Image.open(ICON).convert("RGBA").crop((1021 - 626, 1024 - 626, 1021 + 626, 1024 + 626))
    im = im.resize((size, size), Image.LANCZOS)
    m = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(m).ellipse((6, 6, size * 4 - 6, size * 4 - 6), fill=255)
    im.putalpha(m.resize((size, size), Image.LANCZOS))
    out = Image.new("RGBA", (size + 80, size + 80), (0, 0, 0, 0))
    sh = Image.new("L", out.size, 0)
    ImageDraw.Draw(sh).ellipse((40, 58, 40 + size, 58 + size), fill=150)
    shadow = Image.new("RGBA", out.size, (0, 0, 0, 255))
    shadow.putalpha(sh.filter(ImageFilter.GaussianBlur(20)))
    out = Image.alpha_composite(out, shadow)
    out.alpha_composite(im, (40, 40))
    return out


@lru_cache(None)
def status_card(ok):
    w, h = 900, 300
    im = Image.new("RGBA", (w + 80, h + 80), (0, 0, 0, 0))
    sh = Image.new("L", im.size, 0)
    ImageDraw.Draw(sh).rounded_rectangle((40, 58, 40 + w, 58 + h), 44, fill=150)
    shadow = Image.new("RGBA", im.size, (0, 0, 0, 255))
    shadow.putalpha(sh.filter(ImageFilter.GaussianBlur(24)))
    im = Image.alpha_composite(im, shadow)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((40, 40, 40 + w, 40 + h), 44, fill=(255, 255, 255, 255))
    cx, cy, r = 40 + 140, 40 + h // 2, 80
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=rgba(GREEN if ok else RED))
    if ok:
        d.line([(cx - 38, cy + 2), (cx - 10, cy + 30), (cx + 40, cy - 28)], fill="white", width=18, joint="curve")
    else:
        d.line([(cx - 30, cy - 30), (cx + 30, cy + 30)], fill="white", width=18)
        d.line([(cx - 30, cy + 30), (cx + 30, cy - 30)], fill="white", width=18)
    d.text((40 + 260, cy - 78), "Compressed!" if ok else "Upload failed", font=F(66, "heavy"), fill=(17, 24, 39, 255))
    d.text((40 + 260, cy + 14), "Saved 80% · same quality" if ok else "File too large (max 5 MB)",
           font=F(40, "demi"), fill=(100, 108, 120, 255))
    return im


@lru_cache(None)
def app_tile(label, glyph, color):
    w, h = 260, 340
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((20, 10, 240, 230), 56, fill=rgba(color))
    f = F(64 if len(glyph) <= 3 else 54, "heavy")
    bb = f.getbbox(glyph)
    d.text((130 - (bb[0] + bb[2]) / 2, 120 - (bb[1] + bb[3]) / 2), glyph, font=f, fill="white")
    f2 = F(36, "demi")
    bb = f2.getbbox(label)
    d.text((130 - (bb[0] + bb[2]) / 2, 275 - (bb[1] + bb[3]) / 2), label, font=f2, fill=(230, 232, 240, 255))
    return im


@lru_cache(None)
def rays(color):
    s = 1900
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = s / 2
    for k in range(18):
        a0 = math.radians(k * 20)
        a1 = a0 + math.radians(9)
        d.polygon([(c, c), (c + s * math.cos(a0), c + s * math.sin(a0)),
                   (c + s * math.cos(a1), c + s * math.sin(a1))], fill=rgba(color, 34))
    m = Image.new("L", (s, s), 0)
    ImageDraw.Draw(m).ellipse((0, 0, s, s), fill=255)
    m = m.filter(ImageFilter.GaussianBlur(160))
    a = np.asarray(im.getchannel("A"), float) * np.asarray(m, float) / 255
    im.putalpha(Image.fromarray(a.astype(np.uint8)))
    return im


# ---------------------------------------------------------------- scenes
def headline(c, t, kicker, lines, accent, hl=None, y0=300):
    p = eback(prog(t, 0, 0.3))
    place(c, pill(kicker, 40, accent, "#FFFFFF"), 540, y0, s=0.5 + 0.5 * p, a=clamp(p * 2))
    for i, ln in enumerate(lines):
        col = hl if hl and i == len(lines) - 1 else "#FFFFFF"
        p = eback(prog(t, 0.08 + i * 0.09, 0.42 + i * 0.09))
        place(c, text_layer(ln, 96, "heavy", col), 540, y0 + 128 + i * 112 + (1 - p) * 50,
              s=0.7 + 0.3 * p, a=clamp(p * 2), maxw=1010)


def feature(dur, kicker, lines, cards, accent, hl=None, bgc=("#0A0F2E", "#18237A")):
    def f(t):
        c = bg(bgc[0], bgc[1], (540, 1150, 950, accent, 0.45))
        n = len(cards)
        seg = dur / n
        i = min(n - 1, int(t / seg))
        lt = t - i * seg
        if i == 0:
            p = eback(prog(lt, 0.05, 0.6))
            place(c, card(cards[i]), 540, 1150 + (1 - p) * 950, s=1.0 + 0.018 * t)
        else:
            p = eo(prog(lt, 0, 0.3))
            place(c, card(cards[i - 1]), 540 - p * 1100, 1150, s=0.98)
            place(c, card(cards[i]), 540 + (1 - p) * 1100, 1150, s=0.98 + 0.012 * lt)
        headline(c, t, kicker, lines, accent, hl)
        return c
    return f


def pills_scene(dur):
    tools = [("Merge", RED), ("Split", BLUE), ("Reorder", GREEN), ("Rotate", ORANGE),
             ("Watermark", PURPLE), ("Extract text", CYAN), ("Remove pages", RED), ("Extract images", BLUE)]

    def f(t):
        c = bg("#0A0F2E", "#1B1460", (540, 1100, 950, PURPLE, 0.4))
        headline(c, t, "PDF TOOLS", ["Every PDF tool", "in your pocket"], PURPLE, hl=YELLOW)
        for k, (name, col) in enumerate(tools):
            row, side = k // 2, k % 2
            x, y = (290 if side == 0 else 790), 790 + row * 175
            p = eback(prog(t, 0.35 + k * 0.11, 0.85 + k * 0.11))
            dx = (1 - p) * (-700 if side == 0 else 700)
            bob = math.sin(t * 3 + k) * 6
            place(c, pill(name, 50, col, "#FFFFFF", "bold"), x + dx, y + bob, a=clamp(p * 3), maxw=500)
        return c
    return f


def cta_scene(dur, bottom):
    def f(t):
        c = bg("#1238D6", "#081257", (540, 640, 900, "#5B8CFF", 0.55))
        place(c, rays("#FFFFFF"), 540, 640, rot=t * 12)
        p = eback(prog(t, 0, 0.55))
        place(c, icon(400), 540, 640 + math.sin(t * 2.4) * 10, s=0.3 + 0.7 * p, a=clamp(p * 2))
        p = eback(prog(t, 0.25, 0.65))
        place(c, text_layer("Docxpress", 140), 540, 950 + (1 - p) * 60, a=clamp(p * 2), s=0.8 + 0.2 * p)
        p = eo(prog(t, 0.45, 0.85))
        place(c, text_layer("All your documents. One app.", 54, "demi", "#CFE0FF"), 540, 1060, a=p)
        p = eback(prog(t, 0.7, 1.15))
        pulse = 1 + 0.045 * math.sin(max(0, t - 1.2) * 6.5)
        place(c, pill("Download FREE", 66, "#FFFFFF", "#1238D6", "heavy", 70, 34), 540, 1225, s=p * pulse, a=clamp(p * 2))
        p = eo(prog(t, 1.0, 1.4))
        place(c, text_layer("on Google Play & App Store", 46, "demi", "#FFFFFF"), 540, 1345, a=p)
        p = eo(prog(t, 1.6, 2.0))
        place(c, text_layer(bottom, 44, "demi", YELLOW), 540, 1440, a=p)
        return c
    return f


# ---- Reel 1 hook: "Your PDF is too big" -> wipe -> "Fixed in 1 tap"
def hook1_problem(t):
    c = bg("#2A070C", "#0C0306", (540, 760, 900, "#B91C1C", 0.5))
    s = 1.08 - 0.08 * eo(t / 0.3)
    place(c, text_layer("Your PDF is too big?", 92), 540, 330, s=s, maxw=1010)
    beat = 1 + 0.05 * abs(math.sin(t * 7))
    place(c, text_layer("14.2 MB", 200, "heavy", "#FF4545"), 540, 640, s=beat * s)
    shake = 22 * math.sin(t * 70) * math.exp(-max(0, t - 0.25) * 4) if t > 0.25 else 0
    p = eback(prog(t, 0.0, 0.25))
    place(c, status_card(False), 540 + shake, 1010, s=0.85 + 0.15 * p)
    p = eback(prog(t, 0.8, 1.1))
    place(c, text_layer("Sound familiar?", 78, "heavy", YELLOW), 540, 1300, s=p, a=clamp(p * 2), rot=-4)
    return c


def hook1_fix(t):
    c = bg("#1238D6", "#08124F", (540, 760, 950, GREEN, 0.35))
    p = eback(prog(t, 1.5, 1.85))
    place(c, text_layer("Fixed in 1 tap.", 100), 540, 330, s=0.6 + 0.4 * p, a=clamp(p * 2))
    v = 14.2 - (14.2 - 2.8) * eo(prog(t, 1.55, 2.3))
    place(c, text_layer(f"{v:.1f} MB", 200, "heavy", "#45FF95"), 540, 640)
    p = eback(prog(t, 1.75, 2.1))
    place(c, status_card(True), 540, 1010, s=0.6 + 0.4 * p, a=clamp(p * 2))
    p = eback(prog(t, 2.3, 2.6))
    place(c, pill("-80%", 84, ORANGE, "#111111", "heavy", 40, 18), 880, 470, s=p * 1.0, rot=12)
    p = eo(prog(t, 2.45, 2.8))
    place(c, text_layer("Here's how", 72, "heavy", YELLOW), 540, 1300 + (1 - p) * 40, a=p)
    return c


def hook1(t):
    if t < 1.45:
        return hook1_problem(t)
    A, B = hook1_problem(t), hook1_fix(t)
    r = eo(prog(t, 1.45, 1.85)) * 1400
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).ellipse((540 - r, 640 - r, 540 + r, 640 + r), fill=255)
    return Image.composite(B, A, m)


# ---- Reel 2 hook: "You don't need 5 different apps" -> X them -> "You need ONE."
APPS = [("Scanner", "SCAN", "#0EA5E9"), ("PDF editor", "PDF", RED), ("Compressor", "ZIP", ORANGE),
        ("Converter", "DOC", "#2563EB"), ("Office viewer", "XLS", "#16A34A")]
APP_POS = [(210, 900), (540, 900), (870, 900), (375, 1250), (705, 1250)]
SMASH = 1.875  # beat 4 at 128 bpm


def hook2(t):
    c = bg("#0E0B1F", "#05040C", (540, 1050, 900, "#4C1D95", 0.45))
    s = 1.06 - 0.06 * eo(t / 0.3)
    place(c, text_layer("You don't need", 66, "demi"), 540, 300, s=s)
    place(c, text_layer("5 different apps", 118, "heavy", YELLOW), 540, 415, s=s, maxw=1020)
    cp = eo(prog(t, SMASH, SMASH + 0.22))
    for k, ((lab, g, col), (x, y)) in enumerate(zip(APPS, APP_POS)):
        p = eback(prog(t, -0.2 + k * 0.06, 0.12 + k * 0.06))
        xp = prog(t, 0.75 + k * 0.17, 0.9 + k * 0.17)
        dim = 1 - 0.45 * xp
        X, Y = x + (540 - x) * cp, y + (1060 - y) * cp
        sc = (0.4 + 0.6 * p) * (1 - cp)
        place(c, app_tile(lab, g, col), X, Y, s=sc, a=clamp(p * 3) * dim)
        if xp > 0 and cp < 1:
            d = ImageDraw.Draw(c)
            L = 105 * (1 - cp)
            cy = Y - 45 * (1 - cp)
            q1, q2 = clamp(xp * 2), clamp(xp * 2 - 1)
            d.line([(X - L, cy - L), (X - L + 2 * L * q1, cy - L + 2 * L * q1)], fill=rgba("#FF3B3B"), width=22)
            if q2 > 0:
                d.line([(X + L, cy - L), (X + L - 2 * L * q2, cy - L + 2 * L * q2)], fill=rgba("#FF3B3B"), width=22)
    if t >= SMASH:
        p = eback(prog(t, SMASH, SMASH + 0.3))
        place(c, rays("#A78BFA"), 540, 1060, rot=t * 20, a=clamp(p))
        place(c, icon(420), 540, 1060, s=2.2 - 1.2 * p, a=clamp(prog(t, SMASH, SMASH + 0.08)))
        p = eback(prog(t, SMASH + 0.15, SMASH + 0.45))
        place(c, text_layer("You need ONE.", 120, "heavy", "#45FF95"), 540, 1420, s=0.5 + 0.5 * p, a=clamp(p * 2))
        fl = 1 - prog(t, SMASH, SMASH + 0.15)
        if fl > 0:
            c = Image.blend(c, Image.new("RGBA", (W, H), (255, 255, 255, 255)), 0.75 * fl)
    return c


def meet_scene(dur):
    def f(t):
        c = bg("#1A0F4A", "#070418", (540, 760, 950, PURPLE, 0.55))
        place(c, rays("#C4B5FD"), 540, 760, rot=t * 15)
        place(c, icon(460), 540, 760 + math.sin(t * 2.5) * 10, s=1 + 0.03 * math.sin(t * 4))
        p = eback(prog(t, 0.1, 0.45))
        place(c, text_layer("Meet Docxpress", 120), 540, 1150, s=0.6 + 0.4 * p, a=clamp(p * 2), maxw=1010)
        p = eback(prog(t, 0.45, 0.8))
        place(c, pill("16 tools. 1 app.", 64, YELLOW, "#111111"), 540, 1300, s=p, a=clamp(p * 2))
        p = eo(prog(t, 1.4, 1.8))
        place(c, text_layer("Let's count them", 56, "demi", "#DDD6FE"), 540, 300, a=p)
        return c
    return f


TOOLS = [("Scan to PDF", 3), ("Image OCR", 3), ("Image to PDF", 9), ("Merge Images", 9),
         ("PDF to Word", 6), ("Image to Word", 6), ("DOCX to PDF", 2), ("PDF to PPTX", 8),
         ("Compress PDF", 10), ("Compress Image", 10), ("Compress Video", 10), ("Merge PDFs", 4),
         ("Split PDF", 4), ("Reorder Pages", 4), ("Change Format", 11), ("Notes", 11)]
TOOL_COLORS = [RED, BLUE, GREEN, ORANGE, PURPLE, CYAN]


def montage_scene(dur):
    step = dur / len(TOOLS)

    def f(t):
        i = min(len(TOOLS) - 1, int(t / step))
        lt = t - i * step
        name, cid = TOOLS[i]
        acc = TOOL_COLORS[i % len(TOOL_COLORS)]
        c = bg("#0A0F2E", "#141B5C", (540, 1150, 950, acc, 0.45))
        prev = TOOLS[i - 1][1] if i else None
        if prev is not None and prev != cid and lt < 0.28:
            p = eo(lt / 0.28)
            place(c, card(prev), 540 - p * 1100, 1150, s=0.97)
            place(c, card(cid), 540 + (1 - p) * 1100, 1150, s=0.97)
        else:
            bump = 1 + 0.025 * (1 - eo(lt / 0.2)) if i else eback(prog(t, 0, 0.45))
            yoff = 0 if i else (1 - eback(prog(t, 0, 0.45))) * 900
            place(c, card(cid), 540, 1150 + yoff, s=0.97 * bump)
        place(c, pill(f"TOOL {i + 1:02d} / 16", 40, acc, "#FFFFFF"), 540, 290)
        p = eback(prog(lt, 0, 0.18))
        place(c, text_layer(name, 112, "heavy"), 540, 430, s=1.35 - 0.35 * p, a=clamp(p * 3), maxw=1010)
        d = ImageDraw.Draw(c)
        for k in range(16):
            x = 540 + (k - 7.5) * 46
            r = 9 if k == i else 7
            d.ellipse((x - r, 540 - r, x + r, 540 + r), fill=rgba(YELLOW if k == i else ("#FFFFFF" if k < i else "#3A4170")))
        return c
    return f


# ---------------------------------------------------------------- audio
SR = 44100


def _t(d):
    return np.arange(int(SR * d)) / SR


def synth_audio(path, bpm, beat_start, whooshes, impacts, ticks=(), riser=None, dings=(), buzz=()):
    n = int(SR * DUR)
    out = np.zeros(n)
    rng = np.random.default_rng(7)

    def add(sig, at, g=1.0):
        i = int(at * SR)
        if i >= n or i + len(sig) <= 0:
            return
        j = min(n, i + len(sig))
        out[i:j] += sig[:j - i] * g

    tk = _t(0.4)
    kick = np.sin(2 * np.pi * np.cumsum(45 + 100 * np.exp(-tk * 28)) / SR) * np.exp(-tk * 8)
    th = _t(0.06)
    hat = signal.lfilter(*signal.butter(2, 7000, "high", fs=SR), rng.standard_normal(len(th))) * np.exp(-th * 70)
    tc = _t(0.25)
    clap = signal.lfilter(*signal.butter(2, [900, 5000], "band", fs=SR), rng.standard_normal(len(tc))) * np.exp(-tc * 18)

    roots = [55.0, 43.65, 65.41, 49.0]                    # A F C G
    chords = [(220, 261.6, 329.6), (174.6, 220, 261.6), (261.6, 329.6, 392), (196, 246.9, 293.7)]
    beat = 60 / bpm
    k = 0
    while beat_start + k * beat < DUR:
        at = beat_start + k * beat
        bar = (k // 4) % 4
        add(kick, at, 0.9)
        if k % 4 in (1, 3):
            add(clap, at, 0.55)
        add(hat, at + beat / 2, 0.35)
        add(hat, at, 0.15)
        for h in (0, 0.5):
            tb = _t(beat / 2 * 0.9)
            f0 = roots[bar] * (2 if (k % 2 and h) else 1)
            saw = sum(np.sin(2 * np.pi * f0 * m * tb) / m for m in range(1, 7))
            add(saw * np.exp(-tb * 7), at + h * beat, 0.16)
        if k % 4 == 0:
            tp = _t(beat * 4)
            env = np.minimum(1, tp / 0.08) * np.minimum(1, (beat * 4 - tp) / 0.3)
            pad = sum(np.sin(2 * np.pi * fr * tp) + np.sin(2 * np.pi * fr * 1.004 * tp) for fr in chords[bar])
            add(pad * env, at, 0.022)
        k += 1

    for w in whooshes:
        tw = _t(0.5)
        env = np.sin(np.pi * np.clip(tw / 0.5, 0, 1)) ** 2
        nz = signal.lfilter(*signal.butter(2, [400, 4000], "band", fs=SR), rng.standard_normal(len(tw)))
        add(nz * env, w - 0.3, 0.5)
    for im in impacts:
        ti = _t(1.2)
        boom = np.sin(2 * np.pi * np.cumsum(30 + 70 * np.exp(-ti * 6)) / SR) * np.exp(-ti * 3.5)
        nz = signal.lfilter(*signal.butter(2, 1500, "low", fs=SR), rng.standard_normal(len(ti))) * np.exp(-ti * 10)
        add(boom + 0.6 * nz, im, 1.0)
    for tt in ticks:
        tq = _t(0.08)
        add(np.sin(2 * np.pi * 1800 * tq) * np.exp(-tq * 60), tt, 0.25)
    for dg in dings:
        td = _t(1.0)
        add((np.sin(2 * np.pi * 1318.5 * td) + 0.6 * np.sin(2 * np.pi * 1975.5 * td)) * np.exp(-td * 5), dg, 0.3)
        add((np.sin(2 * np.pi * 1760 * td) + 0.5 * np.sin(2 * np.pi * 2637 * td)) * np.exp(-td * 5), dg + 0.09, 0.3)
    for bz in buzz:
        tb = _t(0.35)
        add(signal.square(2 * np.pi * 110 * tb) * np.exp(-tb * 4), bz, 0.18)
        add(signal.square(2 * np.pi * 116 * tb) * np.exp(-tb * 4), bz, 0.12)
    if riser:
        a, b = riser
        tr = _t(b - a)
        fr = 180 + 700 * (tr / (b - a)) ** 2
        env = (tr / (b - a)) ** 1.5
        nz = signal.lfilter(*signal.butter(2, 3000, "high", fs=SR), rng.standard_normal(len(tr)))
        add((np.sin(2 * np.pi * np.cumsum(fr) / SR) * 0.5 + nz * 0.25) * env, a, 0.5)
        for q in np.arange(a, b, 0.25):  # clock ticks for tension
            tq = _t(0.05)
            add(np.sin(2 * np.pi * 2400 * tq) * np.exp(-tq * 90), q, 0.25)

    out = np.tanh(out / (np.abs(out).max() + 1e-9) * 1.6) * 0.89
    fade = int(SR * 1.2)
    out[-fade:] *= np.linspace(1, 0, fade)
    pcm = (out * 32767).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(np.repeat(pcm, 2).tobytes())


# ---------------------------------------------------------------- render
WHITE = Image.new("RGBA", (W, H), (255, 255, 255, 255))


def frame_at(scenes, t):
    for idx, (a, b, fn) in enumerate(scenes):
        if a <= t < b or idx == len(scenes) - 1:
            break
    lt = t - a
    img = fn(lt)
    if idx > 0 and lt < 0.22:  # punch-in + flash on every cut
        s = 1.07 - 0.07 * eo(lt / 0.22)
        cw, ch = int(W / s), int(H / s)
        x0, y0 = (W - cw) // 2, (H - ch) // 2
        img = img.crop((x0, y0, x0 + cw, y0 + ch)).resize((W, H), Image.BILINEAR)
        if lt < 0.1:
            img = Image.blend(img, WHITE, 0.3 * (1 - lt / 0.1))
    return img


def render(name, scenes, audio_kwargs, cover_t):
    wav = os.path.join(HERE, f".{name}.wav")
    synth_audio(wav, **audio_kwargs)
    out = os.path.join(HERE, f"{name}.mp4")
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
           "-r", str(FPS), "-i", "-", "-i", wav, "-c:v", "libx264", "-preset", "slow", "-crf", "18",
           "-pix_fmt", "yuv420p", "-profile:v", "high", "-c:a", "aac", "-b:a", "192k", "-ar", "44100",
           "-shortest", "-movflags", "+faststart", out]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    total = int(DUR * FPS)
    for fi in range(total):
        p.stdin.write(frame_at(scenes, fi / FPS).convert("RGB").tobytes())
        if fi % 150 == 0:
            print(f"  {name}: {fi}/{total}", flush=True)
    p.stdin.close()
    p.wait()
    os.remove(wav)
    frame_at(scenes, cover_t).convert("RGB").save(os.path.join(HERE, f"{name}_cover.jpg"), quality=92)
    print("wrote", out)


def reel1():
    cuts = [0, 3, 6, 9, 12, 15, 18, 21, 24.5, 30]
    fns = [
        hook1,
        feature(3, "COMPRESS", ["Shrink PDFs, photos", "& videos up to 80%"], [10], ORANGE, YELLOW),
        feature(3, "SCAN", ["Scan paper into", "a clean PDF"], [3], GREEN, "#7CFFB2"),
        feature(3, "CONVERT", ["Photos to PDF", "in one tap"], [9], RED, "#FFB4B4"),
        feature(3, "OPEN ANYTHING", ["Word, Excel", "& PowerPoint"], [6, 7, 8], BLUE, "#9EC1FF"),
        pills_scene(3),
        feature(3, "PRIVATE", ["Works 100% offline.", "Your files stay yours."], [5], CYAN, "#8BEFFF"),
        feature(3.5, "ALL-IN-ONE", ["16 tools.", "1 app."], [11], PURPLE, YELLOW),
        cta_scene(5.5, "Save this so you don't forget"),
    ]
    scenes = [(cuts[i], cuts[i + 1], fns[i]) for i in range(len(fns))]
    audio = dict(bpm=120, beat_start=1.5, whooshes=cuts[1:-1] + [1.5], impacts=[1.5, 24.5],
                 riser=(0.0, 1.45), dings=[2.3], buzz=[0.3])
    return "docxpress_reel_1_too_big", scenes, audio, 0.95


def reel2():
    b = 60 / 128
    cuts = [0, 6 * b, 13 * b, 45 * b, 52 * b, 30]
    fns = [
        hook2,
        meet_scene(cuts[2] - cuts[1]),
        montage_scene(cuts[3] - cuts[2]),
        feature(cuts[4] - cuts[3], "PRIVATE & SECURE", ["Works offline.", "Fast & private."], [5], CYAN, "#8BEFFF"),
        cta_scene(30 - cuts[4], "Follow for more productivity hacks"),
    ]
    scenes = [(cuts[i], cuts[i + 1], fns[i]) for i in range(len(fns))]
    ticks = [cuts[2] + i * (cuts[3] - cuts[2]) / 16 for i in range(16)]
    audio = dict(bpm=128, beat_start=0.0, whooshes=[cuts[1], cuts[2], cuts[3], cuts[4]],
                 impacts=[SMASH, cuts[4]], ticks=ticks, buzz=[0.75 + k * 0.17 for k in range(5)])
    return "docxpress_reel_2_one_app", scenes, audio, 2.4


def preview():
    for name, scenes, _, _ in (reel1(), reel2()):
        times = [0.0, 0.5, 1.2, 1.7, 2.5, 3.5, 5, 8, 11, 13.5, 16.5, 19, 22.5, 26, 29.5]
        if "reel_2" in name:
            times = [0.0, 0.4, 1.2, 1.6, 1.95, 2.5, 4, 6.5, 9, 12, 16, 20.5, 22.5, 26, 29.5]
        thumbs = []
        for t in times:
            im = frame_at(scenes, t).convert("RGB").resize((270, 480))
            ImageDraw.Draw(im).text((8, 6), f"{t:.2f}s", font=F(26, "bold"), fill=(255, 255, 0))
            thumbs.append(im)
        sheet = Image.new("RGB", (270 * 5 + 24, 480 * 3 + 12), (40, 40, 40))
        for k, im in enumerate(thumbs):
            sheet.paste(im, (4 + (k % 5) * 274, 4 + (k // 5) * 484))
        sheet.save(os.path.join(HERE, f".{name}_preview.jpg"), quality=85)
        print("preview", name)


if __name__ == "__main__":
    if sys.argv[1:] == ["preview"]:
        preview()
    else:
        for r in (reel1(), reel2()):
            render(*r)
