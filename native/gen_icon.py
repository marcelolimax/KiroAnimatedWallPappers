from PIL import Image, ImageDraw

ROOT = "/Users/marcelolima/work/kiro-animated-wallpapers"
GHOST = ROOT + "/assets/kiro-ghost.png"
OUT = ROOT + "/native/icon.png"

S = 1024
pad = 44
rad = 232
top = (139, 92, 246)   # #8b5cf6
bot = (76, 29, 149)    # #4c1d95

# vertical violet gradient
grad = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(grad)
for y in range(S):
    t = y / (S - 1)
    r = int(top[0] + (bot[0] - top[0]) * t)
    g = int(top[1] + (bot[1] - top[1]) * t)
    b = int(top[2] + (bot[2] - top[2]) * t)
    gd.line([(0, y), (S, y)], fill=(r, g, b, 255))

# rounded-rect mask (squircle-ish)
mask = Image.new("L", (S, S), 0)
md = ImageDraw.Draw(mask)
md.rounded_rectangle([pad, pad, S - pad, S - pad], radius=rad, fill=255)

base = Image.new("RGBA", (S, S), (0, 0, 0, 0))
base.paste(grad, (0, 0), mask)

# ghost centered, slightly up
G = Image.open(GHOST).convert("RGBA")
gw = 560
gh = int(G.height * gw / G.width)
Gr = G.resize((gw, gh), Image.LANCZOS)
base.alpha_composite(Gr, ((S - gw) // 2, (S - gh) // 2 - 24))

base.save(OUT)
print("saved", OUT, base.size)
