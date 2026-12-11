"""예시 매물용 사진을 만들어요. 실제 사진을 받으면 assets/images/mock/ 의 파일만 바꾸면 돼요.

- 평면도 6장: Figma의 Photo/Floor plan과 같은 색으로 그린 그림.
- 실내 3장: Figma의 Photo/Room wide를 뒤집거나 색을 바꾼 것(같은 방이에요).

    python3 tool/generate_mock_images.py
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageOps

OUT = Path('assets/images/mock')
OUT.mkdir(parents=True, exist_ok=True)
S = 3  # 크게 그린 뒤 줄여서 가장자리를 부드럽게 해요.
W, H = 900, 434

BG = (245, 232, 213)
WALL = (222, 172, 110)
WALL_IN = (120, 84, 60)
FLOOR = (253, 242, 220)
FLOOR_LINE = (243, 228, 200)
BATH = (216, 214, 204)
BED = (222, 150, 120)
PILLOW = (255, 244, 224)
DESK = (172, 140, 112)
WHITE = (240, 235, 222)
WINDOW = (214, 230, 240)
GREEN = (150, 176, 140)
OUTLINE = (150, 112, 86)


def rr(d, box, r, fill, outline=OUTLINE, width=2):
    d.rounded_rectangle([c * S for c in box], r * S, fill=fill, outline=outline, width=width * S)


def plan(seed, name):
    rnd = random.Random(seed)
    room = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(room)
    rw, rh = rnd.choice([(430, 330), (500, 300), (380, 340), (540, 290)])
    x0, y0 = (W - rw) // 2, (H - rh) // 2
    x1, y1 = x0 + rw, y0 + rh
    d.rectangle([x0 * S - 12 * S, y0 * S - 12 * S, x1 * S + 12 * S, y1 * S + 12 * S], fill=WALL)
    d.rectangle([x0 * S - 3 * S, y0 * S - 3 * S, x1 * S + 3 * S, y1 * S + 3 * S], fill=WALL_IN)
    d.rectangle([x0 * S, y0 * S, x1 * S, y1 * S], fill=FLOOR)
    for x in range(x0 + 24, x1, 24):
        d.line([x * S, y0 * S, x * S, y1 * S], fill=FLOOR_LINE, width=2 * S)

    flip = rnd.random() < 0.5
    # 욕실
    bw, bh = rnd.randint(110, 140), rnd.randint(120, 150)
    bx = x0 if not flip else x1 - bw
    d.rectangle([bx * S, y0 * S, (bx + bw) * S, (y0 + bh) * S], fill=BATH, outline=OUTLINE, width=2 * S)
    rr(d, (bx + 22, y0 + 18, bx + bw - 22, y0 + 46), 6, WHITE)
    d.ellipse([(bx + bw // 2 - 20) * S, (y0 + 62) * S, (bx + bw // 2 + 20) * S, (y0 + 112) * S], fill=WHITE, outline=OUTLINE, width=2 * S)
    # 침대
    bedw, bedh = rnd.choice([(130, 190), (190, 120)])
    ex = (x1 - bedw - 16) if not flip else (x0 + 16)
    ey = y0 + 14 if rnd.random() < 0.6 else y1 - bedh - 14
    rr(d, (ex, ey, ex + bedw, ey + bedh), 10, rnd.choice([BED, (176, 190, 170), (196, 176, 214), (226, 190, 120)]))
    if bedw < bedh:
        rr(d, (ex + 16, ey + 12, ex + bedw - 16, ey + 44), 12, PILLOW, outline=None)
    else:
        rr(d, (ex + 12, ey + 16, ex + 46, ey + bedh - 16), 12, PILLOW, outline=None)
    # 책상·의자
    dw = rnd.randint(110, 150)
    dx = (x0 + 14) if not flip else (x1 - dw - 14)
    dy = y1 - 74
    rr(d, (dx, dy, dx + dw, dy + 60), 4, DESK)
    rr(d, (dx + 14, dy + 12, dx + 54, dy + 46), 8, WHITE, outline=None)
    cx = dx + dw + 34 if not flip else dx - 34
    d.ellipse([(cx - 16) * S, (dy + 6) * S, (cx + 16) * S, (dy + 38) * S], fill=(210, 130, 96))
    # 주방
    if rnd.random() < 0.8:
        kx = bx + bw + 10 if not flip else bx - 150
        rr(d, (kx, y0 + 8, kx + 140, y0 + 44), 4, (228, 220, 204))
        d.ellipse([(kx + 14) * S, (y0 + 14) * S, (kx + 38) * S, (y0 + 38) * S], fill=WHITE, outline=OUTLINE, width=2 * S)
        rr(d, (kx + 60, y0 + 14, kx + 124, y0 + 38), 4, WHITE)
    # 화분
    if rnd.random() < 0.6:
        px, py = (x0 + x1) // 2 + rnd.randint(-40, 40), y1 - 40
        d.ellipse([(px - 16) * S, (py - 16) * S, (px + 16) * S, (py + 16) * S], fill=GREEN)
    # 창문
    wx = x1 if not flip else x0 - 8
    d.rectangle([wx * S, (y1 - 130) * S, (wx + 8) * S, (y1 - 30) * S], fill=WINDOW)
    # 문
    mx = (x0 + x1) // 2 + rnd.randint(-30, 30)
    d.rectangle([mx * S, (y1 - 2) * S, (mx + 56) * S, (y1 + 14) * S], fill=FLOOR)

    room = room.rotate(rnd.choice([-9, -6, 5, 8, -4, 7]), resample=Image.BICUBIC)
    img = Image.new('RGBA', (W * S, H * S), BG + (255,))
    img.alpha_composite(room)
    img.convert('RGB').resize((W, H), Image.LANCZOS).save(OUT / name, quality=88)


def rooms():
    wide = Image.open('assets/images/photo_room_wide.png').convert('RGB')

    def tone(img, r, g, b, bright):
        channels = [c.point(lambda v, k=k: min(255, int(v * k))) for c, k in zip(img.split(), (r, g, b))]
        return ImageEnhance.Brightness(Image.merge('RGB', channels)).enhance(bright)

    variants = {
        'room_b': ImageOps.mirror(wide),
        'room_c': tone(wide, 0.96, 1.0, 1.06, 1.04),
        'room_d': tone(ImageOps.mirror(wide), 1.03, 1.0, 0.95, 0.97),
    }
    for name, img in variants.items():
        img.save(OUT / f'{name}_wide.jpg', quality=90)
        w, h = img.size
        cw = int(h * 348 / 152)
        left = (w - cw) // 2 if name != 'room_c' else w - cw
        img.crop((left, 0, left + cw, h)).resize((348 * 2, 152 * 2), Image.LANCZOS).save(OUT / f'{name}.jpg', quality=90)


for i, seed in enumerate([11, 23, 37, 41, 58, 64], start=1):
    plan(seed, f'plan_{i}.jpg')
rooms()
