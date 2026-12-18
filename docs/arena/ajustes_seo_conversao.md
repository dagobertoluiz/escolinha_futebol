# Arena (/arena/) — SEO, compartilhamento, conversão e medição

Checklist do pedido "Ajustes na página /arena".

- ✅ Feito.
- ⏳ Depende de dado ou de configuração do Dagoberto ou do Fábio.
- 🔎 Só dá para conferir depois do deploy.

## 1) SEO e prévia no WhatsApp

| Item | Status |
|---|---|
| `<title>` até 60 caracteres: "Jiu-Jitsu e Funcional em Ananindeua \| Prof. Fábio Peixoto" (dez/2026; o gerador recusa título maior que 60 e descrição maior que 155) | ✅ |
| `meta description` (texto do pedido) | ✅ |
| `canonical` = https://futeboldacriancada.com.br/arena/ | ✅ |
| Open Graph: type, locale, site_name, title, description, url, image (+ largura, altura e alt). `og:site_name` = "Prof. Fábio Peixoto — Fabinho Team" (antes era "Futebol da Criançada") | ✅ |
| Dados estruturados (JSON-LD): `SportsActivityLocation`/`LocalBusiness` (endereço e horários das aulas), `Person` (professor) e `FAQPage` igual às perguntas visíveis de cada página. Sem telefone: o WhatsApp oficial ainda não está no código | ✅ |
| 404 de verdade em `/arena/` e 301 de `/arena/jit-jitsu` → `/arena/jiu-jitsu` | ✅ |
| Twitter: card summary_large_image, title, description, image | ✅ |
| `og-image.jpg` 1200x630, 75 KB, com foto do professor e o texto do pedido | ✅ (`web_arena/og-image.jpg`) |
| Título do app Flutter igual ao do HTML | ✅ (as páginas internas usam "Jiu-Jitsu — Prof. Fábio Peixoto \| Arena Flor do Ananin") |
| `manifest.json` da Arena com nome e cores próprios | ✅ |
| Card no WhatsApp e validação no Facebook Sharing Debugger | 🔎 ver o teste abaixo |

As páginas públicas agora são HTML leve geradas por `tool/arena_site.py` (veja `docs/arena/html_leve.md`). A escolinha (raiz do site) continua com o HTML dela.

Simulação do card, montada com as meta tags geradas: `docs/arena/previa_whatsapp_simulada.png`.

## 2) Conteúdo e conversão

| Item | Status |
|---|---|
| Horários reais por turma (Kids e Adulto) | ⏳ O site já monta a grade. Falta o Fábio cadastrar as turmas (dias, horário, público) em Área do Professor → Turmas. |
| Valor mensal nos planos | ⏳ O site já mostra o valor. Falta preencher os preços em Área do Professor → Configurações. Enquanto estiver vazio, aparece "Consulte". |
| Botão "Quero este plano" em cada card | ✅ Leva ao formulário e registra o evento `plano_click`. |
| "Falar no WhatsApp" com texto pronto, telefone visível e botão "Ligar" | ✅ No rodapé de todas as páginas e no botão verde flutuante. ⏳ Só aparece quando o WhatsApp do professor estiver em Configurações. |
| Endereço com link para o Google Maps | ✅ Botão "Ver no Google Maps" no rodapé. |
| Foto do professor | ✅ (já estava no ar) |
| Mini-bio: graduação e tempo de experiência | ⏳ Faltam os dados reais. Não foi inventado nada. |
| 2–3 depoimentos reais | ⏳ São cadastrados em Área do Professor → Depoimentos. |

## 3) Desempenho e SEO técnico

| Item | Status |
|---|---|
| `app_icon.jpg` de 264 KB para 45 KB (512 px, maior exibição é 72 px) | ✅ |
| Área do Professor carregada só quando é aberta | ✅ `main.dart.js` foi de 4,20 MB para 3,83 MB (gzip: 1,20 MB para 1,09 MB). |
| Cache dos assets da Arena (`/arena/assets/*`) | ✅ 1 dia, com renovação em segundo plano (veja a nota abaixo). |
| Árvore de semântica ligada por padrão (texto real, h1/h2, botões e links no HTML) | ✅ |
| Conteúdo estático no HTML (h1, nav, main, h2, address, footer) para buscadores | ✅ |
| Lighthouse mobile | 🔎 Veja abaixo. |

Sobre o cache: os arquivos do Flutter em `assets/` não têm hash no nome. Por isso não recebem cache "immutable". Com esse cache, uma foto trocada nunca atualizaria para quem já visitou a página.

### Lighthouse mobile — medição local, antes do deploy

| Página | Performance | Acessibilidade | Boas práticas | SEO |
|---|---|---|---|---|
| /arena/jiu-jitsu | 60 | 100 | 79 | 100 |
| /arena/ | 60 | 100 | 79 | 100 |

A Performance local não representa o site no ar, por dois motivos:

1. O servidor de teste não comprime os arquivos. O Netlify comprime, e isso economiza cerca de 5,4 MB.
2. A máquina de teste é lenta, o que inflou o tempo de bloqueio.

Em "Boas práticas" pesam dois pontos:

1. O Analytics foi bloqueado pela rede do teste.
2. O motor do Flutter usa um aviso de API antiga, `Intl.v8BreakIterator`, que não depende do nosso código.

A nota oficial deve ser medida no ar, em https://pagespeed.web.dev, depois do deploy.

## 4) Medição (GA4)

O GA4 só liga quando existir a variável do repositório `ARENA_GA4_ID`. Sem ela, nada é enviado.

| Evento | Quando dispara |
|---|---|
| `agendar_aula_click` | Botões "Agendar aula experimental" |
| `whatsapp_click` | Botão flutuante, rodapé e seção de benefícios |
| `ligar_click` | Botão "Ligar" |
| `generate_lead` | Formulário enviado com sucesso |
| `plano_click` | "Quero este plano" (parâmetro `plano`) |
| `mapa_click` | "Ver no Google Maps" |

Os 6 eventos foram testados no navegador e chegam ao `dataLayer`.

Para ligar o GA4:

1. Crie uma propriedade GA4 com um fluxo Web para futeboldacriancada.com.br e copie o ID (G-XXXXXXXXXX).
2. No GitHub, abra Settings → Secrets and variables → Actions → aba **Variables** → New repository variable.
3. Use o nome `ARENA_GA4_ID` e cole o ID como valor.
4. No próximo deploy o GA4 passa a valer.

## Teste depois do deploy

1. Abra https://developers.facebook.com/tools/debug/, cole `https://futeboldacriancada.com.br/arena/` e clique em **Scrape Again**. Devem aparecer o título, a descrição e a imagem.
2. No WhatsApp, envie o link numa conversa. O WhatsApp guarda a prévia antiga por um tempo. Se ela aparecer, teste com `https://futeboldacriancada.com.br/arena/?v=2`.
3. Rode o PageSpeed Insights mobile em https://pagespeed.web.dev.
