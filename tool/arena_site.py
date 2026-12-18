#!/usr/bin/env python3
"""Gera as páginas públicas da Arena (Prof. Fábio Peixoto) em HTML leve.

Antes, Início, Jiu-Jitsu e Funcional eram desenhadas pelo app Flutter
(alguns MB de código antes de responder ao toque). Agora são HTML + CSS +
um script pequeno, com o mesmo visual e os mesmos dados do painel.
O app Flutter continua inteiro, só para a Área do Professor, em /arena/app/.

Analogia: a vitrine (HTML) abre na hora; o caminhão de mudança (Flutter)
só é aberto quando o professor entra nos fundos da loja.

Uso (depois do `flutter build web ... --base-href /arena/app/`):
  python3 tool/arena_site.py PASTA_ARENA [ID_GA4]

  PASTA_ARENA  pasta servida em /arena/ (o build do app já em PASTA_ARENA/app)
  ID_GA4       opcional (ex.: G-XXXXXXXXXX)

Variáveis de ambiente SUPABASE_URL e SUPABASE_ANON_KEY (as mesmas do app):
a página lê turmas, configurações e depoimentos publicados e grava o pedido
de aula experimental. A chave anon é pública por natureza (já vai no app) e
o banco só libera o que as regras de RLS permitem.

Os textos abaixo espelham lib/arena/screens/publico/*.dart. Ao mudar um
texto do site, mude aqui.
"""
import hashlib
import html
import json
import os
import re
import shutil
import sys
from pathlib import Path
from urllib.parse import quote

sys.path.insert(0, str(Path(__file__).resolve().parent))
from arena_icones import ICONES  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
FONTE = RAIZ / 'web_arena' / 'site'
IMAGENS = RAIZ / 'assets' / 'images' / 'arena'
SITE = 'https://futeboldacriancada.com.br'
P = '/arena/'  # caminho público
e = html.escape

NOME = 'Prof. Fábio Peixoto'
MARCA = 'Prof. Fábio Peixoto — Fabinho Team'  # og:site_name das páginas da Arena
LOCAL = 'Arena coberta — Condomínio Flor do Ananin, Ananindeua/PA'
SOBRE = ('Aulas de Jiu-Jitsu e Treinamento Funcional dentro do condomínio, '
         'para crianças e adultos, com acompanhamento de perto do professor.')
BIO = ('Professor de Jiu-Jitsu e de treinamento funcional, dá aulas na arena '
       'coberta do condomínio para crianças e adultos. Cada aluno é acompanhado '
       'de perto: presença, evolução e graduação ficam registradas.')
MAPA = ('https://www.google.com/maps/search/?api=1&query='
        + quote(LOCAL.replace('Arena coberta — ', ''), safe=''))


def ic(nome, cls=''):
    return (f'<svg class="ic{" " + cls if cls else ""}" viewBox="0 0 24 24" '
            f'aria-hidden="true">{ICONES[nome]}</svg>')


# ============================================================ conteúdo
BENEFICIOS_JJ = [
    ('shield', 'Defesa pessoal', 'Técnicas para sair de situações de risco usando alavanca, não força.'),
    ('psychology', 'Confiança e foco', 'Resolver problemas sob pressão, com calma — no tatame e fora dele.'),
    ('favorite_border', 'Condicionamento', 'Força, resistência e flexibilidade sem perceber que está malhando.'),
]
PARA_QUEM_FUNCIONAL = [
    ('directions_walk', 'Quem está começando', 'Exercícios com o peso do corpo, aprendendo o movimento antes da carga.'),
    ('local_fire_department', 'Quem quer emagrecer', 'Circuitos que aceleram o coração e gastam energia em pouco tempo.'),
    ('fitness_center', 'Quem quer força', 'Exercícios com pesos e com o próprio corpo para ganhar força útil no dia a dia.'),
    ('accessibility_new', 'Quem quer mobilidade', 'Menos dor nas costas e mais disposição para as tarefas da rotina.'),
]
PRIMEIRA_JJ = [
    'Venha com roupa de treino confortável, sem zíper nem botões.',
    'Traga uma garrafa de água.',
    'Unhas das mãos e dos pés cortadas (para não machucar o colega).',
    'Chegue 10 minutos antes para conhecer o professor e o espaço.',
    'O kimono não é exigido na aula experimental — combine com o professor depois.',
]
PRIMEIRA_FUNCIONAL = [
    'Use roupa de treino e tênis confortável.',
    'Traga água e uma toalha pequena.',
    'Avise o professor sobre lesões, dores ou problemas de saúde.',
    'Chegue 10 minutos antes para uma conversa rápida sobre seu objetivo.',
]
FAQ_JJ = [
    ('Preciso ter experiência?', 'Não. A maioria começa do zero. As turmas são preparadas para iniciantes e o professor adapta cada exercício.'),
    ('Com que idade a criança pode começar?', 'A partir dos 4 anos. A turma Kids vai dos 4 aos 15 anos; a partir dos 16, o aluno treina na turma Adulto. Na dúvida, chame o professor pelo formulário.'),
    ('Jiu-Jitsu é perigoso?', 'O treino é controlado: o colega sinaliza quando quer parar (“bater”) e o professor acompanha de perto. Segurança vem antes de tudo.'),
    ('Como funciona a graduação?', 'Cada presença é registrada no sistema. Com tempo de treino e evolução técnica, o aluno recebe graus (listras) e depois a próxima faixa.'),
    ('Preciso morar no condomínio?', 'As aulas acontecem na arena do condomínio. Para visitantes, fale com o professor sobre as regras de acesso.'),
]
# Preços: o professor prefere informar o valor no contato. Com False, os planos
# mostram "Consulte" mesmo que haja preço cadastrado no painel.
MOSTRAR_PRECOS = False
# Grade de Jiu-Jitsu informada pelo Dagoberto em 17/12/2026. Vale enquanto a
# turma não estiver cadastrada no painel; turma cadastrada no painel tem prioridade.
# (nome, dias 1=seg..7=dom, início, fim, público, kids)
GRADE_JJ = [
    ('Jiu-Jitsu Kids', [2, 4], '19:00', '20:00', '4 a 15 anos', True),
    ('Jiu-Jitsu Adulto', [2, 4], '20:00', '21:00', 'a partir de 16 anos', False),
]
# Funcional: seg/qua/sex 19h-20h, informado pelo Dagoberto em 17/12/2026. Idade ainda não informada.
GRADE_FUNCIONAL = [
    ('Funcional (turma única)', [1, 3, 5], '19:00', '20:00', 'Idade a confirmar com o professor'),
]
IDADE_KIDS, IDADE_ADULTO = '4 a 15 anos', 'a partir de 16 anos'
DIAS_CURTOS = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
# Fotos reais (ponha o arquivo em web_arena/site/img/ e a página passa a mostrá-lo).
FOTOS_REAIS = {
    'jiu_jitsu': [
        ('turma-kids.webp', 'Turma Kids de Jiu-Jitsu na arena', 'Foto real da turma Kids'),
        ('tatame-arena.webp', 'Tatame na arena coberta do condomínio', 'Foto real do tatame na arena coberta'),
    ],
    'funcional': [
        ('arena-coberta.webp', 'Arena coberta do Condomínio Flor do Ananin', 'Foto real da arena coberta'),
        ('equipamentos-funcional.webp', 'Equipamentos do treino funcional', 'Foto real dos equipamentos'),
        ('aula-funcional.webp', 'Aula de Funcional na arena', 'Foto real de uma aula de Funcional'),
    ],
}
SECOES_FUNCIONAL = [('treino', 'O treino'), ('horarios', 'Horários'), ('planos', 'Planos'), ('professor', 'Professor')]
POR_QUE = [
    ('roofing', 'Arena coberta', 'Treino garantido com sol ou chuva, dentro do condomínio.'),
    ('groups', 'Turmas por idade', 'Kids e adultos em horários separados, com atenção a cada aluno.'),
    ('verified', 'Acompanhamento', 'Presença, graduação e evolução registradas no sistema.'),
]
FAQ_FUNCIONAL = [
    ('Nunca treinei. Vou conseguir acompanhar?', 'Sim. Cada exercício tem versão mais fácil e mais difícil; você faz no seu ritmo.'),
    ('Qual a diferença para a academia?', 'É em grupo, com o professor corrigindo de perto e treino diferente a cada aula. Ninguém fica sozinho em um aparelho.'),
    ('Quantas vezes por semana devo treinar?', 'Para começar, 2 a 3 vezes por semana já trazem resultado. Veja os horários acima.'),
    ('Tenho alguma lesão. Posso fazer?', 'Conte ao professor antes da aula. Em casos de problema de saúde, traga a liberação do seu médico.'),
    ('A aula experimental é mesmo gratuita?', 'Sim. Deixe seu contato no formulário e o professor combina o melhor dia com você.'),
    ('Quais são os dias e horários?', 'Segunda, quarta e sexta, das 19h às 20h, na arena coberta do condomínio. É um horário único.'),
    ('Tem idade mínima?', 'A idade é combinada com o professor. Informe a idade no formulário e ele orienta.'),
    ('Preciso morar no condomínio?', 'As aulas acontecem na arena do condomínio. Para visitantes, fale com o professor sobre as regras de acesso.'),
    ('Quanto custa?', 'Os valores são passados no contato. Escolha um plano ou deixe seu contato no formulário e o professor responde pelo WhatsApp.'),
]
FAQ_GERAIS = [
    ('A aula experimental é mesmo gratuita?', 'Sim. Deixe seu contato no formulário e o professor combina o melhor dia com você.'),
    ('Posso fazer as duas modalidades?', 'Pode. O plano Combo junta Jiu-Jitsu e Funcional com valor especial.'),
    ('E se chover?', 'A arena é coberta: a aula acontece com sol ou chuva.'),
    ('Como pago a mensalidade?', 'Por Pix, dinheiro ou cartão. O professor envia o lembrete pelo WhatsApp perto do vencimento.'),
]
ROTEIRO_FUNCIONAL = [
    ('10 min', 'Aquecimento e mobilidade', 'Prepara articulações e eleva os batimentos.'),
    ('30 min', 'Circuito principal', 'Estações de força e condicionamento, com tempo e pausa.'),
    ('10 min', 'Core e finalização', 'Abdômen, lombar e um desafio curto para fechar.'),
    ('5 min', 'Alongamento', 'Volta à calma e conversa rápida sobre a próxima aula.'),
]
VALORES = [
    ('handshake', 'Respeito', 'Cumprimentar o colega, ouvir o professor e cuidar de quem treina com você.'),
    ('event_repeat', 'Disciplina', 'Constância vence talento: um treino de cada vez, toda semana.'),
    ('self_improvement', 'Autocontrole', 'Manter a calma sob pressão e pensar antes de agir, dentro e fora do tatame.'),
    ('trending_up', 'Persistência', 'Errar, ajustar e tentar de novo. Cada grau é prova do caminho percorrido.'),
    ('groups_outlined', 'Companheirismo', 'Ninguém evolui sozinho: o colega de treino é parceiro, não adversário.'),
]
PROGRAMAS = [
    ('kids', 'Kids', 'child_care', 'Aprender brincando, crescer com limites.', [
        'Jogos e brincadeiras que ensinam a técnica',
        'Foco, respeito e autocontrole',
        'Faixas infantis: cada conquista é comemorada',
        'Pais acompanham presença e graduação',
    ]),
    ('adulto', 'Adulto', 'sports_martial_arts', 'Para quem está começando ou voltando a treinar.', [
        'Fundamentos explicados passo a passo',
        'Defesa pessoal com técnica e alavanca',
        'Condicionamento e alívio do estresse',
        'Treino no seu ritmo, sem competição obrigatória',
    ]),
]
# (arquivo, nome, descrição, foco vertical de -1 a 1)
CENAS = [
    ('raspagem', 'Raspagem', 'De baixo, os pés tiram o adversário do chão.', -0.1),
    ('guarda-fechada', 'Guarda fechada', 'Controle com as pernas, mesmo de costas.', 0.3),
    ('passagem-de-guarda', 'Passagem de guarda', 'Vencer as pernas para chegar ao controle.', 0.2),
    ('controle-lateral', 'Controle lateral', 'Peso, pressão e posição antes de atacar.', 0.4),
    ('cem-quilos', 'Cem quilos', 'Peito com peito: imobilização por cima.', 0.3),
    ('pegada-nas-costas', 'Pegada nas costas', 'Ganchos e pegada: a posição mais forte do Jiu-Jitsu.', 0.2),
]
# Faixas (nome, cor base, listra, infantil) — espelha lib/arena/models/faixa.dart
FAIXAS = [
    ('Branca', '#F5F5F5', None, False),
    ('Cinza e Branca', '#9E9E9E', '#FFFFFF', True), ('Cinza', '#9E9E9E', None, True),
    ('Cinza e Preta', '#9E9E9E', '#111111', True), ('Amarela e Branca', '#F2C200', '#FFFFFF', True),
    ('Amarela', '#F2C200', None, True), ('Amarela e Preta', '#F2C200', '#111111', True),
    ('Laranja e Branca', '#EF6C00', '#FFFFFF', True), ('Laranja', '#EF6C00', None, True),
    ('Laranja e Preta', '#EF6C00', '#111111', True), ('Verde e Branca', '#2E7D32', '#FFFFFF', True),
    ('Verde', '#2E7D32', None, True), ('Verde e Preta', '#2E7D32', '#111111', True),
    ('Azul', '#1565C0', None, False), ('Roxa', '#6A1B9A', None, False),
    ('Marrom', '#5D4037', None, False), ('Preta', '#111111', None, False),
]


