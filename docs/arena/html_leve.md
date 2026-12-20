# Arena — páginas públicas em HTML leve

## O que mudou

| Endereço | Antes | Agora |
|---|---|---|
| `/arena/` | App Flutter (cerca de 4 MB de código) | HTML + CSS + 1 script pequeno (cerca de 60 KB com fontes) |
| `/arena/jiu-jitsu` | App Flutter | HTML leve |
| `/arena/funcional` | App Flutter | HTML leve |
| `/arena/app/` | — | App Flutter, só com login e painel (Área do Professor) |

**Analogia:** a vitrine (HTML) abre na hora. O caminhão de mudança (Flutter) só é aberto quando o professor entra nos fundos da loja.

O visual, os textos, o formulário, o WhatsApp e os eventos do GA4 são os mesmos de antes.

### Página de Funcional (visual próprio, dez/2026)

A página de Funcional usa um modelo próprio, `web_arena/site/funcional.html`, com CSS e script dentro da página (não carrega `arena.js`):

- **Topo:** à esquerda, o título "Treino funcional", a descrição, os focos do treino (Força, Condicionamento, Mobilidade e Core), os botões e os números da aula. À direita, um carrossel de fotos que ocupa a metade da tela, troca sozinho a cada 5 s e tem botão de pausar.
- **Fotos do carrossel:** são **ilustrativas** (Unsplash, licença livre para uso comercial), com o selo "Fotos ilustrativas". Ficam em `web_arena/site/img/funcional/` (WebP 720 e 1280 px, 4:3); para trocar pelas reais, substitua os arquivos e ajuste a lista `fotos` no modelo.
- **Textos:** FAQ, "primeira aula", "para quem", roteiro e "por que" vêm das listas de `tool/arena_site.py` (as mesmas dos dados estruturados). Não edite esses textos no modelo.
- **HTML pronto, sem depender de JavaScript:** "para quem", roteiro (barra e etapas), "por que", semana, nota de horários, números do topo, opções de dia do formulário e planos (com "Consulte") são montados pelo gerador (`blocos_funcional()`), a partir de `PARA_QUEM_FUNCIONAL`, `ROTEIRO_FUNCIONAL`, `POR_QUE`, `GRADE_FUNCIONAL` e `PLANOS_FUNCIONAL`. A página aparece completa com JS desligado e sem "piscar". O script só refaz semana, nota, números, opções e planos quando chegam dados do painel (turmas ou preços). Se mudar a marcação de um desses blocos, mude nos dois lugares (gerador e `drawWeek`/`drawPlans` no modelo).
- **Cabeçalho:** o gerador põe no lugar de `{{CABECA}}` o SEO, o JSON-LD, o `window.ARENA` e o GA4, e no lugar de `{{FONTES}}` as fontes Archivo e Inter servidas pelo próprio site.
- **Dados vivos e formulário:** iguais às outras páginas (turmas, WhatsApp, depoimentos e lead no Supabase), mas com código próprio no modelo. Se mudar o formato do lead em `arena.js`, mude também em `funcional.html`.
- **Tema (dez/2026, estilo Viabella):** escuro azul-marinho, só no Funcional. Fundo `#080d24` com grade azul de 64 px, seções `#0d1733`, cards `#142044`, botões azul `#0014f8`, destaques âmbar `#fac775`, títulos em caixa alta (Archivo 900). O CSS fica todo no `<style>` do modelo; os ícones SVG usam a mesma paleta (`ICONES_FUNCIONAL` no gerador). `theme-color` `#080d24`.
- **Fundo do topo:** `img/funcional/fundo-hero.webp` (10 KB) é a foto do grupo já escurecida no próprio arquivo, no lugar de gradiente sobre a foto de 180 KB. Se trocar a foto, gere de novo escurecida (82% no alto, 94% embaixo).
- **Carrossel:** as duas primeiras fotos carregam com a página; as outras só quando a anterior aparece.

### Fotos reais

Na seção de horários há espaços reservados. Jiu-Jitsu: `turma-kids.webp` e `tatame-arena.webp`. Funcional: `arena-coberta.webp`, `equipamentos-funcional.webp` e `aula-funcional.webp`. Basta pôr o arquivo em `web_arena/site/img/` (cerca de 800×600) e a página passa a mostrar a foto no lugar do quadro "em breve". (No Funcional, o carrossel do topo usa fotos ilustrativas por decisão do Dagoberto em dez/2026, até chegarem as reais.)

### Formulário

Além de nome e WhatsApp, pede idade (opcional) e dia/horário da experimental (opções vindas da grade). "Quero este plano" já marca plano e modalidade. Esses dados extras vão no texto do interessado (`idade_ou_obs`), por exemplo: `Plano: Combo · Idade: 8 anos · Experimental: Jiu-Jitsu Kids — Ter, 19:00 às 20:00`.

## De onde vêm os dados

Os dados continuam no painel, como antes. A página lê do Supabase, pela API REST, os registros `turma`, `config` e `depoimento` publicados. A regra de segurança (RLS) é a mesma do app.

