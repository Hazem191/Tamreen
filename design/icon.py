from PIL import Image, ImageDraw, ImageFilter

S = 4096
BG = "#0A0A0B"
ORANGE = "#F4661F"
LIGHT = "#FF8A4C"
DEEP = "#C04A0E"

img = Image.new("RGB", (S, S), BG)
d = ImageDraw.Draw(img)

def octagon(cx, cy, w, h, cut):
    return [(cx - w/2 + cut, cy - h/2), (cx + w/2 - cut, cy - h/2),
            (cx + w/2, cy - h/2 + cut), (cx + w/2, cy + h/2 - cut),
            (cx + w/2 - cut, cy + h/2), (cx - w/2 + cut, cy + h/2),
            (cx - w/2, cy + h/2 - cut), (cx - w/2, cy - h/2 + cut)]

cx, cy = S/2, S/2

# warm glow behind the mark
glow = Image.new("L", (S, S), 0)
gd = ImageDraw.Draw(glow)
gd.ellipse([cx - S*0.34, cy - S*0.20, cx + S*0.34, cy + S*0.20], fill=70)
glow = glow.filter(ImageFilter.GaussianBlur(160))
img = Image.composite(Image.new("RGB", (S, S), "#16161A"), img, glow)
d = ImageDraw.Draw(img)

# bar
d.rounded_rectangle([cx - S*0.318, cy - S*0.044, cx + S*0.318, cy + S*0.044],
                    radius=S*0.042, fill=ORANGE)

# plates: outer then inner on each side
for sign in (-1, 1):
    for (dx, w, h) in ((0.296, 0.090, 0.352), (0.220, 0.058, 0.246)):
        px = cx + sign * S * dx
        d.polygon(octagon(px, cy, S*w, S*h, S*0.026), fill=ORANGE)
        d.polygon(octagon(px - sign*S*0.012, cy, S*w*0.45, S*h*0.92, S*0.016), fill=LIGHT)

# centre hub with the letter T knocked out
hub_w, hub_h = S*0.292, S*0.292
d.polygon(octagon(cx, cy, hub_w, hub_h, S*0.055), fill=ORANGE)
d.polygon(octagon(cx, cy - S*0.012, hub_w*0.90, hub_h*0.88, S*0.05), fill=LIGHT)

# T in the background colour, so it reads as cut out of the hub
t_top = cy - S*0.0825
t_cross_h = S*0.050
t_cross_w = S*0.178
t_stem_w = S*0.060
t_bottom = cy + S*0.0825
d.rectangle([cx - t_cross_w/2, t_top, cx + t_cross_w/2, t_top + t_cross_h], fill=BG)
d.rectangle([cx - t_stem_w/2, t_top + t_cross_h - S*0.004, cx + t_stem_w/2, t_bottom], fill=BG)

img = img.resize((1024, 1024), Image.LANCZOS)
img.save("design/icon-1024.png")
print("ok")