# ============================================================ blocos comuns
REDES = (('whatsapp', 'WhatsApp'), ('instagram', 'Instagram'), ('facebook', 'Facebook'), ('youtube', 'YouTube'))


def redes(onde, wpp_mod=''):
    """Ícones redondos das redes. Cada um só aparece quando o professor preenche o link no painel."""
    itens = []
    for rede, nome in REDES:
        if rede == 'whatsapp':
            attrs = f'href="https://wa.me/" data-wpp="redes_{onde}" data-wpp-mod="{wpp_mod}" data-so-fone'
        else:
            attrs = f'href="https://www.{rede}.com/" data-rede="{rede}"'
        itens.append(f'<a {attrs} hidden target="_blank" rel="noopener" aria-label="{nome} do professor" '
                     f'title="{nome}">{ic(rede)}</a>')
    return f'<div class="redes redes-{onde}" data-redes hidden>{"".join(itens)}</div>'


def topo(atual, jj=False):
    def link(href, texto, ativo):
        cur = ' aria-current="page"' if ativo else ''
        return f'<a href="{href}"{cur}>{texto}</a>'
    if jj:
        marca = (f'<img class="logo" src="{P}img/fabinho-team.svg" width="56" height="56" alt="">'
                 f'<span><span class="nome-longo" data-cfg="nome">{NOME}</span>'
                 '<span class="nome-curto">Prof. Fábio</span><small>FABINHO TEAM JIU-JITSU</small></span>')
    else:
        marca = (ic('sports_martial_arts') + f'<span class="nome-longo" data-cfg="nome">{NOME}</span>'
                 '<span class="nome-curto">Prof. Fábio</span>')
    paginas = [link(P, 'Início', atual == 'inicio'), link(P + 'jiu-jitsu', 'Jiu-Jitsu', atual == 'jiu_jitsu'),
               link(P + 'funcional', 'Funcional', atual == 'funcional')]
    if atual == 'funcional':
        # Página de Funcional: o topo navega pelas seções; as outras páginas ficam no menu.
        marca = (ic('sports_martial_arts') + f'<span class="nome-longo"><span data-cfg="nome">{NOME}</span>'
                 '<small>JIU-JITSU &amp; FUNCIONAL</small></span><span class="nome-curto">Prof. Fábio</span>')
        ancoras = [f'<a href="#{i}">{t}</a>' for i, t in SECOES_FUNCIONAL]
        nav = ''.join(ancoras)
        menu = ''.join(f'<li>{a}</li>' for a in ancoras) + '<li><hr></li>' + ''.join(
            f'<li>{a}</li>' for a in (paginas[0], paginas[1]))
    else:
        nav = ''.join(paginas)
        menu = ''.join(f'<li>{a}</li>' for a in paginas) + '<li><hr></li>'
    # Na marca com subtítulo visível, o nome acessível é o próprio texto (evita divergência rótulo × texto).
    rotulo = '' if atual == 'funcional' or jj else f' aria-label="{NOME} — página inicial"'
    wpp_mod = '' if atual == 'inicio' else atual
    return f'''<a class="pular" href="#conteudo">Pular para o conteúdo</a>
<div class="barra-topo"><div class="in"><span>{ic('place')}<span data-cfg="local">{e(LOCAL)}</span></span>{redes('topo', wpp_mod)}</div></div>
<header class="topo"><div class="in">
  <a class="marca" href="{P}"{rotulo}>{marca}</a>
  <nav class="nav" aria-label="{'Seções' if atual == 'funcional' else 'Páginas'}">{redes('nav', wpp_mod)}{nav}<a class="prof" href="{P}app/">{ic('lock_outline')}Área do Professor</a></nav>
  <details class="menu"><summary aria-label="Menu">{ic('menu')}</summary>
    <ul>{menu}<li><a href="{P}app/">Área do Professor</a></li><li class="redes-menu">{redes('menu', wpp_mod)}</li></ul>
  </details>
</div></header>'''