| Dado do painel | Onde aparece |
|---|---|
| Preços | **Desligado** (`MOSTRAR_PRECOS = False` em `tool/arena_site.py`): os planos mostram "Consulte" e o valor é passado no contato |
| Turmas | Grade de horários, faixa etária, chips de horário e opções de dia/horário do formulário. Sem turma no painel, usa a grade informada: `GRADE_JJ` (Kids ter/qui 19h–20h, Adulto ter/qui 20h–21h) e `GRADE_FUNCIONAL` (seg/qua/sex 19h–20h, turma única). Turma cadastrada no painel tem prioridade |
| WhatsApp | Botão flutuante, "Falar no WhatsApp", "Ligar" e telefone no bloco de benefícios |
| Instagram | Rodapé |
| Bio | Seção do professor |
| Depoimentos publicados | Seção de depoimentos (a seção some se não houver nenhum) |

- **Formulário:** grava o interessado (`tipo = lead`) e ele aparece no painel em **Interessados**.
- **Sem internet:** a página mostra a última cópia salva no aparelho.

## Como editar

| O que mudar | Onde |
|---|---|
| Textos fixos (títulos, perguntas, benefícios, valores), inclusive os do Funcional | `tool/arena_site.py` |
| Título e descrição de cada página (limite de 60 e 155 caracteres, conferido no gerador) | lista `PAGINAS` em `tool/arena_site.py` |
| Visual e comportamento do Funcional | `web_arena/site/funcional.html` |
| Cores, tamanhos, layout | `web_arena/site/arena.css` |
| Comportamento (dados, formulário, carrossel, eventos) | `web_arena/site/arena.js` |
| Fotos do carrossel | `web_arena/site/img/topo/` (versões WebP de 720 e 1280 px) |

Para conferir localmente:

```bash
python3 tool/arena_site.py /tmp/arena
```

## Deploy

O deploy é feito pelo workflow `.github/workflows/build_artifacts.yml`, nesta ordem:

1. `flutter build web --wasm -t lib/main_arena.dart --base-href /arena/app/`, que gera a Área do Professor.
2. `python3 tool/arena_site.py build/web/arena "$ARENA_GA4_ID"`, que gera as páginas públicas. Ele usa `SUPABASE_URL` e `SUPABASE_ANON_KEY`, os mesmos secrets do app.
3. `_redirects`:
   - `/arena/jiu-jitsu.html` e `/arena/funcional.html` (com ou sem barra) → endereço limpo (**301!**: o `!` é necessário porque o arquivo existe; sem laço, pois as regras 200 são reescritas internas);
   - `/arena/jiu-jitsu` → `jiu-jitsu.html` e `/arena/funcional` → `funcional.html` (200);
   - erros de digitação (`/arena/jit-jitsu`, `/arena/jiujitsu`, `/arena/jiu_jitsu`, com ou sem barra) → `/arena/jiu-jitsu` (301);
   - `/arena/app/*` → app (200);
   - qualquer outro endereço em `/arena/` → `404.html` com **status 404** (antes devolvia a home com 200, o que o Google trata como "soft 404" e conteúdo duplicado).
   - `/arena/404.html` aberto direto responde 200 (o arquivo existe). Fica assim de propósito: a página tem `noindex, follow`, não tem canonical nem `og:url` e nenhum link aponta para ela. Forçar 404 com `/arena/404.html /arena/404.html 404!` seria possível, mas não traz ganho real e mexe na regra que serve todos os 404.
4. `_headers`: cache e, em todas as respostas, `X-Content-Type-Options: nosniff` e `Referrer-Policy: strict-origin-when-cross-origin`.

Fontes e script levam um código no nome (`/arena/s/arena.<hash>.js`). Por isso ficam em cache por 1 ano sem risco de ficar desatualizados.

## Lighthouse (teste local, servidor com gzip)

| Página | Desempenho | Acessibilidade | Práticas | SEO |
|---|---|---|---|---|
| `/arena/jiu-jitsu` (celular) | 100 | 100 | 96* | 100 |
| `/arena/` (celular) | 100 | 100 | 96* | 100 |
| `/arena/funcional` (celular) | 100 | 100 | 96* | 100 |
| `/arena/jiu-jitsu` (computador) | 100 | 100 | 96* | 100 |

\* O único ponto perdido é o Google Analytics, bloqueado pela rede do ambiente de teste. No site no ar, ele carrega normalmente.

Medido no ar com o Flutter, antes da mudança: Desempenho 60.

## Redes sociais (topo e rodapé)

- Computador (1200 px ou mais): ícones redondos no cabeçalho, no mesmo nível do menu, à esquerda de "Início". Telas médias (900 a 1199 px): ícones na barra fina de cima, à direita do local.
- Celular: os ícones ficam dentro do menu (☰). No rodapé, aparecem centralizados acima dos botões.
- Cada ícone só aparece quando o professor preenche o dado em **Área do Professor → Configurações**:
  WhatsApp, Instagram, Facebook e YouTube. O Facebook e o YouTube aceitam o link completo ou só o usuário/@canal.
- Nada preenchido = nenhum ícone (o site não inventa link).

## Credencial do professor

- Informada pelo Dagoberto em 17/12: **faixa preta de Jiu-Jitsu, diplomado pela CBJJ e pela IBJJF**.
- Jiu-Jitsu: dois selos ("Diplomado pela CBJJ" e "Diplomado pela IBJJF") abaixo de "FAIXA PRETA · FABINHO TEAM JIU-JITSU".
- Início e Funcional: linha com selo no bloco "Quem é o professor". Também citada no `web/llms.txt`.
- Ainda sem dado (não publicar): grau da faixa preta, anos de experiência, número de registro, CREF.
