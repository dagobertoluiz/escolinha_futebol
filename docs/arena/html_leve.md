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

### Página de Funcional (layout novo, dez/2026)

Segue o modelo enviado pelo Dagoberto (`fabio-site.zip`): topo com a foto do professor e o título "Treino funcional em Ananindeua", menu por seções (O treino, Horários, Planos, Professor) e o bloco novo "Onde treinar" com o link do Google Maps.

Diferença para o modelo do zip: horários, preços, WhatsApp e endereço vêm do painel, e o formulário grava o interessado no painel (o zip tinha tudo fixo no HTML e o formulário só abria o WhatsApp).

### Fotos reais

Na seção de horários há espaços reservados. Jiu-Jitsu: `turma-kids.webp` e `tatame-arena.webp`. Funcional: `arena-coberta.webp`, `equipamentos-funcional.webp` e `aula-funcional.webp`. Basta pôr o arquivo em `web_arena/site/img/` (cerca de 800×600) e a página passa a mostrar a foto no lugar do quadro "em breve". Nada de foto de banco de imagem.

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
| Textos fixos (títulos, perguntas, benefícios, valores) | `tool/arena_site.py` |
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
3. `_redirects`: `/arena/jiu-jitsu` → `jiu-jitsu.html`, `/arena/funcional` → `funcional.html`, `/arena/app/*` → app.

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