def secao(titulo, conteudo, sub=None, branca=False, id_=None, extra=''):
    s = f'<p class="sec-s">{sub}</p>' if sub else ''
    i = f' id="{id_}"' if id_ else ''
    return (f'<section class="sec{" branca" if branca else ""}"{i}{extra}><div class="wrap">'
            f'<h2 class="t sec-t">{titulo}</h2>{s}<div class="sec-c">{conteudo}</div></div></section>')


def botoes_chamada():
    return (f'<div class="btns"><a class="btn btn-ouro" href="#formulario" data-agendar>{ic("sports_martial_arts")}'
            f'Agendar aula experimental grátis</a><a class="btn btn-claro" href="#horarios">{ic("schedule")}Ver horários</a></div>')


def ilus(nome, alt='', eager=False):
    carga = '' if eager else ' loading="lazy"'
    return (f'<div class="ilus"><img src="{P}img/{nome}.svg" width="600" height="400" alt="{e(alt)}"'
            f'{carga} decoding="async"></div>')


def vezes(n):
    return f'{n} vez por semana' if n == 1 else f'{n} vezes por semana'


def cartao_turma(nome, dias, ini, fim, publico, mod='jiu_jitsu'):
    m = lambda h: int(h[:2]) * 60 + int(h[3:])
    chip = (f'<span class="chip fun">{ic("fitness_center")}Funcional</span>' if mod == 'funcional'
            else f'<span class="chip">{ic("sports_martial_arts")}Jiu-Jitsu</span>')
    return (f'<li class="cartao turma">{chip}'
            f'<h3 class="t">{nome}</h3><p class="dias">{" · ".join(DIAS_CURTOS[d - 1] for d in dias)}</p>'
            f'<p>{ini} às {fim} ({m(fim) - m(ini)} min)</p><p class="p">{publico}</p>'
            f'<p class="v">{vezes(len(dias))}</p></li>')


def fotos_reais(mod):
    h = ''
    for arq, alt, rotulo in FOTOS_REAIS[mod]:
        if (FONTE / 'img' / arq).exists():
            h += (f'<figure class="foto-real"><img src="{P}img/{arq}" width="800" height="600" alt="{e(alt)}" '
                  f'loading="lazy" decoding="async"></figure>')
        else:
            # Sem foto enviada: espaço reservado, sem foto de banco de imagem.
            h += (f'<figure class="foto-real vaga">{ic("photo_camera")}<figcaption>{rotulo}<br>'
                  '<small>em breve</small></figcaption></figure>')
    return f'<div class="fotos-reais">{h}</div>'


def horarios(mod, titulo, extra=''):
    corpo, vazio = '', ''
    if mod in ('jiu_jitsu', 'todas'):
        corpo += ''.join(cartao_turma(n, d, i, f, pub) for n, d, i, f, pub, _ in GRADE_JJ)
    if mod in ('funcional', 'todas'):
        corpo += ''.join(cartao_turma(n, d, i, f, pub, 'funcional') for n, d, i, f, pub in GRADE_FUNCIONAL)
    if not corpo:
        vazio = '<p class="centro" data-vazio>Grade em montagem — fale com o professor pelo formulário abaixo.</p>'
    return secao(titulo, f'<ul class="grade" data-horarios="{mod}">{corpo}</ul>{vazio}{extra}',
                 'Grade semanal na arena coberta do condomínio.', branca=True, id_='horarios')


def planos(mod):
    itens = [
        ('Jiu-Jitsu', 'Turmas de Jiu-Jitsu', 'jiu_jitsu', 'sports_martial_arts', mod == 'jiu_jitsu'),
        ('Funcional', 'Turmas de Funcional', 'funcional', 'fitness_center', mod == 'funcional'),
        ('Combo', 'Jiu-Jitsu + Funcional', 'combo', 'workspace_premium', mod is None),
    ]
    if mod == 'funcional':
        itens = [itens[1], itens[0], itens[2]]  # na página de Funcional, o Funcional vem primeiro
    h = ''
    for nome, desc, chave, icone, dest in itens:
        btn = 'btn btn-ouro' if dest else 'btn btn-linha'
        h += (f'<li class="cartao plano{" destaque" if dest else ""}">{ic(icone, "g")}'
              f'<h3 class="t">{nome}</h3><p class="desc">{desc}</p>'
              f'<p class="t preco" data-preco="{chave}">Consulte</p><p class="mes" data-mes hidden>por mês</p>'
              f'<a class="{btn}" href="#formulario" data-plano="{nome}">Quero este plano</a></li>')
    if mod:
        h += (f'<li class="cartao plano gratis">{ic("card_giftcard", "g")}<h3 class="t">Aula experimental</h3>'
              '<p class="desc">Sem compromisso</p><p class="t preco">Grátis</p>'
              '<p class="obs">Venha de roupa de treino e traga água. Veja abaixo como se preparar.</p></li>')
    return secao('Planos', f'<ul class="grade">{h}</ul>',
                 'Mensalidade simples. Quer as duas modalidades? Veja o Combo.', id_='planos')


def primeira_aula(itens, ilustracao):
    lis = ''.join(f'<li>{ic("check_circle")}<span>{e(i)}</span></li>' for i in itens)
    corpo = (f'<div class="duas"><div style="max-width:460px;width:100%;justify-self:center">{ilus(ilustracao)}</div>'
             f'<div class="cartao" style="padding:24px"><ul class="lista-check">{lis}</ul></div></div>')
    return secao('Sua primeira aula', corpo, 'O que levar e como se preparar.')


def perguntas(lista, idade=False):
    h = ''
    for p, r in lista:
        attr = ' data-faq-idade' if idade and p.startswith('Com que idade') else ''
        h += f'<details><summary>{e(p)}{ic("expand_more")}</summary><p{attr}>{e(r)}</p></details>'
    return secao('Perguntas frequentes', f'<div class="cartao faq">{h}</div>')


def formulario(mod):
    def opcao(valor, rotulo, icone):
        marcado = ' checked' if valor == mod else ''
        return (f'<label><input type="radio" name="modalidade" value="{valor}"{marcado}>'
                f'{ic(icone)}{rotulo}</label>')
    exemplo = ('Ex.: perder peso, ganhar condicionamento, voltar a treinar' if mod == 'funcional'
               else 'Ex.: para meu filho / para mim, iniciante')
    corpo = f'''<div class="cartao form">
<form id="form-aula" novalidate>
  <fieldset style="border:0;margin:0;padding:0"><legend class="sr-only">Modalidade</legend>
  <div class="seg">{opcao('jiu_jitsu', 'Jiu-Jitsu', 'sports_martial_arts')}{opcao('funcional', 'Funcional', 'fitness_center')}</div></fieldset>
  <label class="campo"><span>Seu nome</span><input name="nome" autocomplete="name" autocapitalize="words" aria-describedby="erro-nome" required><em id="erro-nome" data-erro="nome" hidden></em></label>
  <label class="campo"><span>WhatsApp</span><input name="whatsapp" type="tel" inputmode="tel" autocomplete="tel" placeholder="(91) 9 0000-0000" aria-describedby="erro-whatsapp" required><em id="erro-whatsapp" data-erro="whatsapp" hidden></em></label>
  <label class="campo"><span>Idade de quem vai treinar (opcional)</span><input name="idade" type="number" inputmode="numeric" min="3" max="99" placeholder="Ex.: 8"></label>
  <label class="campo" data-campo-horario hidden><span>Dia e horário da aula experimental (opcional)</span><select name="horario"><option value="">Sem preferência</option></select></label>
  <label class="campo"><span>Objetivo ou observação (opcional)</span><input name="obs" placeholder="{exemplo}"></label>
  <input type="hidden" name="plano"><p class="plano-esc" data-plano-esc hidden>Plano escolhido: <b></b></p>
  <p class="priv">Seu nome e WhatsApp são usados só para o professor combinar a aula experimental com você.</p>
  <p class="erro" role="alert" hidden>Não conseguimos enviar agora. Tente de novo ou chame no WhatsApp.</p>
  <button class="btn btn-verde enviar" type="submit">Quero minha aula experimental</button>
</form>
<div id="form-ok" class="ok" role="status" tabindex="-1" hidden>{ic('check_circle')}<h3 class="t">Pedido enviado!</h3><p>Em breve o professor entra em contato. Oss! 🥋</p></div>
</div>'''
    return secao('Aula experimental grátis', corpo,
                 'Deixe seu contato e o professor responde pelo WhatsApp.', id_='formulario')


