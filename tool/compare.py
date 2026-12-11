"""Figma 화면과 Flutter 골든을 나란히 붙이고 차이를 그려요.

  python3 tool/compare.py docs/compare/home_375_figma.png docs/compare/home_375_flutter.png docs/compare/home_375.png
"""
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFont

figma, flutter, out = sys.argv[1:4]
a = Image.open(figma).convert("RGB")
b = Image.open(flutter).convert("RGB")
if a.size != b.size:
    a = a.resize(b.size, Image.LANCZOS)
w, h = b.size
diff = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v > 40 else 0)
overlay = Image.blend(b, Image.new("RGB", b.size, "white"), 0.75)
overlay.paste(Image.new("RGB", b.size, (220, 0, 120)), mask=diff)

pad, head = 40, 80
sheet = Image.new("RGB", (w * 3 + pad * 4, h + head + pad), (233, 235, 240))
draw = ImageDraw.Draw(sheet)
try:
    font = ImageFont.truetype("assets/fonts/Pretendard-Bold.otf", 32)
except OSError:
    font = ImageFont.load_default()
for i, (label, img) in enumerate([("Figma", a), ("Flutter", b), ("차이", overlay)]):
    x = pad + i * (w + pad)
    draw.text((x, 24), label, fill=(22, 22, 22), font=font)
    sheet.paste(img, (x, head))
sheet.save(out)
changed = sum(1 for v in diff.getdata() if v) / (w * h)
print(f"{out}: {changed:.2%} 픽셀이 달라요")
