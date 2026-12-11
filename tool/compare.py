"""Figma 화면과 Flutter 골든을 화면마다 나란히 붙여요.

  python3 tool/compare.py            # docs/compare/<화면>.png 와 sheet_*.png 를 만들어요

왼쪽이 Figma(docs/compare/figma), 오른쪽이 Flutter(test/goldens)예요.
Figma 쪽은 Pretendard가 없는 환경에서 그려져 글자 폭이 조금 넓어요.
"""
import glob
import os

from PIL import Image, ImageDraw, ImageFont

FIGMA, GOLDEN, OUT = "docs/compare/figma", "test/goldens", "docs/compare"
W, H, PAD, HEAD = 375, 812, 16, 36
font = ImageFont.truetype("assets/fonts/Pretendard-Bold.otf", 16)

pairs = []
for path in sorted(glob.glob(f"{FIGMA}/*.png")):
    name = os.path.basename(path)
    golden = f"{GOLDEN}/{name}"
    if not os.path.exists(golden):
        continue
    a = Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS)
    b = Image.open(golden).convert("RGB").resize((W, H), Image.LANCZOS)
    pair = Image.new("RGB", (W * 2 + PAD * 3, H + HEAD + PAD), (233, 235, 240))
    d = ImageDraw.Draw(pair)
    d.text((PAD, 8), f"{name[:-4]} · Figma", fill=(22, 22, 22), font=font)
    d.text((PAD * 2 + W, 8), "Flutter", fill=(22, 22, 22), font=font)
    pair.paste(a, (PAD, HEAD))
    pair.paste(b, (PAD * 2 + W, HEAD))
    pair.save(f"{OUT}/{name}")
    pairs.append(pair)

PER = 3
for i in range(0, len(pairs), PER):
    chunk = pairs[i : i + PER]
    sheet = Image.new("RGB", (sum(p.width for p in chunk), chunk[0].height), (233, 235, 240))
    x = 0
    for p in chunk:
        sheet.paste(p, (x, 0))
        x += p.width
    sheet.save(f"{OUT}/sheet_{i // PER + 1:02d}.png")
print(f"{len(pairs)}쌍, sheet {-(-len(pairs) // PER)}장")