# Credencial informada pelo Dagoberto (17/12): faixa preta, diplomado pela CBJJ e pela IBJJF.
CREDENCIAL = 'Faixa preta de Jiu-Jitsu, diplomado pela CBJJ e pela IBJJF'
SELOS = ('<ul class="selos">'
         f'<li>{ic("verified")}<span>Diplomado pela <abbr title="Confederação Brasileira de Jiu-Jitsu">CBJJ</abbr></span></li>'
         f'<li>{ic("verified")}<span>Diplomado pela <abbr title="International Brazilian Jiu-Jitsu Federation">IBJJF</abbr></span></li>'
         '</ul>')


def professor_claro(foto=True):
    retrato = (f'<div class="anel"><img src="{P}img/prof_fabio.jpg" width="180" height="180" alt="{NOME}" loading="lazy"></div>'
               if foto else '')
    return f'''<section class="prof" id="professor"><div class="in">
<h2 class="t">Quem é o professor</h2>
<div class="lado{'' if foto else ' so-texto'}">{retrato}
<div><h3 class="t" data-cfg="nome">{NOME}</h3><p class="esp">Jiu-Jitsu &amp; Funcional</p><p class="cred">{ic('verified')}<span>{CREDENCIAL}</span></p><p class="bio" data-cfg="bio">{e(BIO)}</p></div></div>
</div></section>'''


def depoimentos_claros():
    return ('<section class="sec branca" data-depos="claro" hidden><div class="wrap"><h2 class="t sec-t">Quem treina, recomenda</h2>'
            '<ul class="grade sec-c" data-depos-lista></ul></div></section>')


def outra(mod):
    if mod == 'jiu_jitsu':
        nome, href, icone, chamada = 'Funcional', 'funcional', 'fitness_center', 'Força, condicionamento e mobilidade no seu ritmo.'
    else:
        nome, href, icone, chamada = 'Jiu-Jitsu', 'jiu-jitsu', 'sports_martial_arts', 'Defesa pessoal, disciplina e graduação por faixas.'
    return (f'<section class="outra"><div class="in"><h2 class="t">Que tal combinar com {nome}?</h2>'
            f'<a class="btn btn-verde" href="{P}{href}">{ic(icone)}Conhecer o {nome}</a><p>{chamada}</p></div></section>')


def rodape(mod):
    wpp_mod = '' if mod == 'inicio' else mod
    return f'''<footer class="rodape"><div class="wrap">
<div class="logos"><img src="{P}img/futebol-criancada.webp" width="40" height="40" alt="Futebol da Criançada" loading="lazy">{ic('add')}<img class="r" src="{P}img/prof_fabio.jpg" width="40" height="40" alt="" loading="lazy"></div>
<b data-cfg="nome">{NOME}</b><p class="local" data-cfg="local">{e(LOCAL)}</p>
{redes('rodape', wpp_mod)}
<div class="btns">
  <a class="btn btn-wpp" href="https://wa.me/" data-wpp="rodape" data-wpp-mod="{wpp_mod}" data-so-fone hidden target="_blank" rel="noopener">{ic('chat')}Falar no WhatsApp</a>
  <a class="btn btn-linha-ouro" href="tel:" data-ligar data-so-fone hidden>{ic('call')}Ligar · <span data-fone></span></a>
  <a class="btn btn-linha-ouro" data-mapa href="{MAPA}" target="_blank" rel="noopener">{ic('place')}Ver no Google Maps</a>
</div>
<div class="links"><a href="/">Conheça o Futebol da Criançada</a><a href="https://www.instagram.com/" data-insta hidden target="_blank" rel="noopener"></a></div>
</div></footer>
<a class="fab" href="https://wa.me/" data-wpp="botao_flutuante" data-wpp-mod="{wpp_mod}" data-so-fone hidden target="_blank" rel="noopener" aria-label="Falar com o professor no WhatsApp" title="Falar com o professor no WhatsApp">{ic('chat')}</a>'''


def por_que(branca=False):
    itens = ''.join(f'<li><span class="bolinha g">{ic(i)}</span><div><h3 class="t">{t}</h3><p>{x}</p></div></li>'
                    for i, t, x in POR_QUE)
    return secao('Por que treinar aqui', f'<div class="duas">{ilus("arena")}<ul class="itens">{itens}</ul></div>', branca=branca)


def onde(ilustracao='funcional'):
    corpo = (f'<div class="duas"><div class="cartao roteiro"><h3 class="t" style="font-size:22px">Arena coberta — Flor do Ananin</h3>'
             '<p style="margin-top:8px;line-height:1.5">As aulas são na arena coberta do condomínio. É coberta, então chuva não cancela aula.</p>'
             f'<p style="margin-top:12px;color:var(--sec2)" data-cfg="local">{e(LOCAL)}</p>'
             f'<div class="btns" style="margin-top:18px"><a class="btn btn-verde" data-mapa href="{MAPA}" target="_blank" rel="noopener">{ic("place")}Ver no Google Maps</a>'
             f'<a class="btn btn-linha" href="#formulario" data-agendar>Agendar aula</a></div></div>{ilus(ilustracao)}</div>')
    return secao('Onde treinar', corpo, 'Dentro do Condomínio Flor do Ananin, em Ananindeua/PA.', branca=True)


def faixa(nome, base, listra, graus, w, h):
    ponta = '#B71C1C' if nome == 'Preta' else '#000'
    rot = nome if graus <= 0 else f'{nome} · {graus} {"grau" if graus == 1 else "graus"}'
    l = f'<i class="l" style="background:{listra}"></i>' if listra else ''
    g = '<i></i>' * graus
    return (f'<span class="faixa" role="img" aria-label="Faixa {rot}" style="width:{w}px;height:{h}px;background:{base}">'
            f'{l}<span class="p" style="background:{ponta}">{g}</span></span>')


# ============================================================ páginas
def pagina_inicio():
    portas = ''
    for slug, nome, cor, chip_cls, icone, chamada, arte in (
            ('jiu-jitsu', 'Jiu-Jitsu', '#14294A', '', 'sports_martial_arts', 'Defesa pessoal, disciplina e graduação por faixas.', 'jiu-jitsu'),
            ('funcional', 'Funcional', '#1F6B33', ' fun', 'fitness_center', 'Força, condicionamento e mobilidade no seu ritmo.', 'funcional')):
        portas += (f'<a class="cartao porta" href="{P}{slug}">{ilus(arte)}<div class="c">'
                   f'<span class="chip{chip_cls}">{ic(icone)}{nome}</span>'
                   f'<h3 class="t" style="color:{cor}">{nome}</h3><p>{chamada}</p>'
                   f'<span class="ir" style="color:{cor}">Conhecer o {nome}{ic("arrow_forward")}</span></div></a>')
    local_curto = LOCAL.split('—')[-1].strip()
    return f'''<main id="conteudo">
<section class="hero ini"><div class="wrap in">
  <div class="foto-anel"><img src="{P}img/prof_fabio.jpg" width="240" height="240" alt="{NOME}" fetchpriority="high"></div>
  <div class="txt">
    <span class="selo">FUTEBOL DA CRIANÇADA · PARCERIA</span>
    <h1 class="t nome" style="text-transform:uppercase" data-cfg="nome">{NOME}</h1>
    <p class="t linha">JIU-JITSU &amp; FUNCIONAL<span class="ouro">  ·  <span data-cfg="local-curto">{e(local_curto)}</span></span></p>
    <p class="sobre" data-cfg="sobre">{e(SOBRE)}</p>
    {botoes_chamada()}
  </div>
</div></section>
{secao('Duas modalidades, um só lugar', f'<div class="portas">{portas}</div>', 'Escolha uma ou combine as duas.')}
{por_que(branca=True)}
{horarios('todas', 'Horários')}
{planos(None)}
{professor_claro()}
{depoimentos_claros()}
{perguntas(FAQ_GERAIS)}
{formulario('jiu_jitsu')}
</main>'''


