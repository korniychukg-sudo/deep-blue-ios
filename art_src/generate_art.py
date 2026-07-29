"""Belowlight art generator — procedural deep-sea creatures, water-column zone
backdrops, tab banners and the app icon. Pure-Python PIL (no numpy).

Style: creatures read as softly lit, faintly bioluminescent silhouettes on a
dark water column — matching how they actually appear at depth. Each creature is
rendered at 2x and downsampled LANCZOS for clean edges.

Usage: python3 generate_art.py [--only <prefix>]
"""
import os, sys, math
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Belowlight")
OUT = os.path.join(ROOT, "Art")
ICON_OUT = os.path.join(ROOT, "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")
os.makedirs(OUT, exist_ok=True)

ONLY = None
if "--only" in sys.argv:
    ONLY = sys.argv[sys.argv.index("--only") + 1]

def want(name):
    return ONLY is None or name.startswith(ONLY)

def clampi(v):
    return 0 if v < 0 else (255 if v > 255 else int(v))

def mix(a, b, t):
    return (a[0] + (b[0]-a[0])*t, a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t)

def rgb(c):
    return (clampi(c[0]), clampi(c[1]), clampi(c[2]))

# ------------------------------------------------------------------ gradients

def vgrad(w, h, top, bot):
    """Vertical gradient image (opaque RGB)."""
    strip = Image.new("RGB", (1, h))
    px = strip.load()
    for y in range(h):
        t = y / max(1, h - 1)
        px[0, y] = rgb(mix(top, bot, t))
    return strip.resize((w, h))

def radial(w, h, inner, outer, cx=0.5, cy=0.5, power=1.0):
    """Radial gradient RGB, inner at center."""
    img = Image.new("RGB", (w, h))
    px = img.load()
    ccx, ccy = w * cx, h * cy
    maxd = math.hypot(max(ccx, w - ccx), max(ccy, h - ccy))
    for y in range(h):
        for x in range(w):
            d = math.hypot(x - ccx, y - ccy) / maxd
            d = min(1.0, d) ** power
            px[x, y] = rgb(mix(inner, outer, d))
    return img

def clip_grad(mask, top, bot):
    """RGBA of a vertical gradient clipped to L-mask (uses mask bbox height)."""
    w, h = mask.size
    g = vgrad(w, h, top, bot).convert("RGBA")
    g.putalpha(mask)
    return g

# --------------------------------------------------------------------- glow

def soft_glow(size, draw_fn, color, blur, alpha):
    """Render a shape via draw_fn(d) into a mask, blur it, tint -> RGBA glow."""
    w, h = size
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    draw_fn(d)
    m = m.filter(ImageFilter.GaussianBlur(blur))
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    solid = Image.new("RGBA", size, rgb(color) + (255,))
    m = m.point(lambda v: clampi(v * alpha / 255))
    layer = Image.composite(solid, layer, m)
    return layer

# ----------------------------------------------------------------- polygons

def smooth_poly(pts, closed=True):
    return pts

def ellipse_pts(cx, cy, rx, ry, n=64, a0=0, a1=2*math.pi):
    return [(cx + rx*math.cos(a0 + (a1-a0)*i/n), cy + ry*math.sin(a0 + (a1-a0)*i/n)) for i in range(n+1)]

def paste_alpha(base, layer):
    base.alpha_composite(layer)

# ================================================================ CREATURES
# Each creature draws into a 2x supersample canvas then downsamples.

SS = 2
CW, CH = 900, 660          # logical creature canvas (composition space)
EXPORT = 1.5               # exported PNG is EXPORT x the logical size (detail + file size)
BW, BH = CW*SS, CH*SS

def new_canvas():
    return Image.new("RGBA", (BW, BH), (0, 0, 0, 0))

def add_body_glow(canvas, mask, color, alpha=90, blur=60):
    glow = Image.new("RGBA", canvas.size, (0,0,0,0))
    solid = Image.new("RGBA", canvas.size, rgb(color) + (255,))
    m = mask.filter(ImageFilter.GaussianBlur(blur*SS))
    m = m.point(lambda v: clampi(v*alpha/255))
    glow = Image.composite(solid, glow, m)
    canvas.alpha_composite(glow)

def fill_mask(canvas, mask, top, bot, rim=None):
    body = clip_grad(mask, top, bot)
    canvas.alpha_composite(body)
    if rim:
        # rim light: thin bright line along the upper contour
        edge = mask.filter(ImageFilter.MaxFilter(1))
        inner = mask.filter(ImageFilter.GaussianBlur(6*SS))
        rimmask = Image.eval(mask, lambda v: v)
        rl = Image.new("RGBA", canvas.size, (0,0,0,0))
        solid = Image.new("RGBA", canvas.size, rgb(rim)+(120,))
        thin = mask.point(lambda v: 255 if v>200 else 0)
        thin_in = thin.filter(ImageFilter.GaussianBlur(3*SS)).point(lambda v: 255 if v>140 else 0)
        ring = Image.new("L", canvas.size, 0)
        ring = Image.composite(thin, Image.new("L",canvas.size,0), thin)
        # subtle: skip heavy rim, use highlight blob instead (added per creature)

def photophores(canvas, dots, color=(150,230,255)):
    for (x, y, r) in dots:
        g = soft_glow(canvas.size, lambda d, x=x, y=y, r=r: d.ellipse([x*SS-r*SS, y*SS-r*SS, x*SS+r*SS, y*SS+r*SS], fill=255),
                      color, blur=6*SS, alpha=230)
        canvas.alpha_composite(g)
        dd = ImageDraw.Draw(canvas)
        dd.ellipse([x*SS-r*0.5*SS, y*SS-r*0.5*SS, x*SS+r*0.5*SS, y*SS+r*0.5*SS], fill=rgb(color)+(255,))

def eye(canvas, x, y, r, glow=None, pupil=(10,12,20)):
    d = ImageDraw.Draw(canvas)
    if glow:
        g = soft_glow(canvas.size, lambda dd: dd.ellipse([x*SS-r*1.6*SS, y*SS-r*1.6*SS, x*SS+r*1.6*SS, y*SS+r*1.6*SS], fill=255), glow, blur=8*SS, alpha=200)
        canvas.alpha_composite(g)
    d.ellipse([x*SS-r*SS, y*SS-r*SS, x*SS+r*SS, y*SS+r*SS], fill=(240,244,250,255))
    d.ellipse([x*SS-r*0.55*SS, y*SS-r*0.55*SS, x*SS+r*0.55*SS, y*SS+r*0.55*SS], fill=pupil+(255,))
    d.ellipse([x*SS-r*0.7*SS, y*SS-r*0.85*SS, x*SS-r*0.15*SS, y*SS-r*0.3*SS], fill=(255,255,255,220))

def finalize(canvas):
    return canvas.resize((int(CW*EXPORT), int(CH*EXPORT)), Image.LANCZOS)

# body helper: build an L mask from a polygon in output coords
def poly_mask(pts):
    m = Image.new("L", (BW, BH), 0)
    d = ImageDraw.Draw(m)
    d.polygon([(x*SS, y*SS) for (x, y) in pts], fill=255)
    return m

def ellipse_mask(cx, cy, rx, ry, a0=0, a1=2*math.pi):
    return poly_mask(ellipse_pts(cx, cy, rx, ry, 80, a0, a1))

def union_mask(*masks):
    base = masks[0].copy()
    for m in masks[1:]:
        base = ImageChops_lighter(base, m)
    return base

from PIL import ImageChops
def ImageChops_lighter(a, b):
    return ImageChops.lighter(a, b)

# ---- generic streamlined fish -------------------------------------------------

def fish_body_pts(cx, cy, L, H, head=1.0, taper=0.35, belly=1.0):
    """A fish silhouette pointing right. cx,cy center; L length, H height."""
    x0 = cx - L/2
    x1 = cx + L/2
    pts = []
    # top curve from tail to snout
    steps = 40
    for i in range(steps+1):
        t = i/steps
        x = x0 + L*t
        # body profile: fuller near head*, tapering to tail
        prof = math.sin(math.pi * (t**0.9))
        h = H*0.5*prof
        h *= (head if t>0.5 else 1.0)
        pts.append((x, cy - h))
    for i in range(steps+1):
        t = 1 - i/steps
        x = x0 + L*t
        prof = math.sin(math.pi*(t**0.9))
        h = H*0.5*prof*belly
        h *= (head if t>0.5 else 1.0)
        pts.append((x, cy + h))
    return pts

def draw_fish(spec):
    c = new_canvas()
    cx, cy = CW*0.5, CH*0.52
    L = spec.get("L", 520); H = spec.get("H", 200)
    top = spec.get("top", (90,150,180)); bot = spec.get("bot", (30,55,80))
    glow = spec.get("glow", (80,180,220))
    body = fish_body_pts(cx, cy, L, H, spec.get("head",1.0), belly=spec.get("belly",1.0))
    mask = poly_mask(body)

    # tail fin
    xt = cx - L/2
    tf = spec.get("tail","fork")
    d = ImageDraw.Draw(c)
    tailcol = spec.get("fin", mix(top,bot,0.3))
    if tf == "fork":
        tp = [(xt+10, cy), (xt-120, cy-110), (xt-70, cy), (xt-120, cy+110)]
    elif tf == "round":
        tp = [(xt+10, cy-70),(xt-90, cy-90),(xt-110,cy),(xt-90,cy+90),(xt+10,cy+70)]
    elif tf == "point":
        tp = [(xt+10, cy-50),(xt-150, cy),(xt+10,cy+50)]
    else:
        tp = [(xt+10, cy), (xt-120, cy-110), (xt-70, cy), (xt-120, cy+110)]
    tailmask = poly_mask(tp)
    add_body_glow(c, mask, glow, alpha=spec.get("glowA",70), blur=55)
    c.alpha_composite(clip_grad(tailmask, mix(tailcol,(255,255,255),0.1), tailcol))

    # dorsal fin
    dtype = spec.get("dorsal","low")
    if dtype == "sail":
        dp = [(cx-L*0.28, cy-H*0.45)]
        n=14
        for i in range(n+1):
            t=i/n
            x = cx-L*0.28 + L*0.5*t
            y = cy-H*0.45 - (H*0.9)*math.sin(math.pi*t)
            dp.append((x,y))
        dp.append((cx+L*0.22, cy-H*0.4))
        c.alpha_composite(clip_grad(poly_mask(dp), mix(top,glow,0.4), mix(top,bot,0.6)))
    elif dtype == "tall":
        dp = [(cx-L*0.1, cy-H*0.45),(cx, cy-H*1.0),(cx+L*0.1, cy-H*0.45)]
        c.alpha_composite(clip_grad(poly_mask(dp), mix(top,(255,255,255),0.15), bot))
    elif dtype == "low":
        dp = [(cx-L*0.15, cy-H*0.42),(cx+L*0.02, cy-H*0.62),(cx+L*0.12, cy-H*0.4)]
        c.alpha_composite(clip_grad(poly_mask(dp), mix(top,bot,0.4), bot))

    # pelvic/anal fin
    pf = [(cx-L*0.05, cy+H*0.4),(cx-L*0.2, cy+H*0.66),(cx-L*0.25, cy+H*0.4)]
    c.alpha_composite(clip_grad(poly_mask(pf), mix(bot,(255,255,255),0.08), bot))

    # body
    c.alpha_composite(clip_grad(mask, top, bot))

    # pectoral fin
    pec = [(cx+L*0.06, cy+H*0.05),(cx-L*0.06, cy+H*0.5),(cx-L*0.12, cy+H*0.12)]
    c.alpha_composite(clip_grad(poly_mask(pec), mix(top,glow,0.3), bot))

    # highlight along the back
    hl = fish_body_pts(cx, cy-H*0.14, L*0.9, H*0.5, spec.get("head",1.0))
    hlmask = poly_mask(hl).filter(ImageFilter.GaussianBlur(10*SS))
    hll = Image.new("RGBA", c.size, (0,0,0,0))
    solid = Image.new("RGBA", c.size, rgb(mix(top,(255,255,255),0.5))+(255,))
    hlmask = hlmask.point(lambda v: clampi(v*0.35))
    c.alpha_composite(Image.composite(solid, hll, hlmask))

    # bill (sailfish)
    if spec.get("bill"):
        bx = cx+L/2
        bp = [(bx-6, cy-14),(bx+spec["bill"], cy-2),(bx-6, cy+14)]
        c.alpha_composite(clip_grad(poly_mask(bp), top, bot))

    # teeth (fangtooth)
    if spec.get("teeth"):
        td = ImageDraw.Draw(c)
        mx = cx+L*0.34
        for i in range(spec["teeth"]):
            tx = mx - i*16
            td.polygon([(tx*SS,(cy+H*0.16)*SS),((tx-6)*SS,(cy+H*0.34)*SS),((tx+6)*SS,(cy+H*0.34)*SS)], fill=(240,245,250,235))
            td.polygon([(tx*SS,(cy-H*0.12)*SS),((tx-6)*SS,(cy-H*0.3)*SS),((tx+6)*SS,(cy-H*0.3)*SS)], fill=(240,245,250,235))

    # photophore dots
    if spec.get("dots"):
        dots=[]
        for i in range(spec["dots"]):
            t=i/max(1,spec["dots"]-1)
            dots.append((cx-L*0.32 + L*0.62*t, cy+H*0.34, 7))
        photophores(c, dots, spec.get("dotcol",(150,230,255)))

    eye(c, cx+L*0.30, cy-H*0.12, spec.get("eyeR",16), glow=spec.get("eyeglow"))
    return finalize(c)

