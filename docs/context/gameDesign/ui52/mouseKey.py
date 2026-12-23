# 카메라 단추의 노란 키에서 F를 지우고 '우클릭' 마우스 그림을 찍음. 사용: python mouseKey.py <원본 폴더> <저장 폴더>
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
SRC, OUT = sys.argv[1], sys.argv[2]
X0, X1, Y0, Y1 = 160, 197, 38, 75          # F가 있던 자리
CX, CY, HW, HH, R, S = 177, 56, 14, 20, 12, 8 # 마우스의 가운데, 반폭, 반높이, 모서리, 확대
for name in ("cameraKey", "cameraKeyDown"):
    im = Image.open(f"{SRC}/{name}.png").convert("RGBA"); a = np.asarray(im).astype(float).copy(); rgb = a[..., :3]
    part = rgb[Y0:Y1, X0:X1]; ink = np.median(part[part.sum(2) < 255], 0)  # F의 잉크 색을 그대로 씀
    left = rgb[Y0:Y1, X0-12:X0-2].mean(1); right = rgb[Y0:Y1, X1+2:X1+12].mean(1)
    t = np.linspace(0, 1, X1-X0)[None, :, None]; base = left[:, None]*(1-t) + right[:, None]*t
    free = rgb[Y0:Y1, X1+1:X1+17]; grain = free - free.mean(1, keepdims=True)
    grain = np.concatenate([grain, grain[:, ::-1], grain], 1)[:, :X1-X0]
    rgb[Y0:Y1, X0:X1] = base + grain
    m = Image.new("L", (im.width*S, im.height*S), 0); d = ImageDraw.Draw(m); box = [(CX-HW)*S, (CY-HH)*S, (CX+HW)*S, (CY+HH)*S]; w = int(3.4*S); cut = (CY-3)*S
    body = Image.new("L", m.size, 0); ImageDraw.Draw(body).rounded_rectangle(box, R*S, fill=255)
    fill = np.asarray(body).copy(); fill[int(cut):, :] = 0; fill[:, :CX*S] = 0    # 오른쪽 단추만 칠함
    d.rounded_rectangle(box, R*S, outline=255, width=w); d.line([(box[0]+w//2, cut), (box[2]-w//2, cut)], fill=255, width=w); d.line([(CX*S, box[1]+w//2), (CX*S, cut)], fill=255, width=w)
    mask = np.maximum(np.asarray(m), fill); mask = Image.fromarray(mask).resize(im.size, Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.7))
    k = np.asarray(mask).astype(float)[..., None]/255
    a[..., :3] = rgb*(1-k) + ink*k
    Image.fromarray(np.clip(a, 0, 255).round().astype(np.uint8), "RGBA").save(f"{OUT}/{name}.png")