def pagina_404():
    links = ''.join(f'<a class="btn {c}" href="{P}{h}">{t}</a>' for h, t, c in (
        ('', 'Início da Arena', 'btn-verde'), ('jiu-jitsu', 'Jiu-Jitsu', 'btn-linha'), ('funcional', 'Funcional', 'btn-linha')))
    return f'''<main id="conteudo">
<section class="sec"><div class="wrap" style="text-align:center;padding-block:48px">
  <h1 class="t sec-t">Página não encontrada</h1>
  <p class="sec-s">O endereço pode ter sido digitado errado. Escolha para onde ir:</p>
  <div class="btns" style="justify-content:center;margin-top:24px;flex-wrap:wrap">{links}</div>
</div></section>
</main>'''


def pagina_jiu_jitsu():
    figs, barras = '', ''
    for i, (arq, nome, desc, foco) in enumerate(CENAS):
        y = round((foco + 1) / 2 * 100)
        srcset = f'{P}img/topo/{arq}-720.webp 720w, {P}img/topo/{arq}-1280.webp 1280w'
        sizes = '(min-width: 900px) 70vw, 100vw'
        if i == 0:
            img = (f'<img src="{P}img/topo/{arq}-720.webp" srcset="{srcset}" sizes="{sizes}" width="1280" height="720" '
                   f'alt="Jiu-Jitsu: {e(nome.lower())}" fetchpriority="high" style="object-position:50% {y}%">')
        else:
            img = (f'<img data-srcset="{srcset}" data-sizes="{sizes}" width="1280" height="720" '
                   f'alt="Jiu-Jitsu: {e(nome.lower())}" style="object-position:50% {y}%">')
        on = ' class="on"' if i == 0 else ''
        atual = ' aria-current="true"' if i == 0 else ''
        figs += f'<figure{on} data-nome="{e(nome)}" data-desc="{e(desc)}">{img}</figure>'
        barras += f'<button type="button" aria-label="Ver {e(nome)}"{on}{atual}><i></i></button>'
    ben = ''.join(f'<li>{ic(i)}<h3 class="d">{t}</h3><p>{x}</p></li>' for i, t, x in BENEFICIOS_JJ)
    val = ''.join(f'<li class="valor">{ic(i)}<h3 class="d">{t}</h3><p>{x}</p></li>' for i, t, x in VALORES)
    progs = ''
    for chave, nome, icone, chamada, pontos in PROGRAMAS:
        pts = ''.join(f'<li>– {p}</li>' for p in pontos)
        idade = IDADE_KIDS if chave == 'kids' else IDADE_ADULTO
        hors = ''.join(f'<li class="hor-jj">{" · ".join(DIAS_CURTOS[d - 1] for d in g[1])} · {g[2]}</li>'
                       for g in GRADE_JJ if g[5] == (chave == 'kids'))
        progs += (f'<li data-prog="{chave}"><h3 class="d">{nome}</h3><p class="idade" data-idade>{idade}</p>'
                  f'<span class="circ">{ic(icone)}</span><p class="d cham">{chamada}</p>'
                  f'<ul class="pts">{pts}</ul><ul data-hors>{hors}</ul></li>')
    def rotulo_grau(g):
        return 'sem grau' if g == 0 else f'{g} grau' if g == 1 else f'{g} graus'
    graus = ''.join(f'<li>{faixa("Branca", "#F5F5F5", None, g, 70, 14)}{rotulo_grau(g)}</li>' for g in range(5))
    infantis = [f for f in FAIXAS if f[3] or f[0] == 'Branca']
    adultas = [f for f in FAIXAS if not f[3]]

    def trilha(titulo, sub, lista):
        lis = ''.join(f'<li>{faixa(n, b, l, 0, 96, 16)}{n}</li>' for n, b, l, _ in lista)
        return f'<div class="cartao trilha"><h3 class="t">{titulo}</h3><p class="s">{sub}</p><ul>{lis}</ul></div>'

    faixas = (f'<ul class="graus">{graus}</ul><div style="margin-top:8px">'
              f'{trilha("Faixas infantis", "de 4 a 15 anos", infantis)}{trilha("Faixas adultas", "a partir de 16 anos", adultas)}</div>')
    return f'''<main id="conteudo">
<section class="car" aria-label="Apresentação">
  <div class="fotos">{figs}</div><div class="veu"></div><div class="veu2"></div>
  <div class="conteudo"><div class="wrap12"><div class="txt">
    <img class="logo" src="{P}img/fabinho-team.svg" width="110" height="110" alt="Fabinho Team Jiu-Jitsu">
    <p class="etq">JIU-JITSU · KIDS E ADULTO</p>
    <h1 class="d tit-duplo"><span>Mais forte, mais calmo,</span> <span class="ouro">mais confiante.</span></h1>
    <p class="sub">Jiu-Jitsu para crianças e adultos na arena coberta do condomínio. Defesa pessoal, disciplina e condicionamento, do primeiro treino à faixa preta.</p>
    <div class="btns"><a class="bjj" href="#formulario" data-agendar>Agendar aula experimental</a><a class="bjj vazio" href="#turmas">Turma Kids</a></div>
  </div></div></div>
  <div class="base"><div class="wrap12"><div class="painel">
    <div class="leg-linha"><div class="leg" aria-live="polite"><small>POSIÇÃO 1/{len(CENAS)}</small><strong class="d">{CENAS[0][1]}</strong><span>{CENAS[0][2]}</span></div>
      <button type="button" class="seta pausa" aria-label="Pausar apresentação" aria-pressed="false">{ic('pause')}{ic('play_arrow')}</button><button type="button" class="seta" aria-label="Anterior">{ic('chevron_left')}</button><button type="button" class="seta" aria-label="Próxima">{ic('chevron_right')}</button></div>
    <div class="barras">{barras}</div>
  </div></div></div>
</section>
<section class="bloco grafite"><div class="wrap12">
  <h2 class="d ben-t">O que o Jiu-Jitsu faz por você</h2><ul class="ben">{ben}</ul>
  <div class="ben-cta"><a class="fone-jj" href="https://wa.me/" data-wpp="beneficios" data-wpp-mod="jiu_jitsu" data-so-fone hidden target="_blank" rel="noopener">{ic('chat_outlined')}<span data-fone></span></a>
  <a class="bjj" href="#formulario" data-agendar>Agendar aula experimental</a></div>
</div></section>
<section class="pjj"><span class="oss d" aria-hidden="true">OSS</span><div class="wrap12 in">
  <div class="retrato"><span class="glow"></span><img class="marca-fundo" src="{P}img/fabinho-team.svg" alt="" loading="lazy"><span class="anel"></span>
    <img class="foto" src="{P}img/prof_fabio_recorte-480.webp" srcset="{P}img/prof_fabio_recorte-320.webp 320w, {P}img/prof_fabio_recorte-480.webp 480w, {P}img/prof_fabio_recorte-640.webp 640w" sizes="(min-width: 900px) 385px, 280px" width="640" height="999" alt="{NOME}" loading="lazy" decoding="async"></div>
  <div class="txt"><p class="rotulo">O PROFESSOR</p>
    <h2 class="d tit-duplo"><span class="vazado" data-cfg="nome-1">Fábio</span> <span class="ouro" data-cfg="nome-2">Peixoto</span></h2>
    <p class="grad">FAIXA PRETA · FABINHO TEAM JIU-JITSU</p>
    {SELOS}
    <p class="bio" data-cfg="bio">{e(BIO)}</p>
    <a class="bjj" href="#formulario">Fale com o professor</a></div>
</div></section>
<section class="bloco branco"><div class="wrap12">
  <h2 class="d val-t tit-duplo"><span>Mais que técnica</span> <span class="ouro">Os valores do tatame</span></h2>
  <p class="val-s">O que se aprende no treino vai junto para casa, para a escola e para o trabalho.</p>
  <ul class="valores">{val}</ul>
</div></section>
<section class="bloco grafite" id="turmas"><div class="wrap12">
  <h2 class="d prog-t">Uma turma para cada fase</h2>
  <p class="prog-s">Cada um evolui no seu tempo: corpo, cabeça e valores, etapa por etapa.</p>
  <ul class="progs">{progs}</ul>
</div></section>
{secao('Como funciona a graduação', faixas, 'Cada presença conta. Com tempo de treino e evolução, vêm os graus (listras brancas na ponta preta) e depois a próxima faixa.')}
{horarios('jiu_jitsu', 'Horários de Jiu-Jitsu', fotos_reais('jiu_jitsu'))}
<section class="bloco preto conv"><div class="wrap12">
  <h2 class="d tit-duplo"><span>A primeira aula é por nossa conta.</span> <span class="ouro">Venha conhecer o tatame!</span></h2>
  <a class="bjj" href="#formulario" data-agendar>Quero agendar</a>
</div></section>
<section class="bloco grafite" data-depos="jj" hidden><div class="wrap12 djj">
  <div><p class="rot">DEPOIMENTOS</p><h2 class="d tit-duplo"><span class="vazado">Quem treina,</span> <span class="ouro">recomenda.</span></h2>
  <p class="s">Palavras de alunos e famílias da arena.</p></div>
  <div data-depos-lista></div>
</div></section>
{planos('jiu_jitsu')}
{primeira_aula(PRIMEIRA_JJ, 'primeira-aula')}
{perguntas(FAQ_JJ, idade=True)}
{onde('arena')}
{formulario('jiu_jitsu')}
{outra('jiu_jitsu')}
</main>'''


