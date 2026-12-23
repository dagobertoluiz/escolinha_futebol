"""Ajusta a casca web (título, ícones, tela de espera) do build da WR.

Uso, depois de `flutter build web --dart-define=MARCA=wr`:
    python3 tool/wr_demo.py build/web
"""
import json, re, shutil, sys
from pathlib import Path
from PIL import Image

base = Path(sys.argv[1])

# O build copia tudo de web/. A demo não precisa das páginas dos outros sites.
for extra in ('demo', 'robots.txt', 'sitemap.xml', 'llms.txt', 'nao-encontrado.txt'):
    alvo = base / extra
    shutil.rmtree(alvo) if alvo.is_dir() else alvo.unlink(missing_ok=True)

pagina = base / 'index.html'
s = pagina.read_text(encoding='utf-8')
s = re.sub(r'<noscript>.*?</noscript>',
           '<noscript><p style="color:#fff;padding:24px">Ative o JavaScript para abrir a demonstração.</p></noscript>',
           s, count=1, flags=re.S)
# Trecho que só interessa às páginas da Arena.
s = re.sub(r'<script>\s*// Nas páginas da Arena.*?</script>', '', s, count=1, flags=re.S)
s = re.sub(r'<title>.*?</title>', '<title>WR Escola de Futebol | Demonstração</title>', s, count=1)
s = re.sub(r'(<meta name="description" content=")[^"]*', r'\1Demonstração da gestão da WR Escola de Futebol.', s, count=1)
s = s.replace('<meta charset="UTF-8">', '<meta charset="UTF-8">\n  <meta name="robots" content="noindex, nofollow">', 1)
s = s.replace('Condomínio Flor do Ananin • Ananindeua, PA', 'Demonstração com dados fictícios')
s = s.replace('Futebol da Criançada', 'WR Escola de Futebol')
for de, para in (('#27500A', '#052F7A'), ('#173404', '#061D4D'), ('#FAC775', '#8AD4FC'),
                 ('#D9EBC4', '#CFE6FA'), ('250, 199, 117', '138, 212, 252')):
    s = s.replace(de, para)
sobras = re.findall(r'.*(?:Ananin|Criançada).*', s)
if sobras:
    sys.exit('Ainda há texto da marca antiga no index.html:\n' + '\n'.join(sobras))
pagina.write_text(s, encoding='utf-8')

arq = base / 'manifest.json'
m = json.loads(arq.read_text(encoding='utf-8'))
m.update(name='WR Escola de Futebol', short_name='WR Futebol', background_color='#052F7A',
         theme_color='#0344A6', description='Demonstração da gestão da WR Escola de Futebol.')
arq.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding='utf-8')

icone = Image.open('assets/images/wr/icone.jpg')
for png in [*(base / 'icons').glob('*.png'), base / 'favicon.png']:
    if png.exists():
        icone.resize(Image.open(png).size, Image.LANCZOS).save(png)
print('Casca da WR pronta em', base)