# ---- shark --------------------------------------------------------------------

def draw_shark(spec):
    c = new_canvas()
    cx, cy = CW*0.5, CH*0.5
    L = spec.get("L",600); H=spec.get("H",180)
    top=spec.get("top",(120,135,150)); bot=spec.get("bot",(45,60,78))
    glow=spec.get("glow",(120,150,180))
    # streamlined body
    x0=cx-L/2; x1=cx+L/2
    pts=[]
    steps=44
    for i in range(steps+1):
        t=i/steps; x=x0+L*t
        prof=math.sin(math.pi*(t**0.75))
        pts.append((x, cy-H*0.5*prof*(1.0 if t<0.85 else 0.5)))
    # snout pointed
    for i in range(steps+1):
        t=1-i/steps; x=x0+L*t
        prof=math.sin(math.pi*(t**0.75))
        pts.append((x, cy+H*0.45*prof))
    mask=poly_mask(pts)
    # hammerhead: opt-in transverse bar (cephalofoil) replacing the pointed snout
    hammer=spec.get("hammer",False)
    hbx=x1-L*0.05; hbar_r=L*0.032; hbar_halfh=H*0.7
    if hammer:
        bar_pts=(ellipse_pts(hbx,cy-hbar_halfh,hbar_r,hbar_r,20,math.pi,2*math.pi)
                 + ellipse_pts(hbx,cy+hbar_halfh,hbar_r,hbar_r,20,0,math.pi))
        mask=union_mask(mask, poly_mask(bar_pts))
    add_body_glow(c, mask, glow, alpha=60, blur=55)
    # tail (heterocercal, upper lobe bigger)
    xt=x0
    tp=[(xt+20,cy),(xt-140,cy-150),(xt-90,cy-10),(xt-120,cy+90)]
    c.alpha_composite(clip_grad(poly_mask(tp), mix(top,bot,0.3), bot))
    # big dorsal
    dp=[(cx-L*0.05,cy-H*0.45),(cx+L*0.05,cy-H*1.05),(cx+L*0.2,cy-H*0.4)]
    c.alpha_composite(clip_grad(poly_mask(dp), top, bot))
    # body
    c.alpha_composite(clip_grad(mask, top, bot))
    # pectoral
    pec=[(cx+L*0.12,cy+H*0.1),(cx-L*0.02,cy+H*0.7),(cx-L*0.12,cy+H*0.2)]
    c.alpha_composite(clip_grad(poly_mask(pec), mix(top,bot,0.5), bot))
    # gills
    gd=ImageDraw.Draw(c)
    for i in range(5):
        gx=cx+L*0.24 - i*14
        gd.line([(gx*SS,(cy-H*0.2)*SS),((gx-4)*SS,(cy+H*0.15)*SS)], fill=rgb(bot)+(180,), width=int(3*SS))
    # belly highlight
    hb=[(x0+L*0.15,cy+H*0.1),(x1-L*0.1,cy+H*0.02),(x1-L*0.2,cy+H*0.4),(x0+L*0.2,cy+H*0.45)]
    hm=poly_mask(hb).filter(ImageFilter.GaussianBlur(14*SS)).point(lambda v: clampi(v*0.5))
    solid=Image.new("RGBA",c.size,rgb(mix(top,(255,255,255),0.55))+(255,))
    c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), hm))
    if hammer:
        eye(c, hbx, cy-hbar_halfh, spec.get("eyeR",13))
        eye(c, hbx, cy+hbar_halfh, spec.get("eyeR",13))
    else:
        eye(c, cx+L*0.32, cy-H*0.08, spec.get("eyeR",14))
    # mouth line
    gd.line([((cx+L*0.42)*SS,(cy+H*0.18)*SS),((cx+L*0.2)*SS,(cy+H*0.28)*SS)], fill=(20,28,38,200), width=int(3*SS))
    return finalize(c)

# ---- cetacean (whale / dolphin) ----------------------------------------------

def draw_cetacean(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    L=spec.get("L",640); H=spec.get("H",210)
    top=spec.get("top",(110,130,150)); bot=spec.get("bot",(40,55,75))
    glow=spec.get("glow",(120,160,190))
    square=spec.get("square",False)
    x0=cx-L/2
    pts=[]; steps=44
    for i in range(steps+1):
        t=i/steps; x=x0+L*t
        prof=math.sin(math.pi*(t**0.8))
        h=H*0.5*prof
        if square and t>0.7:
            h=H*0.5*max(prof,0.75)   # blunt square head
        pts.append((x, cy-h))
    for i in range(steps+1):
        t=1-i/steps; x=x0+L*t
        prof=math.sin(math.pi*(t**0.8))
        pts.append((x, cy+H*0.42*prof))
    mask=poly_mask(pts)
    add_body_glow(c, mask, glow, alpha=55, blur=55)
    # fluke
    xt=x0
    fl=[(xt+30,cy),(xt-70,cy-70),(xt-150,cy-60),(xt-80,cy),(xt-150,cy+60),(xt-70,cy+70)]
    c.alpha_composite(clip_grad(poly_mask(fl), mix(top,bot,0.4), bot))
    # dorsal (dolphin) or small bump
    if spec.get("dorsal",True):
        dp=[(cx-L*0.05,cy-H*0.42),(cx+L*0.02,cy-H*0.85),(cx+L*0.16,cy-H*0.4)]
        c.alpha_composite(clip_grad(poly_mask(dp), top, bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # flipper
    fp=[(cx+L*0.05,cy+H*0.18),(cx-L*0.12,cy+H*0.66),(cx-L*0.02,cy+H*0.2)]
    c.alpha_composite(clip_grad(poly_mask(fp), mix(top,bot,0.5), bot))
    patch=spec.get("patch",False)
    if patch:
        # orca: crisp white belly patch, clipped to the body silhouette
        white=(250,250,252,255)
        bp=[(x0+L*0.08,cy+H*0.03),(cx-L*0.08,cy-H*0.06),(cx+L*0.16,cy-H*0.10),
            (cx+L*0.34,cy+H*0.06),(cx+L*0.28,cy+H*0.36),(cx-L*0.04,cy+H*0.40),
            (x0+L*0.14,cy+H*0.28)]
        bpm=ImageChops.darker(poly_mask(bp), mask)
        bpm=bpm.filter(ImageFilter.GaussianBlur(3*SS))
        c.alpha_composite(Image.composite(Image.new("RGBA",c.size,white), Image.new("RGBA",c.size,(0,0,0,0)), bpm))
        # white eye patch, swept up and back from the eye
        ex,ey=cx+L*0.30,cy-H*0.14
        ep=ellipse_pts(ex,ey,L*0.075,H*0.18,40)
        epm=ImageChops.darker(poly_mask(ep), mask)
        epm=epm.filter(ImageFilter.GaussianBlur(2*SS))
        c.alpha_composite(Image.composite(Image.new("RGBA",c.size,white), Image.new("RGBA",c.size,(0,0,0,0)), epm))
    else:
        # belly highlight
        hb=[(x0+L*0.12,cy+H*0.05),(cx+L*0.35,cy-H*0.02),(cx+L*0.3,cy+H*0.38),(x0+L*0.18,cy+H*0.4)]
        hm=poly_mask(hb).filter(ImageFilter.GaussianBlur(16*SS)).point(lambda v: clampi(v*0.55))
        solid=Image.new("RGBA",c.size,rgb(mix(top,(255,255,255),0.6))+(255,))
        c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), hm))
    eye(c, cx+L*0.33, cy-H*0.05, spec.get("eyeR",12))
    # mouth line
    gd=ImageDraw.Draw(c)
    gd.line([((cx+L*0.46)*SS,(cy+H*0.12)*SS),((cx+L*0.16)*SS,(cy+H*0.2)*SS)], fill=(18,26,36,200), width=int(3*SS))
    return finalize(c)

# ---- ray / manta --------------------------------------------------------------