PAGINAS = [
    # arquivo, chave, título (≤ 60), descrição (≤ 155), caminho, conteúdo, jj
    ('index.html', 'inicio', 'Jiu-Jitsu e Funcional em Ananindeua | Prof. Fábio Peixoto',
     'Aulas de Jiu-Jitsu e treinamento funcional para crianças e adultos na arena coberta '
     'do Condomínio Flor do Ananin, Ananindeua-PA. Aula experimental grátis.', '', pagina_inicio, False),
    ('jiu-jitsu.html', 'jiu_jitsu', 'Jiu-Jitsu Kids e Adulto em Ananindeua | Prof. Fábio Peixoto',
     'Jiu-Jitsu Kids e Adulto com o Prof. Fábio Peixoto, faixa preta. Defesa pessoal, disciplina '
     'e graduação por faixas no Flor do Ananin. Aula grátis.', 'jiu-jitsu', pagina_jiu_jitsu, True),
    ('funcional.html', 'funcional', 'Treino Funcional em Ananindeua | Prof. Fábio Peixoto',
     'Treino funcional em grupo: força, condicionamento e mobilidade no seu ritmo, na arena coberta '
     'do Flor do Ananin, Ananindeua-PA. Aula grátis.', 'funcional', None, False),
    # Fora do sitemap e com noindex: o Netlify serve esta página com status 404 (ver _redirects).
    ('404.html', 'nao_encontrada', 'Página não encontrada | Prof. Fábio Peixoto',
     'Este endereço não existe. Veja as aulas de Jiu-Jitsu e Funcional do Prof. Fábio Peixoto.',
     '', pagina_404, False),
]
for _arq, _ch, _t, _d, *_ in PAGINAS:
    assert len(_t) <= 60 and len(_d) <= 155, f'{_arq}: título {len(_t)} / descrição {len(_d)} caracteres'


def limpar(s):
    s = (s or '').strip()
    while len(s) >= 2 and s[0] == s[-1] and s[0] in '"\'':
        s = s[1:-1].strip()
    return s


def versionar(destino, nome, dados):
    """Grava s/<nome>.<hash>.<ext> (cache longo) e devolve o caminho público."""
    base, ext = nome.rsplit('.', 1)
    h = hashlib.sha256(dados).hexdigest()[:10]
    arq = f'{base}.{h}.{ext}'
    (destino / 's' / arq).write_bytes(dados)
    return f'{P}s/{arq}'


def analytics_js(ga4):
    if ga4:
        g = json.dumps(ga4)
        return (f"window.dataLayer=window.dataLayer||[];function gtag(){{dataLayer.push(arguments);}}"
                f"gtag('js',new Date());gtag('config',{g});"
                "window.arenaTrack=function(n,p){gtag('event',n,p||{});};")
    return 'window.arenaTrack=function(){};'


def metas(titulo, desc, caminho, cor='#14294A', robots=''):
    """Título, descrição, canonical, Open Graph e ícones (iguais em todas as páginas)."""
    url = f'{SITE}{P}{caminho}'
    img = f'{SITE}{P}og-image.jpg'
    t, d = e(titulo), e(desc)
    # Página com noindex (404) não declara canonical nem og:url: não é versão de outra página.
    rb = f'\n<meta name="robots" content="{robots}">' if robots else f'\n<link rel="canonical" href="{url}">'
    og_url = '' if robots else f'\n<meta property="og:url" content="{url}">'
    return f'''<title>{t}</title>
<meta name="description" content="{d}">{rb}
<meta name="theme-color" content="{cor}">
<meta property="og:type" content="website">
<meta property="og:locale" content="pt_BR">
<meta property="og:site_name" content="{e(MARCA)}">
<meta property="og:title" content="{t}">
<meta property="og:description" content="{d}">{og_url}
<meta property="og:image" content="{img}">
<meta property="og:image:type" content="image/jpeg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="Prof. Fábio Peixoto de kimono — Jiu-Jitsu &amp; Funcional">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="{t}">
<meta name="twitter:description" content="{d}">
<meta name="twitter:image" content="{img}">
<link rel="icon" type="image/png" sizes="64x64" href="{P}img/favicon-64.png">
<link rel="apple-touch-icon" href="{P}img/apple-touch-icon.png">'''


def _horarios_ld():
    """openingHoursSpecification a partir das grades padrão (aulas, não expediente)."""
    dias = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
    grade = [(d, i, f) for _, d, i, f, *_ in GRADE_JJ + GRADE_FUNCIONAL]
    return [{'@type': 'OpeningHoursSpecification', 'dayOfWeek': [dias[x - 1] for x in d],
             'opens': i, 'closes': f} for d, i, f in grade]


def json_ld(chave):
    """Dados estruturados: local (arena), professor e, quando a página mostra, as perguntas frequentes."""
    arena = {
        '@type': ['SportsActivityLocation', 'LocalBusiness'], '@id': f'{SITE}{P}#arena',
        'name': f'Arena Flor do Ananin — {NOME}', 'url': f'{SITE}{P}', 'image': f'{SITE}{P}og-image.jpg',
        'description': SOBRE,
        'address': {'@type': 'PostalAddress', 'streetAddress': 'Condomínio Flor do Ananin',
                    'addressLocality': 'Ananindeua', 'addressRegion': 'PA', 'addressCountry': 'BR'},
        'openingHoursSpecification': _horarios_ld(),
        'employee': {'@id': f'{SITE}{P}#professor'},
    }
    prof = {
        '@type': 'Person', '@id': f'{SITE}{P}#professor', 'name': NOME,
        'jobTitle': 'Professor de Jiu-Jitsu e de treinamento funcional',
        'description': 'Faixa preta de Jiu-Jitsu, diplomado pela CBJJ e pela IBJJF. ' + BIO,
        'image': f'{SITE}{P}img/prof_fabio.jpg', 'worksFor': {'@id': f'{SITE}{P}#arena'},
        'knowsAbout': ['Jiu-Jitsu', 'Treinamento funcional'],
    }
    grafo = [arena, prof]
    faq = {'inicio': FAQ_GERAIS, 'jiu_jitsu': FAQ_JJ, 'funcional': FAQ_FUNCIONAL}.get(chave)
    if faq:
        grafo.append({'@type': 'FAQPage', 'mainEntity': [
            {'@type': 'Question', 'name': q, 'acceptedAnswer': {'@type': 'Answer', 'text': r}} for q, r in faq]})
    dados = json.dumps({'@context': 'https://schema.org', '@graph': grafo}, ensure_ascii=False)
    return '\n<script type="application/ld+json">' + dados.replace('</', '<\\/') + '</script>'


def cabeca(titulo, desc, caminho, ga4, cfg_js, css, preload, robots='', dados=''):
    return f'''<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{metas(titulo, desc, caminho, robots=robots)}{dados}
{preload}
<style>{css}</style>
<script>window.ARENA={cfg_js};{analytics_js(ga4)}</script>
</head>'''


