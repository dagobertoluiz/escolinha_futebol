"""Gera as artes da WR (ícone e carteirinha) a partir do escudo.

Os campos ficam nas MESMAS posições da arte oficial (848x1264), por isso a
tela e o PDF da carteirinha funcionam sem mudança. Uso:
    python3 tool/arte_wr.py [pasta com Anton-Regular.ttf]
"""
import subprocess, sys
from PIL import Image, ImageDraw, ImageFont

fonte = subprocess.run(['fc-match', '-f', '%{file}', 'Anton'], capture_output=True, text=True).stdout
if len(sys.argv) > 1:
    fonte = sys.argv[1] + '/Anton-Regular.ttf'
logo = Image.open('web/demo/escolinha-wesley/img/logo.webp').convert('RGBA')
completo = Image.open('web/demo/escolinha-wesley/img/logo-estrela.webp').convert('RGBA')
NOITE, MARINHO, AZUL, CLARO = '#061d4d', '#052f7a', '#0344a6', '#6cc8fb'
K = 2


def f(t):
    return ImageFont.truetype(fonte, t * K)


def colar(base, larg, cx, y, arte=logo):
    l = arte.resize((larg, round(larg * arte.height / arte.width)), Image.LANCZOS)
    base.paste(l, (round(cx - larg / 2), y), l)


icone = Image.new('RGB', (512, 512), MARINHO)
colar(icone, 384, 256, 31)
icone.save('assets/images/wr/icone.jpg', quality=93)

im = Image.new('RGB', (848 * K, 1264 * K), 'white')
d = ImageDraw.Draw(im)


def r(x0, y0, x1, y1, raio, **k):
    if 'width' in k:
        k['width'] *= K
    d.rounded_rectangle([v * K for v in (x0, y0, x1, y1)], raio * K, **k)


def p(pts, c):
    d.polygon([(x * K, y * K) for x, y in pts], fill=c)


def t(x, y, s, tam, cor, ancora='ls'):
    d.text((x * K, y * K), s, font=f(tam), fill=cor, anchor=ancora)


# moldura de cor cheia com faixas diagonais, miolo branco
d.rectangle([0, 0, im.width, im.height], fill=AZUL)
p([(0, 820), (0, 1264), (848, 1264), (848, 640)], MARINHO)
p([(0, 740), (0, 800), (848, 620), (848, 560)], CLARO)
r(40, 40, 808, 1224, 36, fill='white')
# cabeçalho
r(40, 40, 808, 384, 36, fill=NOITE)
d.rectangle([40 * K, 300 * K, 808 * K, 384 * K], fill=NOITE)
d.rectangle([40 * K, 376 * K, 808 * K, 386 * K], fill=CLARO)
colar(im, 224 * K, 196 * K, 56 * K, completo)  # escudo com a estrela
t(346, 172, 'WR ESCOLA', 78, 'white')
t(346, 262, 'DE FUTEBOL', 78, 'white')
t(348, 322, 'CARTEIRINHA DO ATLETA', 34, CLARO)
# foto e campos
r(104, 416, 395, 769, 20, fill='#e3f0fc', outline=MARINHO, width=4)
t(250, 590, 'FOTO', 48, MARINHO, 'ms')
for y, rot, cy, alt in ((459, 'NOME', 466, 43), (555, 'IDADE', 560, 38), (644, 'CAMISA / POSIÇÃO', 651, 43)):
    t(431, y, rot, 30, MARINHO)
    r(431, cy, 762, cy + alt, 7, fill='#d9eafb')
for x, y, s in ((433, 717, 'SUB-7'), (603, 717, 'SUB-14'), (433, 760, 'SUB-11')):
    r(x, y, x + 38, y + 38, 6, outline=MARINHO, width=3)
    t(x + 50, y + 34, s, 32, MARINHO)
# faixa e estrelas
p([(40, 834), (808, 834), (808, 964), (40, 964)], AZUL)
p([(700, 834), (740, 834), (690, 964), (650, 964)], CLARO)
p([(108, 834), (148, 834), (198, 964), (158, 964)], CLARO)
t(424, 930, 'ATLETA WR', 78, 'white', 'ms')
import math
for i in range(5):
    cx, cy = (0.264 + 0.0985 * i + 0.0375) * 848, 0.799 * 1264 + 0.0375 * 848
    pts = []
    for j in range(10):
        a = -math.pi / 2 + j * math.pi / 5
        q = 30 if j % 2 == 0 else 13
        pts.append(((cx + q * math.cos(a)) * K, (cy + q * math.sin(a)) * K))
    d.line(pts + pts[:2], fill=AZUL, width=3 * K, joint='curve')
t(424, 1150, 'CARTÕES VERDES VIRAM ESTRELAS', 28, MARINHO, 'ms')
im.resize((848, 1264), Image.LANCZOS).save('assets/images/wr/carteirinha.jpg', quality=93)