def draw_ray(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.46
    W=spec.get("W",560); H=spec.get("H",150)
    top=spec.get("top",(70,110,150)); bot=spec.get("bot",(20,40,65))
    glow=spec.get("glow",(80,150,200))
    # diamond wings (viewed from above-front)
    wing=[(cx, cy-H*0.5),(cx-W*0.5, cy+H*0.1),(cx-W*0.18, cy+H*0.3),
          (cx, cy+H*0.15),(cx+W*0.18, cy+H*0.3),(cx+W*0.5, cy+H*0.1)]
    # smoother wings via curve
    wing=[]
    n=30
    for i in range(n+1):
        t=i/n; ang=math.pi*t
        x=cx - W*0.5*math.cos(ang)
        y=cy - H*0.5*math.sin(ang)*(1.0)
        wing.append((x,y))
    for i in range(n+1):
        t=1-i/n; ang=math.pi*t
        x=cx - W*0.5*math.cos(ang)
        y=cy + H*0.32*math.sin(ang) + H*0.1
        wing.append((x,y))
    mask=poly_mask(wing)
    add_body_glow(c, mask, glow, alpha=60, blur=55)
    # tail
    td=ImageDraw.Draw(c)
    td.line([(cx*SS,(cy+H*0.25)*SS),(cx*SS,(cy+H*2.2)*SS)], fill=rgb(bot)+(230,), width=int(6*SS))
    c.alpha_composite(clip_grad(mask, top, bot))
    # cephalic fins (manta)
    if spec.get("horns"):
        for s in (-1,1):
            hp=[(cx+s*W*0.04, cy-H*0.45),(cx+s*W*0.12, cy-H*0.75),(cx+s*W*0.16,cy-H*0.5)]
            c.alpha_composite(clip_grad(poly_mask(hp), top, bot))
    # spots
    if spec.get("spots"):
        sd=ImageDraw.Draw(c)
        import math as _m
        pts=[(cx-W*0.1,cy),(cx+W*0.12,cy-H*0.05),(cx-W*0.25,cy+H*0.08),(cx+W*0.28,cy+H*0.05),(cx,cy-H*0.12)]
        for (x,y) in pts:
            sd.ellipse([(x-10)*SS,(y-7)*SS,(x+10)*SS,(y+7)*SS], fill=(230,240,250,120))
    # eyes on leading edge
    eye(c, cx-W*0.16, cy-H*0.2, 10)
    eye(c, cx+W*0.16, cy-H*0.2, 10)
    return finalize(c)

# ---- jelly --------------------------------------------------------------------

def draw_jelly(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.36
    R=spec.get("R",150)
    top=spec.get("top",(200,225,255)); bot=spec.get("bot",(120,150,210))
    glow=spec.get("glow",(150,200,255))
    # bell
    bell=ellipse_pts(cx,cy,R,R*0.82,60,math.pi,2*math.pi)
    bell+= [(cx+R, cy),(cx+R*0.7,cy+R*0.2),(cx-R*0.7,cy+R*0.2),(cx-R,cy)]
    mask=poly_mask(bell)
    add_body_glow(c, mask, glow, alpha=95, blur=50)
    body=clip_grad(mask, top, bot)
    body.putalpha(body.getchannel("A").point(lambda v: clampi(v*0.82)))
    c.alpha_composite(body)
    # crown (atolla)
    if spec.get("crown"):
        cd=ImageDraw.Draw(c)
        for i in range(16):
            a=math.pi + math.pi*i/15
            x=cx+R*0.9*math.cos(a); y=cy+R*0.5*math.sin(a)*0.5
            cd.ellipse([(x-5)*SS,(y-5)*SS,(x+5)*SS,(y+5)*SS], fill=rgb(mix(bot,(255,255,255),0.3))+(200,))
    # tentacles
    td=ImageDraw.Draw(c)
    ncol = spec.get("tentacles",14)
    for i in range(ncol):
        t=i/(ncol-1)
        x=cx-R*0.8 + 1.6*R*t
        length=R*(1.6+0.8*math.sin(t*math.pi))
        pts=[]
        for k in range(20):
            kt=k/19
            yy=cy+R*0.15 + length*kt
            xx=x + 18*math.sin(kt*6+ i)*(kt)
            pts.append((xx*SS,yy*SS))
        td.line(pts, fill=rgb(mix(top,glow,0.5))+(150,), width=int(2.4*SS))
    # long trailing (atolla single tentacle)
    if spec.get("longtent"):
        pts=[]
        for k in range(30):
            kt=k/29; yy=cy+R*0.2 + R*4.0*kt; xx=cx+R*0.3 + 40*math.sin(kt*5)
            pts.append((xx*SS,yy*SS))
        td.line(pts, fill=rgb(mix(top,glow,0.6))+(180,), width=int(4*SS))
    # oral arms (moon jelly 4 loops)
    if spec.get("oral"):
        for s in (-1,1):
            for o in (0.25,0.6):
                pts=[]
                for k in range(16):
                    kt=k/15; yy=cy+R*0.1+R*1.3*kt; xx=cx+s*R*o*(1-kt*0.3)+15*math.sin(kt*4)
                    pts.append((xx*SS,yy*SS))
                td.line(pts, fill=rgb(mix(top,(255,255,255),0.3))+(170,), width=int(6*SS))
    # inner ring detail
    id_=ImageDraw.Draw(c)
    id_.ellipse([(cx-R*0.5)*SS,(cy-R*0.3)*SS,(cx+R*0.5)*SS,(cy+R*0.35)*SS], outline=rgb(mix(top,(255,255,255),0.5))+(140,), width=int(3*SS))
    return finalize(c)

# ---- nautilus ------------------------------------------------------------------

def draw_nautilus(spec):
    """Chambered nautilus: a logarithmic-spiral shell, radial chamber dividers,
    reddish-brown radiating stripes, a small cluster of tentacles at the
    aperture and a dark eye — not a jellyfish."""
    c=new_canvas()
    cx,cy=CW*0.48,CH*0.52
    R=spec.get("R",165)
    top=spec.get("top",(245,225,200)); bot=spec.get("bot",(180,120,90))
    glow=spec.get("glow",(230,190,150))
    stripe=spec.get("stripe",(150,70,48))

    turns=2.45
    theta0=0.35
    theta1=theta0+turns*2*math.pi
    b=0.235
    a=R/math.exp(b*theta1)
    ROT=2.0   # rotate the whole coil so the aperture opens to the lower-right
    squash=0.92
    steps=280

    def outer_r(th): return a*math.exp(b*th)
    def pos(th, r):
        return (cx+r*math.cos(th+ROT), cy+r*math.sin(th+ROT)*squash)

    thetas=[theta0+(theta1-theta0)*i/steps for i in range(steps+1)]
    outer_pts=[pos(th, outer_r(th)) for th in thetas]
    inner_pts=[pos(th, outer_r(th)*0.55) for th in reversed(thetas)]
    shell_pts=outer_pts+inner_pts
    mask=poly_mask(shell_pts)
    add_body_glow(c, mask, glow, alpha=95, blur=50)
    c.alpha_composite(clip_grad(mask, top, bot))

    # reddish-brown stripes radiating across the outer whorl
    nstripe=11
    for i in range(nstripe):
        th=theta0+(theta1-theta0)*(i+0.4)/nstripe
        r_out=outer_r(th); r_in=r_out*0.32
        wa=0.055
        wedge=[pos(th-wa,r_in), pos(th+wa,r_in), pos(th+wa,r_out), pos(th-wa,r_out)]
        wm=ImageChops.darker(poly_mask(wedge), mask)
        c.alpha_composite(Image.composite(Image.new("RGBA",c.size,rgb(stripe)+(210,)),
                                           Image.new("RGBA",c.size,(0,0,0,0)), wm))

    # chamber-divider lines
    dd=ImageDraw.Draw(c)
    divcol=rgb(mix(bot,(40,22,14),0.35))+(170,)
    ndiv=14
    for i in range(ndiv):
        th=theta0+(theta1-theta0)*i/(ndiv-1)
        r_out=outer_r(th); r_in=r_out*0.55
        p0=pos(th,r_in); p1=pos(th,r_out)
        dd.line([(p0[0]*SS,p0[1]*SS),(p1[0]*SS,p1[1]*SS)], fill=divcol, width=int(2*SS))

    # soft rim highlight along the outer edge of the final whorl
    rim_th=[theta0+(theta1-theta0)*i/120 for i in range(121)]
    rim_pts=[pos(th, outer_r(th)*1.0) for th in rim_th]
    rd=ImageDraw.Draw(c)
    rd.line([(x*SS,y*SS) for (x,y) in rim_pts], fill=rgb(mix(top,(255,255,255),0.5))+(90,), width=int(2*SS))

    # tentacles clustered at the aperture (the open end of the final whorl)
    ap_th=theta1; ap_r=outer_r(ap_th)*0.78
    apx,apy=pos(ap_th, ap_r)
    dirx,diry=math.cos(ap_th+ROT), math.sin(ap_th+ROT)*squash
    td=ImageDraw.Draw(c)
    ntent=9
    for i in range(ntent):
        spread=(i/(ntent-1)-0.5)*1.1
        length=R*(0.45+0.12*math.sin(i*1.7))
        pts=[]
        for k in range(14):
            kt=k/13
            xx=apx+dirx*length*kt + spread*length*0.6*kt - diry*10*math.sin(kt*4+i)
            yy=apy+diry*length*kt - spread*length*0.35*kt + dirx*10*math.sin(kt*4+i)
            pts.append((xx*SS,yy*SS))
        td.line(pts, fill=rgb(mix(top,glow,0.45))+(200,), width=int(3*SS))

    # eye near the aperture
    eye(c, apx-diry*R*0.14, apy+dirx*R*0.14, spec.get("eyeR",11))
    return finalize(c)

# ---- squid / octopus ----------------------------------------------------------

def draw_squid(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.32
    L=spec.get("L",320); Wd=spec.get("Wd",120)
    top=spec.get("top",(210,120,120)); bot=spec.get("bot",(120,40,55))
    glow=spec.get("glow",(230,120,120))
    # mantle (pointed cone up)
    mantle=[(cx, cy-L*0.7)]
    n=24
    for i in range(n+1):
        t=i/n; y=cy-L*0.7 + L*1.0*t
        w=Wd*math.sin(math.pi*min(1,t*1.05))*0.5 + Wd*0.15
        mantle.append((cx+w, y))
    for i in range(n+1):
        t=1-i/n; y=cy-L*0.7 + L*1.0*t
        w=Wd*math.sin(math.pi*min(1,t*1.05))*0.5 + Wd*0.15
        mantle.append((cx-w, y))
    mask=poly_mask(mantle)
    add_body_glow(c, mask, glow, alpha=70, blur=55)
    # fins at top
    fp=[(cx, cy-L*0.72),(cx+Wd*0.9, cy-L*0.5),(cx, cy-L*0.4)]
    c.alpha_composite(clip_grad(poly_mask(fp), mix(top,(255,255,255),0.1), bot))
    fp2=[(cx, cy-L*0.72),(cx-Wd*0.9, cy-L*0.5),(cx, cy-L*0.4)]
    c.alpha_composite(clip_grad(poly_mask(fp2), mix(top,(255,255,255),0.1), bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # arms
    td=ImageDraw.Draw(c)
    base=cy+L*0.3
    narm=spec.get("arms",8)
    for i in range(narm):
        t=i/(narm-1)
        spread=(t-0.5)*Wd*1.7
        pts=[]
        for k in range(18):
            kt=k/17
            yy=base + L*(0.7+0.5*abs(t-0.5))*kt
            xx=cx+spread*(0.3+kt) + 20*math.sin(kt*4+i)
            pts.append((xx*SS,yy*SS))
        w=int((7-4*kt)*SS)
        td.line(pts, fill=rgb(mix(top,bot,0.3))+(220,), width=max(int(3*SS),int(6*SS-i)))
    # two long tentacles (squid)
    if spec.get("tentacles",True):
        for s in (-1,1):
            pts=[]
            for k in range(26):
                kt=k/25; yy=base+L*1.6*kt; xx=cx+s*Wd*0.3+30*math.sin(kt*3)
                pts.append((xx*SS,yy*SS))
            td.line(pts, fill=rgb(mix(top,bot,0.4))+(210,), width=int(4*SS))
            # club end
            ex,ey=pts[-1]
            td.ellipse([ex-8*SS,ey-14*SS,ex+8*SS,ey+14*SS], fill=rgb(mix(top,bot,0.4))+(220,))
    # web (vampire squid)
    if spec.get("web"):
        webpts=[(cx-Wd*1.2, base+L*0.2),(cx, base+L*0.9),(cx+Wd*1.2, base+L*0.2)]
        wm=poly_mask(webpts).filter(ImageFilter.GaussianBlur(4*SS))
        solid=Image.new("RGBA",c.size,rgb(mix(bot,(0,0,0),0.2))+(255,))
        c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), wm.point(lambda v: clampi(v*0.6))))
    # big eye
    eye(c, cx+Wd*0.5, cy-L*0.05, spec.get("eyeR",22), glow=spec.get("eyeglow",(120,200,255)))
    return finalize(c)

def draw_dumbo(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.44
    R=spec.get("R",150)
    top=spec.get("top",(220,150,170)); bot=spec.get("bot",(140,70,100))
    glow=spec.get("glow",(230,160,180))
    mask=ellipse_mask(cx,cy,R,R*1.05)
    add_body_glow(c, mask, glow, alpha=75, blur=55)
    # ear fins
    for s in (-1,1):
        ep=[(cx+s*R*0.7, cy-R*0.5),(cx+s*R*1.6, cy-R*0.9),(cx+s*R*1.5,cy-R*0.2),(cx+s*R*0.8,cy-R*0.1)]
        c.alpha_composite(clip_grad(poly_mask(ep), mix(top,(255,255,255),0.1), bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # arms webbed skirt
    td=ImageDraw.Draw(c)
    skirt=[(cx-R, cy+R*0.4)]
    n=8
    for i in range(n+1):
        x=cx-R + 2*R*i/n
        y=cy+R*(0.9 + 0.25*math.sin(i*1.7))
        skirt.append((x,y))
    skirt.append((cx+R, cy+R*0.4))
    c.alpha_composite(clip_grad(poly_mask(skirt), mix(top,bot,0.4), bot))
    eye(c, cx-R*0.3, cy-R*0.1, 16)
    eye(c, cx+R*0.3, cy-R*0.1, 16)
    return finalize(c)

# ---- turtle -------------------------------------------------------------------

def draw_turtle(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    R=spec.get("R",180)
    top=spec.get("top",(90,150,120)); bot=spec.get("bot",(35,80,70))
    glow=spec.get("glow",(90,180,150))
    shell=ellipse_mask(cx,cy,R,R*0.8)
    add_body_glow(c, shell, glow, alpha=55, blur=50)
    # flippers
    for (dx,dy,sx,sy,ang) in [(-R*0.9,-R*0.2,120,60,-0.5),(-R*0.7,R*0.5,110,55,0.4),(R*0.8,-R*0.2,120,55,0.5),(R*0.6,R*0.5,100,50,-0.4)]:
        fp=[(cx+dx,cy+dy),(cx+dx-sx*math.cos(ang),cy+dy-sy),(cx+dx-sx,cy+dy+sy*0.5),(cx+dx*0.7,cy+dy+sy*0.4)]
        c.alpha_composite(clip_grad(poly_mask(fp), mix(top,bot,0.4), bot))
    # head
    hd=ellipse_mask(cx+R*0.95,cy,R*0.28,R*0.24)
    c.alpha_composite(clip_grad(hd, top, bot))
    # shell
    c.alpha_composite(clip_grad(shell, top, bot))
    # scutes
    sd=ImageDraw.Draw(c)
    for i in range(-2,3):
        for j in range(-1,2):
            x=cx+i*R*0.42; y=cy+j*R*0.45
            sd.ellipse([(x-R*0.18)*SS,(y-R*0.16)*SS,(x+R*0.18)*SS,(y+R*0.16)*SS], outline=rgb(mix(bot,(0,0,0),0.3))+(130,), width=int(3*SS))
    eye(c, cx+R*1.02, cy-R*0.06, 9)
    return finalize(c)

# ---- eel (long sinuous) -------------------------------------------------------

def draw_eel(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    L=spec.get("L",760); H=spec.get("H",46)
    top=spec.get("top",(120,140,120)); bot=spec.get("bot",(45,60,55))
    glow=spec.get("glow",(120,170,140))
    # sinuous centerline
    x0=cx-L/2
    top_pts=[]; bot_pts=[]
    n=60
    for i in range(n+1):
        t=i/n; x=x0+L*t
        yc=cy + math.sin(t*math.pi*2.2)*H*1.3
        h=H*(1.0-0.7*t)  # taper to whip tail
        if spec.get("head_big") and t>0.85:
            h=H*(1.0+ (t-0.85)*6)
        top_pts.append((x, yc-h))
        bot_pts.append((x, yc+h))
    pts=top_pts + bot_pts[::-1]
    mask=poly_mask(pts)
    add_body_glow(c, mask, glow, alpha=60, blur=50)
    c.alpha_composite(clip_grad(mask, top, bot))
    # beak (snipe eel) or big mouth
    hx=x0+L; hy=cy + math.sin(1*math.pi*2.2)*H*1.3
    if spec.get("beak"):
        d=ImageDraw.Draw(c)
        d.line([(hx*SS,(hy-6)*SS),((hx+120)*SS,(hy-30)*SS)], fill=rgb(bot)+(255,), width=int(5*SS))
        d.line([(hx*SS,(hy+6)*SS),((hx+120)*SS,(hy+30)*SS)], fill=rgb(bot)+(255,), width=int(5*SS))
    eye(c, hx-14, hy-8, 9)
    return finalize(c)

# ---- gulper (pelican eel) -----------------------------------------------------

def draw_gulper(spec):
    c=new_canvas()
    cx,cy=CW*0.42,CH*0.4
    top=(40,30,55); bot=(15,10,25); glow=(120,60,160)
    # huge mouth (triangle) opening right
    mouth=[(cx-40, cy-150),(cx+300, cy-30),(cx+300, cy+40),(cx-40, cy+140)]
    mask=poly_mask(mouth)
    add_body_glow(c, mask, glow, alpha=70, blur=55)
    c.alpha_composite(clip_grad(mask, top, bot))
    # lower jaw pouch
    pouch=[(cx-40, cy+140),(cx+180, cy+120),(cx+300, cy+40),(cx-30, cy+40)]
    c.alpha_composite(clip_grad(poly_mask(pouch), mix(top,(90,50,110),0.5), bot))
    # whip tail
    d=ImageDraw.Draw(c)
    pts=[]
    for k in range(40):
        kt=k/39; xx=cx-40 - 520*kt; yy=cy-40 + 120*math.sin(kt*3)
        pts.append((xx*SS,yy*SS))
    d.line(pts, fill=rgb(bot)+(230,), width=int(5*SS))
    # glowing tail tip
    ex,ey=pts[-1]
    g=soft_glow(c.size, lambda dd: dd.ellipse([ex-20,ey-20,ex+20,ey+20],fill=255),(230,120,255),blur=14,alpha=255)
    c.alpha_composite(g)
    eye(c, cx+30, cy-10, 10)
    return finalize(c)

# ---- anglerfish ---------------------------------------------------------------

def draw_angler(spec):
    c=new_canvas()
    cx,cy=CW*0.52,CH*0.55
    R=spec.get("R",180)
    top=(55,55,70); bot=(18,18,28); glow=(70,90,140)
    mask=ellipse_mask(cx,cy,R*1.1,R)
    add_body_glow(c, mask, glow, alpha=60, blur=55)
    # tail
    tp=[(cx-R*1.0,cy),(cx-R*1.6,cy-R*0.5),(cx-R*1.5,cy),(cx-R*1.6,cy+R*0.5)]
    c.alpha_composite(clip_grad(poly_mask(tp), mix(top,bot,0.4), bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # huge jaw with teeth
    d=ImageDraw.Draw(c)
    mouth=[(cx+R*0.2, cy+R*0.1),(cx+R*1.15, cy-R*0.15),(cx+R*1.15, cy+R*0.15),(cx+R*0.2,cy+R*0.55)]
    c.alpha_composite(clip_grad(poly_mask(mouth), (25,25,35), (8,8,14)))
    # teeth
    for i in range(9):
        t=i/8
        tx=cx+R*0.25 + R*0.85*t
        d.polygon([(tx*SS,(cy-R*0.05)*SS),((tx-7)*SS,(cy+R*0.2)*SS),((tx+7)*SS,(cy+R*0.2)*SS)], fill=(235,240,248,240))
        d.polygon([(tx*SS,(cy+R*0.5)*SS),((tx-7)*SS,(cy+R*0.28)*SS),((tx+7)*SS,(cy+R*0.28)*SS)], fill=(235,240,248,240))
    # illicium + lure
    d.line([((cx+R*0.1)*SS,(cy-R*0.85)*SS),((cx+R*0.5)*SS,(cy-R*1.35)*SS)], fill=rgb(bot)+(255,), width=int(5*SS))
    lx,ly=cx+R*0.55, cy-R*1.4
    g=soft_glow(c.size, lambda dd: dd.ellipse([lx*SS-26,ly*SS-26,lx*SS+26,ly*SS+26],fill=255),(160,240,255),blur=16,alpha=255)
    c.alpha_composite(g)
    d.ellipse([lx*SS-14,ly*SS-14,lx*SS+14,ly*SS+14], fill=(220,250,255,255))
    eye(c, cx+R*0.35, cy-R*0.3, 12, glow=(150,220,255))
    return finalize(c)

# ---- dragonfish ---------------------------------------------------------------

def draw_dragonfish(spec):
    s=dict(L=560,H=120,top=(35,40,55),bot=(12,14,22),glow=(90,60,140),tail="point",dorsal="low",teeth=6,head=1.1)
    c=draw_fish_base_for_dragon(s)
    return c

def draw_fish_base_for_dragon(spec):
    img=draw_fish(spec)
    # add chin barbel with glowing tip + row of photophores
    c=img.convert("RGBA").resize((BW,BH), Image.LANCZOS)
    cx,cy=CW*0.5,CH*0.52
    L=spec["L"]; H=spec["H"]
    d=ImageDraw.Draw(c)
    bx,by=cx+L*0.34, cy+H*0.4
    pts=[(bx*SS,by*SS)]
    for k in range(14):
        kt=k/13; xx=bx-20*kt; yy=by+H*1.6*kt
        pts.append((xx*SS,yy*SS))
    d.line(pts, fill=rgb(spec["bot"])+(255,), width=int(3*SS))
    ex,ey=pts[-1]
    g=soft_glow(c.size, lambda dd: dd.ellipse([ex-16,ey-16,ex+16,ey+16],fill=255),(150,220,255),blur=12,alpha=255)
    c.alpha_composite(g)
    dots=[(cx-L*0.3+ i*L*0.62/8, cy+H*0.42, 5) for i in range(9)]
    photophores(c, dots, (150,220,255))
    return finalize(c)

# ---- barreleye ----------------------------------------------------------------

def draw_barreleye(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.52
    L=440; H=170
    top=(60,90,110); bot=(20,35,50); glow=(90,150,180)
    body=fish_body_pts(cx,cy,L,H,1.0)
    mask=poly_mask(body)
    add_body_glow(c, mask, glow, alpha=55, blur=50)
    # tail
    tp=[(cx-L/2+10,cy),(cx-L/2-90,cy-70),(cx-L/2-60,cy),(cx-L/2-90,cy+70)]
    c.alpha_composite(clip_grad(poly_mask(tp), mix(top,bot,0.3), bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # transparent dome head
    dome=ellipse_mask(cx+L*0.28, cy-H*0.1, L*0.26, H*0.5)
    dm=dome.filter(ImageFilter.GaussianBlur(3*SS)).point(lambda v: clampi(v*0.5))
    solid=Image.new("RGBA",c.size,(180,220,235,255))
    c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), dm))
    d=ImageDraw.Draw(c)
    d.ellipse([(cx+L*0.05)*SS,(cy-H*0.55)*SS,(cx+L*0.5)*SS,(cy+H*0.1)*SS], outline=(200,230,245,150), width=int(3*SS))
    # tubular green eyes looking up
    for dx in (-L*0.06, L*0.06):
        ex=cx+L*0.2+dx
        g=soft_glow(c.size, lambda dd,ex=ex: dd.ellipse([ex*SS-24,(cy-H*0.15)*SS-24,ex*SS+24,(cy-H*0.15)*SS+24],fill=255),(120,240,150),blur=12,alpha=230)
        c.alpha_composite(g)
        d.ellipse([ex*SS-18,(cy-H*0.2)*SS-18,ex*SS+18,(cy-H*0.2)*SS+18], fill=(140,240,150,255))
        d.ellipse([ex*SS-8,(cy-H*0.28)*SS-8,ex*SS+8,(cy-H*0.28)*SS+8], fill=(20,40,25,255))
    return finalize(c)

# ---- hatchetfish --------------------------------------------------------------

def draw_hatchet(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.48
    top=(200,210,225); bot=(90,110,140); glow=(150,190,230)
    # deep laterally-flat body
    body=[(cx-140,cy-40),(cx+40,cy-150),(cx+150,cy-30),(cx+150,cy+30),(cx+40,cy+60),(cx-90,cy+150),(cx-160,cy+40)]
    mask=poly_mask(body)
    add_body_glow(c, mask, glow, alpha=70, blur=50)
    # tail
    tp=[(cx-140,cy),(cx-230,cy-60),(cx-200,cy),(cx-230,cy+60)]
    c.alpha_composite(clip_grad(poly_mask(tp), mix(top,bot,0.4), bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # silvery highlight
    hm=mask.filter(ImageFilter.GaussianBlur(4*SS)).point(lambda v: clampi(v*0.4))
    solid=Image.new("RGBA",c.size,(230,240,250,255))
    c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), hm))
    # belly photophores
    dots=[(cx-70+ i*30, cy+120, 6) for i in range(6)]
    photophores(c, dots, (150,230,255))
    # big upward eye
    eye(c, cx+80, cy-40, 22, glow=(150,220,255))
    return finalize(c)

# ---- mola (sunfish) -----------------------------------------------------------

def draw_mola(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    R=200
    top=(150,165,185); bot=(70,90,115); glow=(120,160,200)
    body=ellipse_pts(cx,cy,R*1.05,R,64)
    mask=poly_mask(body)
    add_body_glow(c, mask, glow, alpha=55, blur=55)
    # tall dorsal + anal fins
    dp=[(cx+R*0.1,cy-R*0.7),(cx+R*0.25,cy-R*1.5),(cx+R*0.5,cy-R*0.5)]
    c.alpha_composite(clip_grad(poly_mask(dp), top, bot))
    ap=[(cx+R*0.1,cy+R*0.7),(cx+R*0.25,cy+R*1.5),(cx+R*0.5,cy+R*0.5)]
    c.alpha_composite(clip_grad(poly_mask(ap), top, bot))
    c.alpha_composite(clip_grad(mask, top, bot))
    # clavus (rudder tail)
    cp=[(cx-R*1.0,cy-R*0.5),(cx-R*1.3,cy),(cx-R*1.0,cy+R*0.5)]
    c.alpha_composite(clip_grad(poly_mask(cp), mix(top,bot,0.5), bot))
    # texture rings
    d=ImageDraw.Draw(c)
    d.ellipse([(cx-R*0.6)*SS,(cy-R*0.55)*SS,(cx+R*0.6)*SS,(cy+R*0.55)*SS], outline=rgb(mix(bot,(0,0,0),0.2))+(120,), width=int(3*SS))
    eye(c, cx+R*0.55, cy-R*0.12, 16)
    d.arc([(cx+R*0.5)*SS,(cy+R*0.0)*SS,(cx+R*0.9)*SS,(cy+R*0.25)*SS],0,80,fill=(20,28,40,200),width=int(4*SS))
    return finalize(c)

# ---- blobfish -----------------------------------------------------------------

def draw_blob(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.55
    top=(210,190,195); bot=(150,120,135); glow=(200,160,170)
    body=[(cx-190,cy+60),(cx-120,cy-70),(cx+30,cy-110),(cx+170,cy-40),(cx+200,cy+70),(cx+120,cy+120),(cx-90,cy+120)]
    mask=poly_mask(body)
    add_body_glow(c, mask, glow, alpha=55, blur=55)
    c.alpha_composite(clip_grad(mask, top, bot))
    # drooping nose
    d=ImageDraw.Draw(c)
    nose=[(cx+120,cy+10),(cx+230,cy+40),(cx+150,cy+80)]
    c.alpha_composite(clip_grad(poly_mask(nose), mix(top,bot,0.3), bot))
    # frown mouth
    d.arc([(cx-40)*SS,(cy+30)*SS,(cx+120)*SS,(cy+130)*SS],200,340,fill=(90,60,70,220),width=int(6*SS))
    eye(c, cx+40, cy-10, 16)
    eye(c, cx+120, cy-5, 14)
    return finalize(c)

# ---- isopod / amphipod --------------------------------------------------------

def draw_isopod(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    L=spec.get("L",420); H=spec.get("H",150)
    top=spec.get("top",(180,170,150)); bot=spec.get("bot",(110,95,75)); glow=spec.get("glow",(180,170,140))
    mask=ellipse_mask(cx,cy,L*0.5,H*0.5)
    add_body_glow(c, mask, glow, alpha=55, blur=50)
    c.alpha_composite(clip_grad(mask, top, bot))
    d=ImageDraw.Draw(c)
    # segments
    for i in range(-3,4):
        x=cx+i*L*0.11
        d.line([(x*SS,(cy-H*0.45)*SS),(x*SS,(cy+H*0.45)*SS)], fill=rgb(mix(bot,(0,0,0),0.25))+(150,), width=int(3*SS))
    # legs
    for i in range(-3,4):
        x=cx+i*L*0.11
        for s in (-1,1):
            d.line([(x*SS,(cy+s*H*0.4)*SS),((x-20)*SS,(cy+s*H*0.8)*SS)], fill=rgb(bot)+(220,), width=int(3*SS))
    # antennae
    d.line([((cx+L*0.45)*SS,(cy-H*0.2)*SS),((cx+L*0.75)*SS,(cy-H*0.6)*SS)], fill=rgb(bot)+(230,), width=int(4*SS))
    d.line([((cx+L*0.45)*SS,(cy+H*0.05)*SS),((cx+L*0.78)*SS,(cy-H*0.2)*SS)], fill=rgb(bot)+(230,), width=int(4*SS))
    # tail fan
    fan=[(cx-L*0.45,cy-H*0.3),(cx-L*0.62,cy),(cx-L*0.45,cy+H*0.3)]
    c.alpha_composite(clip_grad(poly_mask(fan), mix(top,bot,0.4), bot))
    eye(c, cx+L*0.35, cy-H*0.18, 10)
    eye(c, cx+L*0.35, cy+H*0.02, 10)
    return finalize(c)

def draw_amphipod(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    top=(220,200,170); bot=(150,120,90); glow=(210,190,150)
    # curved comma body
    pts_top=[]; pts_bot=[]
    n=30
    for i in range(n+1):
        t=i/n; a=math.pi*0.15 + math.pi*0.7*t
        r=170
        x=cx-90 + r*math.cos(a); y=cy-40 + r*math.sin(a)
        h=34*math.sin(math.pi*t)+8
        pts_top.append((x, y-h)); pts_bot.append((x,y+h))
    mask=poly_mask(pts_top+pts_bot[::-1])
    add_body_glow(c, mask, glow, alpha=55, blur=45)
    c.alpha_composite(clip_grad(mask, top, bot))
    d=ImageDraw.Draw(c)
    # many legs
    for i in range(2,n-2,2):
        x,y=pts_bot[i]
        d.line([(x*SS,y*SS),((x-10)*SS,(y+70)*SS)], fill=rgb(bot)+(220,), width=int(3*SS))
    # antennae at head (first point)
    hx,hy=pts_top[0]
    d.line([(hx*SS,hy*SS),((hx+120)*SS,(hy-40)*SS)], fill=rgb(bot)+(230,), width=int(4*SS))
    d.line([(hx*SS,(hy+20)*SS),((hx+130)*SS,(hy+10)*SS)], fill=rgb(bot)+(230,), width=int(4*SS))
    eye(c, hx+10, hy+2, 8)
    return finalize(c)

# ---- crab (yeti) --------------------------------------------------------------

def draw_crab(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    top=(230,225,215); bot=(160,150,135); glow=(220,215,200)
    shell=ellipse_mask(cx,cy,150,95)
    add_body_glow(c, shell, glow, alpha=50, blur=50)
    d=ImageDraw.Draw(c)
    # legs
    for s in (-1,1):
        for i in range(4):
            a=0.5+ i*0.35
            x1=cx+s*120; y1=cy-20+i*24
            x2=x1+s*140*math.cos(a); y2=y1+120*math.sin(a)
            d.line([(x1*SS,y1*SS),((x1+s*70)*SS,(y1+40)*SS),(x2*SS,y2*SS)], fill=rgb(bot)+(235,), width=int(6*SS), joint="curve")
    # claws (hairy)
    for s in (-1,1):
        clawx=cx+s*150
        c.alpha_composite(clip_grad(ellipse_mask(clawx, cy+40, 55, 35), top, bot))
        # setae hairs
        for h in range(10):
            hx=clawx-40+h*9;
            d.line([(hx*SS,(cy+20)*SS),((hx+ s*4)*SS,(cy-20)*SS)], fill=(240,238,230,200), width=int(2*SS))
    c.alpha_composite(clip_grad(shell, top, bot))
    eye(c, cx-30, cy-40, 9); eye(c, cx+30, cy-40, 9)
    return finalize(c)

# ---- sea spider ---------------------------------------------------------------

def draw_seaspider(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    top=(200,175,180); bot=(120,90,105); glow=(190,150,170)
    d=ImageDraw.Draw(c)
    # tiny body
    c.alpha_composite(clip_grad(ellipse_mask(cx,cy,40,26), top, bot))
    add_body_glow(c, ellipse_mask(cx,cy,40,26), glow, alpha=45, blur=40)
    # 8 very long legs
    for s in (-1,1):
        for i in range(4):
            a=0.3+i*0.4
            x1=cx+s*30; y1=cy-15+i*10
            mx=x1+s*140*math.cos(a); my=y1-40+ i*20
            ex=x1+s*250*math.cos(a*0.7); ey=cy+180
            d.line([(x1*SS,y1*SS),(mx*SS,my*SS),(ex*SS,ey*SS)], fill=rgb(bot)+(230,), width=int(4*SS), joint="curve")
    d.line([(cx*SS,(cy+10)*SS),(cx*SS,(cy+90)*SS)], fill=rgb(bot)+(220,), width=int(4*SS))  # proboscis
    eye(c, cx, cy-8, 7)
    return finalize(c)

# ---- tripod fish --------------------------------------------------------------

def draw_tripod(spec):
    s=dict(L=460,H=110,top=(120,120,140),bot=(45,50,70),glow=(90,120,160),tail="fork",dorsal="low")
    img=draw_fish(s).resize((BW,BH), Image.LANCZOS)
    c=img.convert("RGBA")
    cx,cy=CW*0.5,CH*0.52
    d=ImageDraw.Draw(c)
    # long stilt fin rays down
    for (bx) in (cx-120, cx+40):
        d.line([(bx*SS,(cy+40)*SS),((bx-20)*SS,(cy+300)*SS)], fill=rgb((60,65,85))+(240,), width=int(4*SS))
    d.line([((cx-260)*SS,(cy)*SS),((cx-300)*SS,(cy+300)*SS)], fill=rgb((60,65,85))+(240,), width=int(4*SS))  # tail ray
    # long pectoral feelers up
    d.line([((cx+120)*SS,(cy-20)*SS),((cx+240)*SS,(cy-160)*SS)], fill=rgb((60,65,85))+(230,), width=int(3*SS))
    return finalize(c)

# ---- grenadier (rattail) already fish; sea pig -------------------------------

def draw_seapig(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.52
    top=spec.get("top",(240,210,200)); bot=spec.get("bot",(190,150,150)); glow=spec.get("glow",(230,190,190))
    body=ellipse_pts(cx,cy,180,120,64)
    mask=poly_mask(body)
    add_body_glow(c, mask, glow, alpha=55, blur=50)
    c.alpha_composite(clip_grad(mask, top, bot))
    d=ImageDraw.Draw(c)
    # tube feet legs (podia)
    for i in range(5):
        x=cx-120+ i*60
        d.line([(x*SS,(cy+100)*SS),(x*SS,(cy+190)*SS)], fill=rgb(mix(top,bot,0.4))+(240,), width=int(12*SS))
        d.ellipse([(x-14)*SS,(cy+180)*SS,(x+14)*SS,(cy+210)*SS], fill=rgb(mix(top,bot,0.4))+(240,))
    # dorsal papillae (antennae-like)
    for x in (cx-90,cx-40,cx+40,cx+90):
        d.line([(x*SS,(cy-100)*SS),(x*SS,(cy-170)*SS)], fill=rgb(mix(top,bot,0.3))+(230,), width=int(7*SS))
    # translucent sheen
    hm=ellipse_mask(cx-40,cy-30,90,55).filter(ImageFilter.GaussianBlur(10*SS)).point(lambda v: clampi(v*0.4))
    solid=Image.new("RGBA",c.size,(255,240,235,255))
    c.alpha_composite(Image.composite(solid, Image.new("RGBA",c.size,(0,0,0,0)), hm))
    return finalize(c)

# ---- tube worm ----------------------------------------------------------------

def draw_tubeworm(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.55
    d=ImageDraw.Draw(c)
    # several white tubes with red plumes
    tubes=[(cx-150,320,240),(cx-40,360,300),(cx+90,330,260),(cx+200,300,220)]
    for (x,base_y,length) in tubes:
        top_y=cy-length*0.5
        # tube
        tm=poly_mask([(x-26,cy+180),(x-20,top_y),(x+20,top_y),(x+26,cy+180)])
        add_body_glow(c, tm, (120,160,180), alpha=35, blur=30)
        c.alpha_composite(clip_grad(tm,(235,238,242),(150,160,175)))
        # red plume
        pm=ellipse_mask(x, top_y-30, 34, 44)
        add_body_glow(c, pm, (255,70,70), alpha=90, blur=30)
        c.alpha_composite(clip_grad(pm,(255,90,90),(180,20,30)))
        for h in range(7):
            hx=x-28+h*9
            d.line([(hx*SS,(top_y-70)*SS),(hx*SS,(top_y+10)*SS)], fill=(255,120,120,220), width=int(3*SS))
    return finalize(c)

# ---- snailfish ----------------------------------------------------------------

def draw_snailfish(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    top=(245,215,225); bot=(205,165,190); glow=(240,200,220)
    # tadpole body big head thin tail
    pts_top=[]; pts_bot=[]
    n=40; L=560
    x0=cx-L*0.4
    for i in range(n+1):
        t=i/n; x=x0+L*t
        h=110*math.exp(-((t-0.25)**2)/0.03)*0.5 + 20*(1-t)
        pts_top.append((x,cy-h)); pts_bot.append((x,cy+h))
    mask=poly_mask(pts_top+pts_bot[::-1])
    add_body_glow(c, mask, glow, alpha=60, blur=45)
    body=clip_grad(mask, top, bot)
    body.putalpha(body.getchannel("A").point(lambda v: clampi(v*0.9)))
    c.alpha_composite(body)
    # translucent fin fringe along tail
    d=ImageDraw.Draw(c)
    eye(c, x0+L*0.3, cy-20, 10)
    return finalize(c)

# ---- xenophyophore (giant single cell) ---------------------------------------

def draw_xeno(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.5
    top=(200,190,170); bot=(120,110,90); glow=(180,170,150)
    # crumpled rosette: overlapping lobes
    import math as _m
    for i in range(9):
        a=2*_m.pi*i/9
        x=cx+120*_m.cos(a); y=cy+100*_m.sin(a)
        m=ellipse_mask(x,y,90,70)
        c.alpha_composite(clip_grad(m, top, bot))
    add_body_glow(c, ellipse_mask(cx,cy,150,130), glow, alpha=40, blur=55)
    c.alpha_composite(clip_grad(ellipse_mask(cx,cy,120,100), mix(top,(255,255,255),0.1), bot))
    d=ImageDraw.Draw(c)
    for i in range(24):
        a=2*_m.pi*i/24
        x1=cx+70*_m.cos(a); y1=cy+60*_m.sin(a)
        x2=cx+150*_m.cos(a); y2=cy+130*_m.sin(a)
        d.line([(x1*SS,y1*SS),(x2*SS,y2*SS)], fill=rgb(mix(bot,(0,0,0),0.2))+(120,), width=int(2*SS))
    return finalize(c)

# ---- man o war ----------------------------------------------------------------

def draw_manowar(spec):
    c=new_canvas()
    cx,cy=CW*0.5,CH*0.3
    top=(180,170,230); bot=(120,110,190); glow=(170,150,230)
    # float (gas bladder) with crest
    float_m=poly_mask(ellipse_pts(cx,cy,180,70,64,math.pi,2*math.pi)+[(cx+180,cy),(cx-180,cy)])
    add_body_glow(c, float_m, glow, alpha=70, blur=45)
    fb=clip_grad(float_m, top, bot);
    c.alpha_composite(fb)
    # crest
    crest=[(cx-120,cy-40),(cx-20,cy-140),(cx+40,cy-120),(cx+120,cy-40)]
    c.alpha_composite(clip_grad(poly_mask(crest), mix(top,(255,120,180),0.4), bot))
    # tentacles
    d=ImageDraw.Draw(c)
    for i in range(12):
        x=cx-140+ i*26
        pts=[]
        for k in range(26):
            kt=k/25; yy=cy+30+ (300+ i*30)*kt; xx=x+ 26*math.sin(kt*4+i)
            pts.append((xx*SS,yy*SS))
        col=(150,180,255) if i%2 else (200,150,230)
        d.line(pts, fill=col+(150,), width=int(2.2*SS))
    # rim sheen
    d.arc([(cx-180)*SS,(cy-70)*SS,(cx+180)*SS,(cy+70)*SS],180,360,fill=(240,230,255,180),width=int(4*SS))
    return finalize(c)

# ============================================================ ROSTER + DISPATCH

ROSTER = {
 # sunlight
 "dolphin":       lambda: draw_cetacean(dict(L=640,H=180,top=(150,170,190),bot=(60,80,110),glow=(140,180,220),dorsal=True)),
 "sea_turtle":    lambda: draw_turtle(dict(R=180)),
 "great_white":   lambda: draw_shark(dict(L=640,H=200,top=(150,158,168),bot=(60,72,88))),
 "sailfish":      lambda: draw_fish(dict(L=600,H=150,top=(70,110,170),bot=(25,45,80),glow=(80,140,210),dorsal="sail",tail="fork",bill=150,belly=0.9,eyeR=13)),
 "manta":         lambda: draw_ray(dict(W=620,H=170,top=(60,90,130),bot=(18,32,55),glow=(70,130,190),horns=True,spots=True)),
 "moon_jelly":    lambda: draw_jelly(dict(R=160,top=(200,225,255),bot=(120,160,220),glow=(150,200,255),oral=True,tentacles=26)),
 "man_o_war":     lambda: draw_manowar(dict()),
 "herring":       lambda: draw_fish(dict(L=420,H=110,top=(190,205,220),bot=(90,115,150),glow=(150,190,220),tail="fork",dorsal="low",eyeR=12)),
 # twilight
 "lanternfish":   lambda: draw_fish(dict(L=360,H=110,top=(70,90,120),bot=(20,30,50),glow=(90,150,210),tail="fork",dorsal="low",dots=8,dotcol=(150,230,255),eyeR=15,eyeglow=(150,220,255))),
 "hatchetfish":   lambda: draw_hatchet(dict()),
 "vampire_squid": lambda: draw_squid(dict(L=300,Wd=150,top=(150,50,70),bot=(70,15,30),glow=(200,60,90),arms=8,tentacles=False,web=True,eyeglow=(120,200,255),eyeR=24)),
 "cookiecutter":  lambda: draw_shark(dict(L=440,H=110,top=(90,95,110),bot=(35,42,58),glow=(120,150,190))),
 "sunfish":       lambda: draw_mola(dict()),
 "giant_squid":   lambda: draw_squid(dict(L=360,Wd=130,top=(215,120,110),bot=(120,40,50),glow=(230,110,110),arms=8,tentacles=True,eyeR=26,eyeglow=(120,210,255))),
 "snipe_eel":     lambda: draw_eel(dict(L=780,H=30,top=(110,120,110),bot=(45,55,55),glow=(120,160,140),beak=True)),
 "blobfish":      lambda: draw_blob(dict()),
 # midnight
 "anglerfish":    lambda: draw_angler(dict(R=180)),
 "gulper_eel":    lambda: draw_gulper(dict()),
 "sperm_whale":   lambda: draw_cetacean(dict(L=680,H=200,top=(95,100,115),bot=(38,44,58),glow=(90,120,150),dorsal=False,square=True,eyeR=11)),
 "giant_isopod":  lambda: draw_isopod(dict(L=440,H=160,top=(175,168,148),bot=(105,92,72),glow=(170,165,135))),
 "dumbo_octopus": lambda: draw_dumbo(dict(R=150)),
 "fangtooth":     lambda: draw_fish(dict(L=380,H=170,top=(55,58,72),bot=(18,20,30),glow=(70,80,130),tail="fork",dorsal="tall",teeth=5,head=1.25,eyeR=12)),
 "barreleye":     lambda: draw_barreleye(dict()),
 "colossal_squid":lambda: draw_squid(dict(L=380,Wd=160,top=(190,150,150),bot=(90,55,65),glow=(200,140,150),arms=8,tentacles=True,eyeR=30,eyeglow=(150,220,255))),
 "dragonfish":    lambda: draw_dragonfish(dict()),
 # abyssal
 "tripod_fish":   lambda: draw_tripod(dict()),
 "sea_pig":       lambda: draw_seapig(dict()),
 "grenadier":     lambda: draw_fish(dict(L=620,H=150,top=(120,120,140),bot=(50,54,74),glow=(90,120,160),tail="point",dorsal="low",head=1.35,belly=0.85,eyeR=14)),
 "atolla_jelly":  lambda: draw_jelly(dict(R=150,top=(230,90,90),bot=(120,20,35),glow=(240,80,90),crown=True,longtent=True,tentacles=20)),
 "sea_spider":    lambda: draw_seaspider(dict()),
 "tube_worm":     lambda: draw_tubeworm(dict()),
 "yeti_crab":     lambda: draw_crab(dict()),
 # hadal
 "snailfish":     lambda: draw_snailfish(dict()),
 "amphipod":      lambda: draw_amphipod(dict()),
 "hadal_cucumber":lambda: draw_seapig(dict(top=(200,215,225),bot=(150,175,195),glow=(180,210,230))),
 "xenophyophore": lambda: draw_xeno(dict()),
 # new (v2 expedition)
 "whale_shark":   lambda: draw_shark(dict(L=680,H=210,top=(90,110,135),bot=(35,48,68),glow=(90,130,180))),
 "orca":          lambda: draw_cetacean(dict(L=660,H=200,top=(35,38,46),bot=(12,13,18),glow=(90,110,140),dorsal=True,patch=True)),
 "hammerhead":    lambda: draw_shark(dict(L=600,H=150,top=(130,140,155),bot=(50,62,80),glow=(110,145,185),hammer=True)),
 "nautilus":      lambda: draw_nautilus(dict(R=165,top=(245,225,200),bot=(180,120,90),glow=(230,190,150))),
 "coelacanth":    lambda: draw_fish(dict(L=560,H=190,top=(70,95,120),bot=(25,40,60),glow=(80,130,170),tail="round",dorsal="low",eyeR=15)),
 "oarfish":       lambda: draw_eel(dict(L=800,H=44,top=(200,205,220),bot=(90,105,130),glow=(150,180,220))),
 "frilled_shark": lambda: draw_eel(dict(L=760,H=52,top=(110,95,90),bot=(45,38,36),glow=(120,100,95),head_big=True)),
 "goblin_shark":  lambda: draw_shark(dict(L=600,H=150,top=(225,180,185),bot=(120,80,90),glow=(215,160,170))),
 "spider_crab":   lambda: draw_seaspider(dict()),
 "siphonophore":  lambda: draw_jelly(dict(R=120,top=(200,235,255),bot=(110,170,220),glow=(150,215,255),tentacles=30,longtent=True)),
 "comb_jelly":    lambda: draw_jelly(dict(R=140,top=(210,240,255),bot=(140,180,235),glow=(170,220,255),tentacles=12,crown=True)),
 "glass_squid":   lambda: draw_squid(dict(L=300,Wd=120,top=(200,230,245),bot=(120,160,200),glow=(170,215,245),arms=8,tentacles=True,eyeR=24,eyeglow=(150,225,255))),
 "sea_angel":     lambda: draw_jelly(dict(R=110,top=(255,200,215),bot=(200,110,140),glow=(250,170,200),tentacles=8,oral=True)),
 "giant_clam":    lambda: draw_xeno(dict()),
}

def gen_creatures():
    for slug, fn in ROSTER.items():
        name="creature_"+slug
        if not want(name): continue
        img=fn()
        img.save(os.path.join(OUT, name+".png"))
        print("  ", name)

# ============================================================ PORTRAIT CARDS

# zone index per slug (0..4) for tinting the hero card background
SLUG_ZONE = {
 "dolphin":0,"sea_turtle":0,"great_white":0,"sailfish":0,"manta":0,"moon_jelly":0,"man_o_war":0,"herring":0,
 "lanternfish":1,"hatchetfish":1,"vampire_squid":1,"cookiecutter":1,"sunfish":1,"giant_squid":1,"snipe_eel":1,"blobfish":1,
 "anglerfish":2,"gulper_eel":2,"sperm_whale":2,"giant_isopod":2,"dumbo_octopus":2,"fangtooth":2,"barreleye":2,"colossal_squid":2,"dragonfish":2,
 "tripod_fish":3,"sea_pig":3,"grenadier":3,"atolla_jelly":3,"sea_spider":3,"tube_worm":3,"yeti_crab":3,
 "snailfish":4,"amphipod":4,"hadal_cucumber":4,"xenophyophore":4,
 "whale_shark":0,"orca":0,"hammerhead":0,"giant_clam":0,"sea_angel":0,
 "nautilus":1,"coelacanth":1,"oarfish":1,"siphonophore":1,"comb_jelly":1,"glass_squid":1,
 "frilled_shark":2,"goblin_shark":2,
 "spider_crab":3,
}
CARD_TINT = [ (40,110,150),(20,70,120),(12,45,90),(8,28,66),(6,18,46) ]

def gen_portraits():
    P=1000
    for slug, fn in ROSTER.items():
        name="card_"+slug
        if not want(name): continue
        z=SLUG_ZONE.get(slug,2)
        inner=CARD_TINT[z]; outer=tuple(int(v*0.32) for v in inner)
        card=radial(P,P,inner,outer,0.5,0.4,1.25).convert("RGBA")
        d=ImageDraw.Draw(card)
        # light shafts for shallow zones
        if z<=1:
            sh=Image.new("RGBA",(P,P),(0,0,0,0)); sd=ImageDraw.Draw(sh)
            for s in range(4):
                x=120+s*260
                sd.polygon([(x,0),(x+70,0),(x-150,P),(x-260,P)], fill=(255,255,255,16))
            card.alpha_composite(sh.filter(ImageFilter.GaussianBlur(40)))
        # marine snow
        import random as _r; _r.seed(hash(slug)%9999)
        for _ in range(120):
            x=_r.randint(0,P); y=_r.randint(0,P); r=_r.randint(1,3)
            d.ellipse([x-r,y-r,x+r,y+r], fill=(220,235,245,_r.randint(12,45)))
        for _ in range(24):
            x=_r.randint(0,P); y=_r.randint(0,P); r=_r.randint(3,10)
            d.ellipse([x-r,y-r,x+r,y+r], outline=(200,235,250,45), width=2)
        # creature centered
        cr=fn().convert("RGBA")
        scale=(P*0.82)/max(cr.width,cr.height)
        cr=cr.resize((int(cr.width*scale),int(cr.height*scale)), Image.LANCZOS)
        card.alpha_composite(cr, ((P-cr.width)//2,(P-cr.height)//2))
        # vignette
        vig=Image.new("L",(P,P),0); vd=ImageDraw.Draw(vig)
        vd.ellipse([-P*0.2,-P*0.2,P*1.2,P*1.2], fill=255)
        vig=vig.filter(ImageFilter.GaussianBlur(120))
        dark=Image.new("RGBA",(P,P),(0,0,0,150))
        card.alpha_composite(Image.composite(Image.new("RGBA",(P,P),(0,0,0,0)),dark, vig))
        card.convert("RGB").save(os.path.join(OUT,name+".png"))
        print("  ",name)

# ============================================================ BACKDROPS

ZONE_COLORS = [
    ((80,170,210),(20,90,150)),    # sunlight
    ((22,80,140),(8,40,90)),       # twilight
    ((8,34,78),(3,14,40)),         # midnight
    ((4,16,44),(2,8,24)),          # abyssal
    ((3,10,30),(1,4,14)),          # hadal
]

def gen_backdrops():
    W,H=1400,2600
    for i,(top,bot) in enumerate(ZONE_COLORS):
        name=f"bg_zone{i+1}"
        if not want(name): continue
        img=vgrad(W,H,top,bot).convert("RGBA")
        d=ImageDraw.Draw(img)
        # light shafts near the top zones
        if i<=1:
            shaft=Image.new("RGBA",(W,H),(0,0,0,0))
            sd=ImageDraw.Draw(shaft)
            for s in range(6):
                x=120+ s*200
                sd.polygon([(x,0),(x+90,0),(x-140,H),(x-260,H)], fill=(255,255,255,16))
            shaft=shaft.filter(ImageFilter.GaussianBlur(40))
            img.alpha_composite(shaft)
        # marine snow specks
        import random as _r
        _r.seed(100+i)
        for _ in range(280):
            x=_r.randint(0,W); y=_r.randint(0,H); r=_r.randint(1,3)
            a=_r.randint(14,60)
            d.ellipse([x-r,y-r,x+r,y+r], fill=(220,235,245,a))
        img.convert("RGB").save(os.path.join(OUT,name+".png"))
        print("  ",name)

# ============================================================ BANNERS

def gen_banners():
    specs={
        "banner_dive": ((30,120,175),(4,20,55),(150,220,255)),
        "banner_journal": ((20,70,130),(4,14,44),(140,200,240)),
        "banner_zones": ((10,40,95),(3,10,32),(120,180,230)),
        "banner_more": ((16,54,110),(3,12,36),(130,190,235)),
    }
    W,H=1200,520
    for name,(top,bot,accent) in specs.items():
        if not want(name): continue
        img=vgrad(W,H,top,bot).convert("RGBA")
        d=ImageDraw.Draw(img)
        # light shafts
        sh=Image.new("RGBA",(W,H),(0,0,0,0)); sd=ImageDraw.Draw(sh)
        for s in range(5):
            x=100+s*260
            sd.polygon([(x,0),(x+70,0),(x-120,H),(x-220,H)], fill=(255,255,255,20))
        img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(30)))
        # bubbles
        import random as _r; _r.seed(hash(name)%1000)
        for _ in range(60):
            x=_r.randint(0,W); y=_r.randint(0,H); r=_r.randint(2,10)
            d.ellipse([x-r,y-r,x+r,y+r], outline=(200,235,250,60), width=2)
        for _ in range(120):
            x=_r.randint(0,W); y=_r.randint(0,H); r=_r.randint(1,3)
            d.ellipse([x-r,y-r,x+r,y+r], fill=(220,240,250,50))
        # glow orb bottom-right
        g=soft_glow((W,H), lambda dd: dd.ellipse([W-260,H-160,W-40,H+60],fill=255), accent, blur=70, alpha=70)
        img.alpha_composite(g)
        img.convert("RGB").save(os.path.join(OUT,name+".png"))
        print("  ",name)

# ============================================================ BIOME SCENES

BIOMES = [
    ("scene_reef",   (30,140,175), (8,60,105),  (255,150,120)),
    ("scene_kelp",   (25,110,120), (6,45,60),   (120,200,120)),
    ("scene_whalefall", (10,45,90), (3,16,40),  (200,205,215)),
    ("scene_vent",   (14,30,60),  (4,10,24),    (255,120,90)),
    ("scene_brine",  (8,26,58),   (2,9,22),     (150,220,230)),
    ("scene_trench", (5,16,40),   (1,5,14),     (120,160,220)),
]

def gen_scenes():
    W, H = 1400, 900
    for name, top, bot, accent in BIOMES:
        if not want(name):
            continue
        img = vgrad(W, H, top, bot).convert("RGBA")
        d = ImageDraw.Draw(img)
        import random as _r
        _r.seed(hash(name) % 9999)

        if name == "scene_reef":
            for i in range(26):                       # coral fans
                x = _r.randint(0, W); y = H - _r.randint(0, 260)
                h = _r.randint(90, 240)
                col = (_r.randint(200,255), _r.randint(90,160), _r.randint(90,170))
                for b in range(5):
                    d.line([(x, y), (x + _r.randint(-60, 60), y - h)], fill=col + (190,), width=_r.randint(5, 12))
        elif name == "scene_kelp":
            for i in range(22):                       # kelp stipes
                x = _r.randint(0, W)
                pts = [(x + 34 * math.sin(k / 3.0 + i), H - k * 26) for k in range(34)]
                d.line(pts, fill=(90, 170, 110, 200), width=_r.randint(7, 14))
        elif name == "scene_whalefall":
            cx, cy = W * 0.5, H * 0.66                # ribcage on the seafloor
            d.ellipse([cx-330, cy-40, cx+330, cy+90], fill=(220, 222, 228, 70))
            for i in range(11):
                t = i / 10.0
                x = cx - 300 + 600 * t
                d.arc([x-56, cy-190, x+56, cy+60], 200, 340, fill=(232, 234, 240, 225), width=11)
            d.line([(cx-330, cy+20), (cx+330, cy+20)], fill=(240, 242, 246, 220), width=9)
        elif name == "scene_vent":
            for (x, w, h) in [(W*0.28, 90, 380), (W*0.52, 130, 470), (W*0.75, 80, 320)]:
                d.polygon([(x-w, H), (x-w*0.4, H-h), (x+w*0.4, H-h), (x+w, H)], fill=(28, 24, 30, 255))
                plume = soft_glow((W, H), lambda dd, x=x, h=h: dd.ellipse(
                    [x-70, H-h-260, x+70, H-h+40], fill=255), (60, 70, 90), blur=60, alpha=150)
                img.alpha_composite(plume)
                g = soft_glow((W, H), lambda dd, x=x, h=h: dd.ellipse(
                    [x-34, H-h-30, x+34, H-h+30], fill=255), accent, blur=26, alpha=220)
                img.alpha_composite(g)
        elif name == "scene_brine":
            d.ellipse([W*0.16, H*0.60, W*0.84, H*0.96], fill=(20, 60, 80, 235))
            d.ellipse([W*0.19, H*0.62, W*0.81, H*0.94], outline=(170, 230, 240, 200), width=7)
            for i in range(9):                        # shimmering shore
                yy = H*0.60 + i*7
                d.arc([W*0.16, yy, W*0.84, yy + H*0.34], 0, 180, fill=(150, 220, 230, 60), width=3)
        else:  # scene_trench
            d.polygon([(0, H), (W*0.34, H*0.30), (W*0.42, H)], fill=(6, 12, 26, 255))
            d.polygon([(W, H), (W*0.68, H*0.24), (W*0.58, H)], fill=(5, 10, 22, 255))
            d.line([(W*0.42, H), (W*0.5, H*0.55), (W*0.58, H)], fill=(30, 50, 90, 150), width=5)

        for _ in range(220):                          # marine snow over everything
            x = _r.randint(0, W); y = _r.randint(0, H); r = _r.randint(1, 3)
            d.ellipse([x-r, y-r, x+r, y+r], fill=(225, 238, 248, _r.randint(15, 60)))
        img.convert("RGB").save(os.path.join(OUT, name + ".png"))
        print("  ", name)


# ============================================================ VESSELS

def gen_vessels():
    W, H = 900, 560
    specs = {
        "vessel_mask":        ((150, 210, 240), (60, 120, 170)),
        "vessel_scuba":       ((120, 200, 205), (40, 105, 120)),
        "vessel_bathysphere": ((225, 195, 130), (120, 90, 45)),
        "vessel_submersible": ((175, 165, 235), (80, 70, 140)),
        "vessel_fullocean":   ((240, 150, 130), (135, 60, 55)),
    }
    for name, (top, bot) in specs.items():
        if not want(name):
            continue
        c = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        cx, cy = W * 0.5, H * 0.5
        d = ImageDraw.Draw(c)

        if name == "vessel_mask":
            m = poly_mask_at(c, [(cx-150, cy-90), (cx+150, cy-90), (cx+130, cy+70), (cx-130, cy+70)], r=34)
            c.alpha_composite(clip_grad_size(m, top, bot, c.size))
            d.rounded_rectangle([cx-120, cy-64, cx+120, cy+34], radius=26, fill=(210, 240, 255, 130))
            d.line([(cx-150, cy-60), (cx-250, cy-40)], fill=rgb(bot) + (255,), width=12)
            d.line([(cx+150, cy-60), (cx+250, cy-40)], fill=rgb(bot) + (255,), width=12)
        elif name == "vessel_scuba":
            for dx in (-46, 46):                      # twin tanks
                d.rounded_rectangle([cx+dx-40, cy-150, cx+dx+40, cy+150], radius=40,
                                    fill=rgb(top) + (255,))
                d.rounded_rectangle([cx+dx-40, cy+10, cx+dx+40, cy+150], radius=40,
                                    fill=rgb(bot) + (255,))
            d.rounded_rectangle([cx-110, cy-176, cx+110, cy-140], radius=16, fill=rgb(bot) + (255,))
            d.arc([cx-150, cy-200, cx+150, cy-80], 200, 340, fill=rgb(bot) + (255,), width=12)
        elif name == "vessel_bathysphere":
            mask = ellipse_mask_at(c, cx, cy, 165, 165)
            c.alpha_composite(clip_grad_size(mask, top, bot, c.size))
            for i in range(3):                        # portholes
                d.ellipse([cx-108+i*88, cy-34, cx-40+i*88, cy+34], fill=(20, 40, 60, 255))
                d.ellipse([cx-100+i*88, cy-26, cx-48+i*88, cy+26], fill=(150, 220, 245, 220))
            d.line([(cx, cy-165), (cx, cy-260)], fill=(200, 205, 215, 255), width=10)
        elif name == "vessel_submersible":
            mask = ellipse_mask_at(c, cx, cy, 230, 110)
            c.alpha_composite(clip_grad_size(mask, top, bot, c.size))
            d.ellipse([cx+90, cy-70, cx+215, cy+55], fill=(150, 225, 250, 210))   # bubble cockpit
            d.rounded_rectangle([cx-235, cy-40, cx-150, cy+40], radius=18, fill=rgb(bot) + (255,))
            for s in (-1, 1):                          # manipulator arms
                d.line([(cx+120, cy+70), (cx+210, cy+s*30+110)], fill=rgb(bot) + (255,), width=13)
            d.ellipse([cx+150, cy+92, cx+196, cy+138], fill=(255, 245, 200, 255))  # lamp
        else:  # vessel_fullocean
            mask = ellipse_mask_at(c, cx, cy, 210, 130)
            c.alpha_composite(clip_grad_size(mask, top, bot, c.size))
            d.ellipse([cx-70, cy-72, cx+70, cy+68], fill=(30, 45, 65, 255))
            d.ellipse([cx-56, cy-58, cx+56, cy+54], fill=(160, 230, 250, 225))
            d.rounded_rectangle([cx-215, cy+60, cx+215, cy+112], radius=24, fill=rgb(bot) + (255,))
            for dx in (-130, 0, 130):
                g = soft_glow(c.size, lambda dd, dx=dx: dd.ellipse(
                    [cx+dx-26, cy+118, cx+dx+26, cy+170], fill=255), (255, 240, 190), blur=20, alpha=230)
                c.alpha_composite(g)
        c.resize((int(W * 0.8), int(H * 0.8)), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))
        print("  ", name)


def poly_mask_at(canvas, pts, r=0):
    m = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return m


def ellipse_mask_at(canvas, cx, cy, rx, ry):
    m = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(m).ellipse([cx-rx, cy-ry, cx+rx, cy+ry], fill=255)
    return m


def clip_grad_size(mask, top, bot, size):
    g = vgrad(size[0], size[1], top, bot).convert("RGBA")
    g.putalpha(mask)
    return g


# ============================================================ GUIDE BANNERS

# (id, top colour, bottom colour, accent) — palette follows the app's zones.
GUIDES_ART = [
    ("tides",         (26,86,140),  (6,26,60),   (250,210,140)),
    ("currents",      (20,96,140),  (5,30,66),   (120,210,235)),
    ("conveyor",      (12,60,110),  (3,18,44),   (150,190,255)),
    ("pressure",      (10,44,92),   (2,12,32),   (120,180,230)),
    ("light",         (30,110,165), (4,20,52),   (255,235,180)),
    ("waves",         (28,104,150), (6,32,70),   (200,235,255)),
    ("biolum",        (6,26,60),    (2,8,22),    (150,240,255)),
    ("migration",     (8,34,74),    (2,10,26),   (170,220,255)),
    ("snow",          (10,38,80),   (2,12,30),   (225,240,250)),
    ("whalefall",     (7,28,62),    (2,9,24),    (215,220,230)),
    ("chemo",         (14,30,58),   (3,10,24),   (255,130,95)),
    ("adaptpressure", (9,32,70),    (2,10,26),   (170,150,240)),
    ("gigantism",     (11,40,84),   (3,13,32),   (200,180,255)),
    ("eyes",          (6,24,56),    (2,8,20),    (140,240,170)),
    ("hunting",       (7,26,58),    (2,8,20),    (255,200,120)),
    ("unmapped",      (10,42,86),   (3,14,34),   (140,205,240)),
    ("humans",        (12,46,92),   (3,15,36),   (255,190,140)),
    ("plastic",       (14,52,96),   (3,16,38),   (255,150,160)),
    ("warming",       (30,80,110),  (8,24,48),   (255,160,120)),
    ("protect",       (12,60,100),  (3,20,44),   (140,225,180)),
]


def _snow(d, W, H, rnd, n=140):
    for _ in range(n):
        x = rnd.randint(0, W); y = rnd.randint(0, H); r = rnd.randint(1, 3)
        d.ellipse([x-r, y-r, x+r, y+r], fill=(225, 238, 248, rnd.randint(14, 52)))


def gen_guides():
    W, H = 1200, 520
    import random as _r
    for gid, top, bot, accent in GUIDES_ART:
        name = "guide_" + gid
        if not want(name):
            continue
        img = vgrad(W, H, top, bot).convert("RGBA")
        d = ImageDraw.Draw(img)
        rnd = _r.Random(hash(gid) & 0xFFFF)

        if gid == "tides":
            # Earth with two tidal bulges, the Moon, and a spring/neap strip.
            cx, cy = W * 0.36, H * 0.52
            d.ellipse([cx-190, cy-118, cx+190, cy+118], fill=(30, 90, 140, 235))   # bulged ocean
            d.ellipse([cx-120, cy-120, cx+120, cy+120], fill=(18, 52, 92, 255))    # land sphere
            d.ellipse([W*0.80-34, cy-34, W*0.80+34, cy+34], fill=(235, 232, 220, 255))  # Moon
            for k in range(9):                                                     # pull lines
                yy = cy - 80 + k * 20
                d.line([(cx+200, yy), (W*0.80-46, cy)], fill=accent + (60,), width=2)
            d.text((W*0.05, H*0.06), "", fill=accent + (255,))

            # spring vs. neap alignment schematics — two small footnote diagrams
            # along the bottom, well clear of the main Earth/Moon illustration
            # above (which bottoms out around H*0.75). Same three bodies as the
            # main scene, tiny: Sun, Earth (with axis-aligned tidal bulges), Moon.
            sun_col, moon_col = accent, (235, 232, 220)      # match main Moon
            earth_col, bulge_col = (18, 52, 92), (30, 90, 140)  # match main Earth

            def mini_sun(pt, r=8):
                x, y = pt
                img.alpha_composite(soft_glow((W, H),
                    lambda dd, x=x, y=y, r=r: dd.ellipse([x-r*2, y-r*2, x+r*2, y+r*2], fill=255),
                    sun_col, blur=10, alpha=150))
                d.ellipse([x-r, y-r, x+r, y+r], fill=sun_col + (255,))

            def mini_moon(pt, r=6):
                x, y = pt
                d.ellipse([x-r, y-r, x+r, y+r], fill=moon_col + (255,))

            def mini_earth(pt, bulge_rx, bulge_ry, r=9):
                x, y = pt
                d.ellipse([x-bulge_rx, y-bulge_ry, x+bulge_rx, y+bulge_ry], fill=bulge_col + (235,))
                d.ellipse([x-r, y-r, x+r, y+r], fill=earth_col + (255,))

            y0 = H*0.90
            # spring tide (left): Sun, Earth and Moon roughly in line -> pronounced,
            # elongated tidal bulges along that same line.
            sun_l, earth_l, moon_l = (W*0.07, y0), (W*0.20, y0), (W*0.335, y0)
            d.line([sun_l, moon_l], fill=accent + (90,), width=2)
            mini_sun(sun_l)
            mini_earth(earth_l, 15, 9)
            mini_moon(moon_l)

            # neap tide (right): Moon at right angles to the Sun -> the solar and
            # lunar pulls partially cancel, so the bulge is weaker and rounder.
            sun_r, earth_r = (W*0.545, y0), (W*0.675, y0)
            moon_r = (W*0.675, y0 + H*0.065)
            d.line([sun_r, earth_r], fill=accent + (90,), width=2)
            d.line([earth_r, moon_r], fill=accent + (90,), width=2)
            mini_sun(sun_r)
            mini_earth(earth_r, 10, 9)
            mini_moon(moon_r)
        elif gid == "currents":
            for k in range(5):                                                     # looping arrows
                y0 = H*0.18 + k*H*0.15
                pts = [(W*0.06 + i*(W*0.88/40), y0 + math.sin(i/5.0 + k)*26) for i in range(41)]
                d.line(pts, fill=accent + (150,), width=5)
                ex, ey = pts[-1]
                d.polygon([(ex+16, ey), (ex-8, ey-11), (ex-8, ey+11)], fill=accent + (200,))
        elif gid == "conveyor":
            # thermohaline "great conveyor belt": cold salty water sinks at the
            # pole (left), creeps along the bottom, and rises elsewhere (right) —
            # a vertical circulation loop, distinct from the horizontal gyres above.
            left, right = W*0.22, W*0.80
            top_y, bot_y = H*0.20, H*0.82
            rad = 46

            def arrow(px, py, dx, dy, a):
                # dx, dy: unit direction of travel; draws a small triangle at (px,py)
                perp = (-dy, dx)
                tip = (px + dx*14, py + dy*14)
                base1 = (px - dx*8 + perp[0]*9, py - dy*8 + perp[1]*9)
                base2 = (px - dx*8 - perp[0]*9, py - dy*8 - perp[1]*9)
                d.polygon([tip, base1, base2], fill=accent + (a,))

            # surface run (warm, flows toward the pole => right to left)
            d.line([(left+rad, top_y), (right-rad, top_y)], fill=accent + (170,), width=6)
            arrow(left+rad+34, top_y, -1, 0, 220)
            # sinking limb at the pole (descending)
            d.line([(left, top_y+rad), (left, bot_y-rad)], fill=accent + (205,), width=7)
            arrow(left, bot_y-rad-30, 0, 1, 230)
            d.ellipse([left-26, top_y-26, left+26, top_y+26], fill=(224, 232, 248, 235))  # cold dense water
            # deep, slow bottom run (spreads away from the pole => left to right), faint
            d.line([(left+rad, bot_y), (right-rad, bot_y)], fill=accent + (85,), width=4)
            arrow(right-rad-34, bot_y, 1, 0, 150)
            # rising limb (upwelling, ascending)
            d.line([(right, bot_y-rad), (right, top_y+rad)], fill=accent + (205,), width=7)
            arrow(right, top_y+rad+30, 0, -1, 230)
            # rounded corners closing the loop into a racetrack
            d.arc([left, top_y, left+2*rad, top_y+2*rad], 180, 270, fill=accent + (185,), width=6)
            d.arc([right-2*rad, top_y, right, top_y+2*rad], 270, 360, fill=accent + (185,), width=6)
            d.arc([right-2*rad, bot_y-2*rad, right, bot_y], 0, 90, fill=accent + (110,), width=4)
            d.arc([left, bot_y-2*rad, left+2*rad, bot_y], 90, 180, fill=accent + (110,), width=4)
        elif gid == "pressure":
            for k in range(7):                                                     # inward arrows
                yy = H*0.14 + k*H*0.12
                d.line([(W*0.10, yy), (W*0.42, yy)], fill=accent + (150,), width=4)
                d.polygon([(W*0.45, yy), (W*0.40, yy-9), (W*0.40, yy+9)], fill=accent + (200,))
                d.line([(W*0.90, yy), (W*0.58, yy)], fill=accent + (150,), width=4)
                d.polygon([(W*0.55, yy), (W*0.60, yy-9), (W*0.60, yy+9)], fill=accent + (200,))
            d.ellipse([W*0.46, H*0.40, W*0.54, H*0.60], fill=(240, 245, 255, 220))
        elif gid == "light":
            for k in range(6):                                                     # fading shafts
                x = W*0.10 + k*W*0.15
                sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                ImageDraw.Draw(sh).polygon([(x, 0), (x+70, 0), (x-110, H), (x-200, H)],
                                           fill=accent + (46,))
                img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(26)))
        elif gid == "waves":
            for k in range(4):
                y0 = H*0.30 + k*H*0.16
                pts = [(i*(W/60.0), y0 + math.sin(i/4.0)*22) for i in range(61)]
                d.line(pts, fill=accent + (140 - k*24,), width=5)
            for cxp in (W*0.2, W*0.5, W*0.8):                                       # orbital circles
                d.ellipse([cxp-26, H*0.34-26, cxp+26, H*0.34+26], outline=accent + (170,), width=3)
        elif gid in ("biolum", "eyes"):
            for _ in range(16):                                                     # glowing points
                x = rnd.randint(int(W*0.06), int(W*0.94)); y = rnd.randint(int(H*0.14), int(H*0.86))
                r = rnd.randint(7, 20)
                img.alpha_composite(soft_glow((W, H),
                    lambda dd, x=x, y=y, r=r: dd.ellipse([x-r*1.8, y-r*1.8, x+r*1.8, y+r*1.8], fill=255),
                    accent, blur=10, alpha=210))
                d.ellipse([x-r*0.45, y-r*0.45, x+r*0.45, y+r*0.45], fill=accent + (235,))
        elif gid == "migration":
            for _ in range(46):
                x = rnd.randint(0, W); y = rnd.randint(0, H); r = rnd.randint(2, 6)
                d.ellipse([x-r, y-r, x+r, y+r], fill=accent + (rnd.randint(60, 150),))
            for k in range(7):
                x = W*0.10 + k*W*0.13
                d.line([(x, H*0.80), (x, H*0.22)], fill=accent + (130,), width=4)
                d.polygon([(x, H*0.16), (x-11, H*0.26), (x+11, H*0.26)], fill=accent + (190,))
        elif gid == "snow":
            # marine snow: a fall of clumped organic flakes drifting down through
            # dark water — deliberately larger/irregular vs. the fine background
            # speckle added by _snow() below, with a glow and drift-trail so they
            # read as falling, and varied opacity for near/bright vs far/dim.
            flake = (196, 214, 232)  # muted, slightly cooler than the pale accent
            for _ in range(32):
                cx = rnd.randint(int(W*0.04), int(W*0.96))
                cy = rnd.randint(int(H*0.08), int(H*0.92))
                near = rnd.random()                      # 0 = far/dim/small, 1 = near/bright/large
                base_r = 4 + near*9
                alpha = int(70 + near*150)
                trail = 16 + near*26
                d.line([(cx - trail*0.25, cy - trail), (cx, cy)],
                       fill=flake + (int(alpha*0.4),), width=2)
                if near > 0.3:
                    img.alpha_composite(soft_glow((W, H),
                        lambda dd, cx=cx, cy=cy, r=base_r: dd.ellipse(
                            [cx-r*2.4, cy-r*2.4, cx+r*2.4, cy+r*2.4], fill=255),
                        flake, blur=9, alpha=int(80 + near*100)))
                for _b in range(rnd.randint(2, 4)):        # small cluster of touching blobs
                    ang = rnd.uniform(0, 2*math.pi)
                    dist = base_r * rnd.uniform(0.25, 0.85)
                    bx, by = cx + math.cos(ang)*dist, cy + math.sin(ang)*dist
                    br = base_r * rnd.uniform(0.55, 1.0)
                    d.ellipse([bx-br, by-br, bx+br, by+br], fill=flake + (alpha,))
        elif gid == "whalefall":
            cx, cy = W*0.5, H*0.66
            d.ellipse([cx-330, cy-30, cx+330, cy+80], fill=(210, 214, 224, 60))
            for i in range(11):
                x = cx - 300 + i*60
                d.arc([x-52, cy-180, x+52, cy+50], 200, 340, fill=(232, 234, 240, 220), width=10)
            d.line([(cx-330, cy+14), (cx+330, cy+14)], fill=(238, 240, 246, 210), width=8)
        elif gid == "chemo":
            for (x, w, h) in ((W*0.26, 78, 300), (W*0.52, 112, 372), (W*0.76, 68, 254)):
                d.polygon([(x-w, H), (x-w*0.42, H-h), (x+w*0.42, H-h), (x+w, H)], fill=(26, 22, 30, 255))
                img.alpha_composite(soft_glow((W, H),
                    lambda dd, x=x, h=h: dd.ellipse([x-56, H-h-190, x+56, H-h+30], fill=255),
                    (60, 66, 84), blur=52, alpha=150))
                img.alpha_composite(soft_glow((W, H),
                    lambda dd, x=x, h=h: dd.ellipse([x-28, H-h-24, x+28, H-h+24], fill=255),
                    accent, blur=22, alpha=225))
        elif gid in ("adaptpressure", "gigantism"):
            n = 3 if gid == "gigantism" else 5
            for k in range(n):                                                      # size / squeeze steps
                s = 26 + k*(34 if gid == "gigantism" else 16)
                x = W*0.16 + k*W*0.17
                d.ellipse([x-s, H*0.52-s, x+s, H*0.52+s], outline=accent + (190,), width=4)
        elif gid == "hunting":
            img.alpha_composite(soft_glow((W, H),
                lambda dd: dd.ellipse([W*0.62-24, H*0.30-24, W*0.62+24, H*0.30+24], fill=255),
                accent, blur=26, alpha=235))
            d.line([(W*0.44, H*0.66), (W*0.62, H*0.32)], fill=(230, 235, 245, 210), width=5)
            for i in range(11):                                                     # tooth row
                x = W*0.30 + i*W*0.035
                d.polygon([(x, H*0.72), (x-9, H*0.86), (x+9, H*0.86)], fill=(238, 242, 250, 225))
        elif gid == "unmapped":
            for gx in range(9):                                                     # survey grid
                x = W*0.06 + gx*W*0.11
                d.line([(x, H*0.14), (x, H*0.86)], fill=accent + (70,), width=2)
            for gy in range(6):
                y = H*0.14 + gy*H*0.145
                d.line([(W*0.06, y), (W*0.94, y)], fill=accent + (70,), width=2)
            d.polygon([(W*0.30, H*0.78), (W*0.44, H*0.40), (W*0.58, H*0.78)], fill=accent + (150,))
        elif gid == "humans":
            cx, cy = W*0.5, H*0.5
            d.ellipse([cx-96, cy-96, cx+96, cy+96], fill=(226, 230, 238, 245))      # crew sphere
            d.ellipse([cx-40, cy-40, cx+40, cy+40], fill=(20, 44, 70, 255))
            d.ellipse([cx-30, cy-30, cx+30, cy+30], fill=(150, 220, 245, 225))
            d.line([(cx, cy-96), (cx, H*0.06)], fill=(220, 225, 235, 200), width=6)
        elif gid == "plastic":
            for _ in range(13):                                                     # drifting fragments
                x = rnd.randint(int(W*0.08), int(W*0.92)); y = rnd.randint(int(H*0.14), int(H*0.86))
                w = rnd.randint(26, 66); h = rnd.randint(14, 38)
                d.rounded_rectangle([x-w//2, y-h//2, x+w//2, y+h//2], radius=8,
                                    fill=accent + (rnd.randint(90, 170),))
        elif gid == "warming":
            for k in range(6):                                                      # rising heat bars
                x = W*0.12 + k*W*0.14
                hgt = H*(0.18 + k*0.10)
                d.rounded_rectangle([x-26, H*0.86-hgt, x+26, H*0.86], radius=14,
                                    fill=accent + (120 + k*18,))
        else:  # protect
            d.polygon([(W*0.5, H*0.14), (W*0.72, H*0.28), (W*0.72, H*0.58),
                       (W*0.5, H*0.84), (W*0.28, H*0.58), (W*0.28, H*0.28)],
                      outline=accent + (220,), width=7)
            d.polygon([(W*0.5, H*0.24), (W*0.64, H*0.33), (W*0.64, H*0.56),
                       (W*0.5, H*0.74), (W*0.36, H*0.56), (W*0.36, H*0.33)],
                      fill=accent + (60,))

        _snow(d, W, H, rnd)
        img.convert("RGB").save(os.path.join(OUT, name + ".png"))
        print("  ", name)


def gen_learn_banner():
    name = "banner_learn"
    if not want(name):
        return
    W, H = 1200, 520
    import random as _r
    rnd = _r.Random(4242)
    img = vgrad(W, H, (18, 74, 126), (4, 18, 46)).convert("RGBA")
    d = ImageDraw.Draw(img)
    # An open book over a wave.
    cx, cy = W*0.5, H*0.46
    d.polygon([(cx, cy-96), (cx-250, cy-58), (cx-250, cy+112), (cx, cy+74)], fill=(232, 238, 248, 240))
    d.polygon([(cx, cy-96), (cx+250, cy-58), (cx+250, cy+112), (cx, cy+74)], fill=(206, 218, 236, 240))
    d.line([(cx, cy-96), (cx, cy+74)], fill=(150, 168, 196, 255), width=6)
    for k in range(4):
        y = cy - 40 + k*30
        d.line([(cx-206, y), (cx-40, y+8)], fill=(150, 170, 200, 200), width=5)
        d.line([(cx+40, y+8), (cx+206, y)], fill=(150, 170, 200, 200), width=5)
    for k in range(3):
        y0 = H*0.80 + k*22
        pts = [(i*(W/60.0), y0 + math.sin(i/4.5)*14) for i in range(61)]
        d.line(pts, fill=(140, 215, 255, 150 - k*36), width=6)
    _snow(d, W, H, rnd, n=110)
    img.convert("RGB").save(os.path.join(OUT, name + ".png"))
    print("  ", name)


# ============================================================ APP ICON

def gen_icon():
    if not want("AppIcon"): return
    S=1024
    # deep radial background
    bg=radial(S,S,(18,70,130),(3,10,32),0.5,0.42,1.1)
    img=bg.convert("RGBA")
    # abstract emblem: a luminous pearl/orb (drop of light in the deep) with a ring
    cx,cy=S*0.5,S*0.52
    # outer glow
    g=soft_glow((S,S), lambda d: d.ellipse([cx-230,cy-230,cx+230,cy+230],fill=255),(120,210,255),blur=80,alpha=150)
    img.alpha_composite(g)
    # thin accent ring
    d=ImageDraw.Draw(img)
    d.ellipse([cx-250,cy-250,cx+250,cy+250], outline=(150,225,255,180), width=8)
    # orb with vertical sheen
    orb=Image.new("L",(S,S),0); od=ImageDraw.Draw(orb); od.ellipse([cx-180,cy-180,cx+180,cy+180],fill=255)
    orbimg=vgrad(S,S,(210,245,255),(60,140,210)).convert("RGBA"); orbimg.putalpha(orb)
    img.alpha_composite(orbimg)
    # inner highlight — clean soft sheen, upper-left
    hl=Image.new("L",(S,S),0); hd=ImageDraw.Draw(hl); hd.ellipse([cx-125,cy-135,cx-5,cy-25],fill=255)
    hl=hl.filter(ImageFilter.GaussianBlur(46))
    solid=Image.new("RGBA",(S,S),(255,255,255,255))
    img.alpha_composite(Image.composite(solid, Image.new("RGBA",(S,S),(0,0,0,0)), hl.point(lambda v: clampi(v*0.85))))
    # two tiny sparkle dots
    for (sx,sy,r) in [(cx+150,cy-170,10),(cx-190,cy+120,7)]:
        sg=soft_glow((S,S), lambda dd,sx=sx,sy=sy,r=r: dd.ellipse([sx-r,sy-r,sx+r,sy+r],fill=255),(200,240,255),blur=14,alpha=255)
        img.alpha_composite(sg)
    # flatten to OPAQUE RGB (no alpha) via noneSkipLast-equivalent: paste on opaque bg
    out=Image.new("RGB",(S,S),(6,16,40))
    out.paste(img, (0,0), img)
    out.save(ICON_OUT)
    print("   AppIcon-1024 (opaque)")

# ============================================================ MAIN

if __name__ == "__main__":
    print("Belowlight art:")
    gen_backdrops()
    gen_banners()
    gen_learn_banner()
    gen_scenes()
    gen_vessels()
    gen_guides()
    gen_creatures()
    gen_portraits()
    gen_icon()
    print("done.")