# Ícones (SVG) do Funcional: "para quem" (círculo 48) e "por que treinar aqui" (círculo 52).
ICONES_FUNCIONAL = {
    'start': '<circle cx="24" cy="24" r="24" fill="#fac775"/><circle cx="24" cy="13" r="4" fill="#080d24"/><path d="M24 18v12m0 0l-6 9m6-9l6 9M15 23h18" stroke="#080d24" stroke-width="3.2" stroke-linecap="round" fill="none"/>',
    'burn': '<circle cx="24" cy="24" r="24" fill="#0014f8"/><path d="M24 11c2 6 9 8 9 17a9 9 0 0 1-18 0c0-5 3-7 4-10 1 3 3 4 3 4 0-4 0-8 2-11z" fill="#fff"/><path d="M24 30c1 2 4 3 4 6a4 4 0 0 1-8 0c0-2 2-3 4-6z" fill="#fac775"/>',
    'strong': '<circle cx="24" cy="24" r="24" fill="#080d24"/><rect x="10" y="20" width="5" height="10" rx="1.5" fill="#fac775"/><rect x="33" y="20" width="5" height="10" rx="1.5" fill="#fac775"/><rect x="15" y="17" width="4" height="16" rx="1.5" fill="#fff"/><rect x="29" y="17" width="4" height="16" rx="1.5" fill="#fff"/><rect x="19" y="23.5" width="10" height="3" fill="#fff"/>',
    'mob': '<circle cx="24" cy="24" r="24" fill="#2337ff"/><circle cx="30" cy="12" r="4" fill="#fff"/><path d="M14 36l10-12 6-6m-6 6l10 4m-10-4l-8-4" stroke="#fff" stroke-width="3.2" stroke-linecap="round" fill="none"/>',
    'roof': '<circle cx="26" cy="26" r="26" fill="#080d24"/><path d="M10 26 Q26 12 42 26" stroke="#fac775" stroke-width="3.5" fill="none" stroke-linecap="round"/><path d="M15 24v14M37 24v14M12 38h28" stroke="#fff" stroke-width="3" stroke-linecap="round"/><path d="M20 15l-2 4M26 12l-2 4M32 15l-2 4" stroke="#9fd0ff" stroke-width="2" stroke-linecap="round"/>',
    'group': '<circle cx="26" cy="26" r="26" fill="#0014f8"/><circle cx="19" cy="21" r="5" fill="#fff"/><circle cx="34" cy="23" r="4" fill="#9fb6ff"/><path d="M10 38a9 9 0 0 1 18 0M28 38a7 7 0 0 1 13 0" stroke="#fff" stroke-width="3" fill="none" stroke-linecap="round"/>',
    'track': '<circle cx="26" cy="26" r="26" fill="#fac775"/><path d="M14 36V28M22 36V22M30 36V25M38 36V16" stroke="#080d24" stroke-width="4" stroke-linecap="round"/>',
}


PLANOS_FUNCIONAL = [  # classe, nome, subtítulo, chave do preço no painel, rodapé, botão
    ('main', 'Funcional', 'Turmas de Funcional', 'preco_funcional', 'por mês', 'Quero este plano'),
    ('', 'Jiu-Jitsu', 'Turmas de Jiu-Jitsu', 'preco_jiu_jitsu', 'por mês', 'Quero este plano'),
    ('', 'Combo', 'Jiu-Jitsu + Funcional', 'preco_combo', 'por mês', 'Quero este plano'),
    ('free', 'Aula experimental', 'Sem compromisso', '', 'Venha de roupa de treino e traga água.', 'Agendar agora'),
]


def _hora_curta(h):
    return h.replace(':00', 'h', 1).replace(':', 'h', 1)


def blocos_funcional():
    """HTML pronto dos blocos do Funcional, igual ao que o script da página monta.
    Assim a página aparece completa sem JavaScript (e para o Google); com dados
    do painel, o script só substitui horários e planos."""
    who = ''.join(
        f'<article><svg viewBox="0 0 48 48" aria-hidden="true">{ICONES_FUNCIONAL[i]}</svg>'
        f'<h3>{e(t)}</h3><p>{e(x)}</p></article>'
        for i, (_, t, x) in zip(('start', 'burn', 'strong', 'mob'), PARA_QUEM_FUNCIONAL))
    cores = ['#cfe0ff', '#fac775', '#7dd3fc', '#ffffff']
    mins = [int(m.split()[0]) for m, _, _ in ROTEIRO_FUNCIONAL]
    tot = sum(mins)
    trilha = ''.join(f'<div style="width:{m / tot * 100}%;background:{cores[n % 4]}">{m}′</div>'
                     for n, m in enumerate(mins))
    partes = [f'{m} minutos de {t.split()[0].lower()}' for m, (_, t, _) in zip(mins, ROTEIRO_FUNCIONAL)]
    rotulo = 'Divisão da aula: ' + ', '.join(partes[:-1]) + ' e ' + partes[-1]
    roteiro = ''.join(f'<div><em>{m} min</em><h3>{e(t)}</h3><p>{e(x)}</p></div>'
                      for m, (_, t, x) in zip(mins, ROTEIRO_FUNCIONAL))
    porque = ''.join(
        f'<li><svg viewBox="0 0 52 52" aria-hidden="true">{ICONES_FUNCIONAL[i]}</svg>'
        f'<div><h3>{e(t)}</h3><p>{e(x)}</p></div></li>'
        for i, (_, t, x) in zip(('roof', 'group', 'track'), POR_QUE))
    turmas = sorted(GRADE_FUNCIONAL, key=lambda g: g[2])
    dias = DIAS_CURTOS
    semana = ''
    for n, d in enumerate(dias, 1):
        ts = [g for g in turmas if n in g[1]]
        semana += (f'<div class="day on"><b>{d}</b>' + ''.join(
            f'<strong>{e(_hora_curta(i))}</strong><small>às {e(f)}</small>' for _, _, i, f, _ in ts) + '</div>'
            if ts else f'<div class="day"><b>{d}</b><span class="rest">sem aula</span></div>')

    def dur(i, f):
        a, b = (int(x[:2]) * 60 + int(x[3:5]) for x in (i, f))
        return f' ({b - a} min)' if b > a else ''
    nota = ''.join(f'<span><b>{e(nm)}</b> · {e(" · ".join(dias[x - 1] for x in ds))}, {e(i)} às {e(f)}{dur(i, f)}</span>'
                   for nm, ds, i, f, _ in turmas)
    if turmas and turmas[0][4]:
        nota += f'<span>{e(turmas[0][4])}</span>'
    nm0, ds0, i0, _, _ = turmas[0]
    opcoes = ''.join(f'<option value="{e(v)}">{e(v)}</option>' for v in
                     (f'{nm} — {dias[x - 1]}, {i} às {f}' for nm, ds, i, f, _ in turmas for x in ds))
    planos = ''.join(
        f'<div class="plan {c}"><h3>{t}</h3><small>{s}</small><div class="price">{"Consulte" if k else "Grátis"}</div>'
        f'<p class="per">{per}</p><a class="btn" href="#agendar" data-plano="{t if k else ""}">{b}</a></div>'
        for c, t, s, k, per, b in PLANOS_FUNCIONAL)
    return {
        '{{PARA_QUEM}}': who, '{{TRILHA}}': trilha, '{{TRILHA_ROTULO}}': e(rotulo), '{{ROTEIRO}}': roteiro,
        '{{POR_QUE}}': porque, '{{SEMANA}}': semana, '{{NOTA}}': nota, '{{PLANOS}}': planos,
        '{{OPCOES_DIA}}': opcoes, '{{F_VEZES}}': f'{len(ds0)}×', '{{F_HORA}}': e(_hora_curta(i0)),
        '{{F_DIAS}}': e(' · '.join(dias[x - 1].lower() for x in ds0)),
    }


def pagina_funcional_nova(titulo, desc, caminho, ga4, cfg_js, fontes):
    """Funcional usa um modelo próprio (web_arena/site/funcional.html): visual
    novo, com CSS e script dentro da página. Os textos (FAQ, primeira aula,
    para quem, roteiro, por que) vêm das listas deste arquivo, as mesmas dos
    dados estruturados. Os dados vivos continuam vindo do mesmo Supabase
    (turmas, configurações, depoimentos) e o pedido de aula experimental é
    gravado como "lead", igual às outras páginas."""
    modelo = (FONTE / 'funcional.html').read_text(encoding='utf-8')
    topo_ = (metas(titulo, desc, caminho, '#080d24') + json_ld('funcional')
             + f'\n<script>window.ARENA={cfg_js};{analytics_js(ga4)}</script>')
    fontes_ = (f'<link rel="preload" href="{fontes["archivo.woff2"]}" as="font" type="font/woff2" crossorigin>\n'
               f'<link rel="preload" href="{fontes["inter.woff2"]}" as="font" type="font/woff2" crossorigin>\n'
               f'<style>@font-face{{font-family:Archivo;src:url({fontes["archivo.woff2"]}) format("woff2");'
               'font-weight:800 900;font-stretch:100% 125%;font-display:swap}'
               f'@font-face{{font-family:Inter;src:url({fontes["inter.woff2"]}) format("woff2");'
               'font-weight:400 700;font-display:swap}</style>')
    faq = ''.join(f'<details{"" if n else " open"}><summary>{e(q)}</summary><p>{e(r)}</p></details>'
                  for n, (q, r) in enumerate(FAQ_FUNCIONAL))
    primeira = ''.join(f'<li><span aria-hidden="true">✓</span>{e(x)}</li>' for x in PRIMEIRA_FUNCIONAL)
    trocas = {'{{CABECA}}': topo_, '{{FONTES}}': fontes_, '{{FAQ}}': faq, '{{PRIMEIRA}}': primeira,
              **blocos_funcional()}
    for marca_, valor in trocas.items():
        assert modelo.count(marca_) == 1, marca_
        modelo = modelo.replace(marca_, valor)
    assert '{{' not in modelo, 'marcador sem valor no modelo do Funcional'
    return modelo


