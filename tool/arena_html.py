#!/usr/bin/env python3
"""Ajusta o build Web da Arena (servido em /arena/) depois do `flutter build web`.

O index.html e o manifest.json saem do build com os dados da escolinha
(compartilham a pasta web/). Este script troca por dados da Arena:
título, descrição, canonical, Open Graph/Twitter (prévia no WhatsApp),
conteúdo estático para buscadores, Google Analytics 4 (opcional) e manifest.

Uso:
  python3 tool/arena_html.py build/web/arena [ID_GA4]

ID_GA4 (ex.: G-XXXXXXXXXX) é opcional; vazio = sem Analytics.
"""
import html
import json
import re
import shutil
import sys
from pathlib import Path

URL = 'https://futeboldacriancada.com.br/arena/'
TITULO = 'Prof. Fábio Peixoto — Jiu-Jitsu & Funcional | Arena Flor do Ananin'
DESCRICAO = (
    'Aulas de Jiu-Jitsu e treinamento funcional para crianças e adultos na '
    'arena coberta do Condomínio Flor do Ananin, em Ananindeua-PA. '
    'Aula experimental gratuita.'
)
IMAGEM = URL + 'og-image.jpg'
RAIZ = Path(__file__).resolve().parent.parent


def cabecalho(ga4: str) -> str:
    t, d = html.escape(TITULO), html.escape(DESCRICAO)
    linhas = [
        f'<title>{t}</title>',
        f'<meta name="description" content="{d}">',
        f'<link rel="canonical" href="{URL}">',
        '<meta property="og:type" content="website">',
        '<meta property="og:locale" content="pt_BR">',
        '<meta property="og:site_name" content="Futebol da Criançada">',
        f'<meta property="og:title" content="{t}">',
        f'<meta property="og:description" content="{d}">',
        f'<meta property="og:url" content="{URL}">',
        f'<meta property="og:image" content="{IMAGEM}">',
        '<meta property="og:image:type" content="image/jpeg">',
        '<meta property="og:image:width" content="1200">',
        '<meta property="og:image:height" content="630">',
        '<meta property="og:image:alt" content="Prof. Fábio Peixoto de kimono — Jiu-Jitsu &amp; Funcional">',
        '<meta name="twitter:card" content="summary_large_image">',
        f'<meta name="twitter:title" content="{t}">',
        f'<meta name="twitter:description" content="{d}">',
        f'<meta name="twitter:image" content="{IMAGEM}">',
    ]
    # Eventos do app chamam window.arenaTrack(nome, parametros).
    # Sem ID de GA4 a função existe mas não envia nada.
    if ga4:
        g = html.escape(ga4)
        linhas += [
            f'<script async src="https://www.googletagmanager.com/gtag/js?id={g}"></script>',
            '<script>window.dataLayer=window.dataLayer||[];'
            'function gtag(){dataLayer.push(arguments);}'
            "gtag('js',new Date());"
            f"gtag('config','{g}');"
            'window.arenaTrack=function(n,p){gtag("event",n,p||{});};</script>',
        ]
    else:
        linhas.append('<script>window.arenaTrack=function(){};</script>')
    return '\n  '.join(linhas)


# Texto real da página, em HTML puro, para buscadores e leitores que não
# executam o app. Quando o Flutter desenha a primeira tela, o app passa a
# expor o próprio conteúdo e este bloco fica oculto para leitores de tela
# (aria-hidden), para não ser lido duas vezes.
CONTEUDO_ESTATICO = '''
  <div id="conteudo-estatico" class="sr-only">
    <header><h1>Prof. Fábio Peixoto — Jiu-Jitsu &amp; Funcional</h1></header>
    <nav aria-label="Páginas">
      <a href="/arena/">Início</a>
      <a href="/arena/jiu-jitsu">Jiu-Jitsu (Kids e Adulto)</a>
      <a href="/arena/funcional">Funcional</a>
    </nav>
    <main>
      <p>Aulas de Jiu-Jitsu e treinamento funcional para crianças e adultos
      na arena coberta do Condomínio Flor do Ananin, em Ananindeua-PA.</p>
      <h2>Aula experimental grátis</h2>
      <p>Agende pelo formulário do site e o professor responde pelo WhatsApp.</p>
      <h2>Onde fica</h2>
      <address>Arena coberta — Condomínio Flor do Ananin, Ananindeua-PA</address>
    </main>
    <footer>Fabinho Team Jiu-Jitsu · Parceiro do Futebol da Criançada</footer>
  </div>'''

CSS_SR = '''
    .sr-only { position: absolute !important; width: 1px; height: 1px;
      padding: 0; margin: -1px; overflow: hidden; clip: rect(0,0,0,0);
      white-space: nowrap; border: 0; }'''

OCULTAR_ESTATICO = '''
  <script>
    window.addEventListener('flutter-first-frame', function () {
      var el = document.getElementById('conteudo-estatico');
      if (el) el.setAttribute('aria-hidden', 'true');
    });
  </script>'''


def main() -> None:
    pasta = Path(sys.argv[1])
    ga4 = (sys.argv[2] if len(sys.argv) > 2 else '').strip()
    if ga4 and not re.fullmatch(r'G-[A-Z0-9]{4,20}', ga4):
        sys.exit(f'ID do GA4 inválido: {ga4!r} (esperado G-XXXXXXXXXX)')

    index = pasta / 'index.html'
    doc = index.read_text(encoding='utf-8')

    doc, n1 = re.subn(r'<title>.*?</title>\s*', '', doc, flags=re.S)
    doc, n2 = re.subn(r'<meta name="description"[^>]*>\s*', '', doc)
    if n1 != 1 or n2 != 1:
        sys.exit('index.html inesperado: <title> ou description não encontrado')
    doc = doc.replace('<meta charset="UTF-8">',
                      '<meta charset="UTF-8">\n  ' + cabecalho(ga4), 1)
    doc = doc.replace(
        '<meta name="apple-mobile-web-app-title" content="Futebol da Criançada">',
        '<meta name="apple-mobile-web-app-title" content="Fabinho Team">', 1)
    doc = doc.replace('<meta name="theme-color" content="#27500A">',
                      '<meta name="theme-color" content="#0A120C">', 1)
    doc = doc.replace('</style>', CSS_SR + '\n  </style>', 1)
    doc = doc.replace('<body>', '<body>' + CONTEUDO_ESTATICO, 1)
    doc = doc.replace('</body>', OCULTAR_ESTATICO + '\n</body>', 1)
    index.write_text(doc, encoding='utf-8')

    manifest = pasta / 'manifest.json'
    m = json.loads(manifest.read_text(encoding='utf-8'))
    m.update({
        'name': 'Prof. Fábio Peixoto — Jiu-Jitsu & Funcional',
        'short_name': 'Fabinho Team',
        'description': DESCRICAO,
        'background_color': '#0A120C',
        'theme_color': '#0A120C',
    })
    manifest.write_text(json.dumps(m, ensure_ascii=False, indent=2),
                        encoding='utf-8')

    shutil.copy(RAIZ / 'web_arena' / 'og-image.jpg', pasta / 'og-image.jpg')
    print(f'Arena: index.html, manifest.json e og-image.jpg ajustados '
          f'({"GA4 " + ga4 if ga4 else "sem GA4"}).')


if __name__ == '__main__':
    main()