def versionar_imagens(destino: Path, doc: str) -> str:
    """Põe ?v=<hash> em cada imagem de /arena/img/: o navegador guarda por 1 ano e,
    quando a imagem muda, o endereço muda junto (cache nunca fica velho)."""
    def troca(m):
        arq = destino / 'img' / m.group(1)
        if not arq.is_file():
            return m.group(0)
        return f'{m.group(0)}?v={hashlib.sha256(arq.read_bytes()).hexdigest()[:10]}'
    return re.sub(rf'{re.escape(P)}img/([\w./-]+\.(?:webp|png|jpg|svg))', troca, doc)


def gerar(destino: Path, ga4: str):
    destino.mkdir(parents=True, exist_ok=True)
    (destino / 's').mkdir(exist_ok=True)
    (destino / 'img' / 'topo').mkdir(parents=True, exist_ok=True)

    # Imagens: as do app (fonte única) + as otimizadas para a Web.
    for nome in ('arena.svg', 'funcional.svg', 'funcional-turma.svg', 'jiu-jitsu.svg',
                 'primeira-aula.svg', 'fabinho-team.svg', 'prof_fabio.jpg', 'prof_fabio_recorte.webp',
                 'prof_fabio_recorte-320.webp', 'prof_fabio_recorte-480.webp', 'prof_fabio_recorte-640.webp'):
        shutil.copy2(IMAGENS / nome, destino / 'img' / nome)
    for arq in (FONTE / 'img').rglob('*'):
        if arq.is_file():
            alvo = destino / 'img' / arq.relative_to(FONTE / 'img')
            alvo.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(arq, alvo)
    shutil.copy2(RAIZ / 'web_arena' / 'og-image.jpg', destino / 'og-image.jpg')

    # Fontes e script com nome versionado (cache de 1 ano sem risco de ficar velho).
    fontes = {n: versionar(destino, n, (FONTE / 'fonts' / n).read_bytes())
              for n in ('inter.woff2', 'oswald.woff2', 'space-grotesk.woff2', 'archivo.woff2')}
    css = (FONTE / 'arena.css').read_text(encoding='utf-8')
    for n, caminho in fontes.items():
        css = css.replace(f'url(fonts/{n})', f'url({caminho})')
    css = re.sub(r'/\*.*?\*/', '', css, flags=re.S)
    css = re.sub(r'\s*\n\s*', '', css)
    usados = ('sports_martial_arts', 'fitness_center', 'format_quote', 'pause', 'play_arrow')
    js = (FONTE / 'arena.js').read_text(encoding='utf-8').replace(
        '/*ICONES*/ {}', json.dumps({k: ICONES[k] for k in usados}, ensure_ascii=False))
    js_url = versionar(destino, 'arena.js', js.encode('utf-8'))

    url = limpar(os.environ.get('SUPABASE_URL', '')).rstrip('/')
    chave = limpar(os.environ.get('SUPABASE_ANON_KEY', ''))
    grade = [{'nome': n, 'modalidade': 'jiu_jitsu', 'dias_semana': d, 'hora_inicio': i, 'hora_fim': f,
              'publico': pub, 'vagas': None, 'padrao': True} for n, d, i, f, pub, _ in GRADE_JJ]
    grade += [{'nome': n, 'modalidade': 'funcional', 'dias_semana': d, 'hora_inicio': i, 'hora_fim': f,
               'publico': pub, 'vagas': None, 'padrao': True} for n, d, i, f, pub in GRADE_FUNCIONAL]
    cfg_js = json.dumps({'url': url, 'key': chave, 'ga': ga4, 'precos': MOSTRAR_PRECOS, 'grade': grade,
                         'idadeKids': IDADE_KIDS, 'idadeAdulto': IDADE_ADULTO}, ensure_ascii=False).replace('</', '<\\/')

    for arquivo, chave_pg, titulo, desc, caminho, conteudo, jj in PAGINAS:
        if conteudo is None:  # Funcional: modelo próprio, sem arena.js
            doc = pagina_funcional_nova(titulo, desc, caminho, ga4, cfg_js, fontes)
            (destino / arquivo).write_text(versionar_imagens(destino, doc), encoding='utf-8')
            continue
        # Fontes usadas na primeira tela já pedidas no início: sem a corrente
        # HTML -> CSS -> fonte (Space Grotesk aparece no nome do topo).
        preload = ''.join(
            f'<link rel="preload" href="{fontes[f]}" as="font" type="font/woff2" crossorigin>\n'
            for f in ('inter.woff2', 'space-grotesk.woff2')).rstrip('\n')
        if jj:
            preload = (f'<link rel="preload" as="image" href="{P}img/topo/{CENAS[0][0]}-720.webp" '
                       f'imagesrcset="{P}img/topo/{CENAS[0][0]}-720.webp 720w, {P}img/topo/{CENAS[0][0]}-1280.webp 1280w" '
                       'imagesizes="(min-width: 900px) 70vw, 100vw" fetchpriority="high">\n'
                       f'<link rel="preload" href="{fontes["oswald.woff2"]}" as="font" type="font/woff2" crossorigin>\n'
                       + preload)
        robots = 'noindex, follow' if arquivo == '404.html' else ''
        dados = '' if robots else json_ld(chave_pg)
        doc = (cabeca(titulo, desc, caminho, ga4, cfg_js, css, preload, robots, dados)
               + f'\n<body class="{"pg-jj" if jj else "pg"}" data-pagina="{chave_pg}">\n'
               + topo(chave_pg, jj) + '\n' + conteudo() + '\n' + rodape(chave_pg)
               + f'\n<script src="{js_url}" defer></script>\n</body>\n</html>\n')
        (destino / arquivo).write_text(versionar_imagens(destino, doc), encoding='utf-8')


def ajustar_app(pasta_app: Path):
    """O app Flutter fica só para a Área do Professor: fora do Google."""
    # Quem abriu o site quando o app ficava em /arena/ pode ter um service
    # worker antigo nesse caminho; este arquivo (o do próprio Flutter) apenas
    # se desregistra e libera as páginas novas.
    sw = pasta_app / 'flutter_service_worker.js'
    if sw.exists():
        shutil.copy2(sw, pasta_app.parent / 'flutter_service_worker.js')
    idx = pasta_app / 'index.html'
    if not idx.exists():
        return
    doc = idx.read_text(encoding='utf-8')
    doc = re.sub(r'<title>.*?</title>', '<title>Área do Professor — Fabinho Team</title>', doc, flags=re.S)
    doc = re.sub(r'\s*<meta name="description"[^>]*>', '', doc)
    doc = doc.replace('<meta charset="UTF-8">', '<meta charset="UTF-8">\n  <meta name="robots" content="noindex, nofollow">', 1)
    doc = doc.replace('content="Futebol da Criançada">', 'content="Fabinho Team">', 1)
    doc = re.sub(r'<meta name="theme-color" content="[^"]*">', '<meta name="theme-color" content="#14294A">', doc)
    idx.write_text(doc, encoding='utf-8')
    man = pasta_app / 'manifest.json'
    if man.exists():
        m = json.loads(man.read_text(encoding='utf-8'))
        m.update({'name': 'Fabinho Team — Área do Professor', 'short_name': 'Fabinho Team',
                  'description': 'Painel do Prof. Fábio Peixoto: alunos, chamada, graduação e mensalidades.',
                  'background_color': '#0A120C', 'theme_color': '#14294A'})
        man.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding='utf-8')


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    destino = Path(sys.argv[1])
    ga4 = sys.argv[2].strip() if len(sys.argv) > 2 else ''
    if ga4 and not re.fullmatch(r'G-[A-Z0-9]{4,20}', ga4):
        sys.exit(f'ID do GA4 inválido: {ga4!r} (esperado G-XXXXXXXXXX)')
    gerar(destino, ga4)
    ajustar_app(destino / 'app')
    print(f'Arena: páginas HTML geradas em {destino} (GA4 {ga4 or "desligado"}, '
          f'Supabase {"ligado" if os.environ.get("SUPABASE_URL") else "desligado"}).')


if __name__ == '__main__':
    main()
