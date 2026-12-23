# Projeto Futebol Educativo — Condomínio Flor do Ananin

Aplicativo em **Flutter** (Android, Web e Windows) para gestão da escolinha de futebol do Condomínio Flor do Ananin, com sincronização em tempo real para vários monitores (**Supabase**) e build automatizado via **GitHub Actions**.

## Funcionalidades

- **Sincronização em Tempo Real (Equipe de Monitores)**: vários celulares/PCs compartilham os mesmos alunos, chamadas, QR Codes e cronograma em tempo real via Supabase (com cache local offline se a internet cair na quadra).
- **Cadastro Completo + Fotos Animadas / GIF**: todos os campos da ficha oficial, alertas de saúde e imagem, 8 estilos animados (*Free Fire, GTA 6, Craque Ouro, Estrela Pop, Heroína, Princesa, Cyber Gamer*) e suporte a arquivos `.gif`.
- **Presença Automática por QR Code**: verso da carteirinha com QR Code (digital e PDF frente + verso pronto para dobrar e plastificar) + leitor contínuo na entrada da quadra.
- **Cronômetro Moderno de Partidas**: presets 5/10/15 min, tempo manual, acréscimo (+1 min), 1º/2º tempo e placar integrado.
- **Lista de Frequência, Cartões Verdes (★) e Cronograma Pedagógico Anual (12 meses)** com exportação em PDF e envio no WhatsApp dos pais.

---

## Como ativar a sincronização em tempo real entre vários celulares (Supabase Grátis)

1. Crie uma conta gratuita em **https://supabase.com** e clique em **New Project** (ex.: `flor-do-ananin`).
2. No menu esquerdo do Supabase, abra **SQL Editor**, cole todo o conteúdo do arquivo [`docs/supabase_schema.sql`](docs/supabase_schema.sql) e clique em **Run**.
3. Crie os acessos dos monitores em **Authentication → Users → Add user → Create new user** (e-mail e senha para cada monitor, marcando *Auto Confirm User*).
4. Copie a **Project URL** e a **anon / publishable key** em **Project Settings → API**.
5. Você tem 2 formas de conectar os celulares:
   - **Automático no instalador (Recomendado):** no seu repositório GitHub, vá em **Settings → Secrets and variables → Actions → New repository secret** e cadastre:
     - `SUPABASE_URL`
     - `SUPABASE_ANON_KEY`
     Depois rode a pipeline novamente em **Actions → Run workflow** — o APK/Web/Windows já sairá conectado! Cada monitor só digita o e-mail e a senha dele.
   - **Manual pelo app:** abra o app, toque na engrenagem (**Configurações**), cole a URL + Anon Key e faça login.

---

## Site do Prof. Fábio Peixoto — Jiu-Jitsu & Funcional (módulo Arena)

Site separado do parceiro, construído **sobre a mesma base** da escolinha (mesmo projeto Flutter, mesmo Supabase, mesmo deploy), sem alterar nada do app de futebol.

| Parte | Onde fica |
|---|---|
| Ponto de entrada | `lib/main_arena.dart` |
| Código do módulo | `lib/arena/` (modelos, regras, telas) |
| Banco (Supabase) | `docs/arena_supabase_schema.sql` (tabelas `arena_*`) |
| Endereço publicado | `https://SEU-DOMINIO/arena/` |

**Endereços públicos:** `/arena/` (início), `/arena/jiu-jitsu` e `/arena/funcional`, em HTML leve gerado por `tool/arena_site.py` (textos nesse arquivo; visual em `web_arena/site/`; veja `docs/arena/html_leve.md`). Endereço inexistente em `/arena/` responde 404, e `/arena/jit-jitsu` redireciona (301) para `/arena/jiu-jitsu`. As ilustrações ficam em `assets/images/arena/`.

**O que tem:**
- **Páginas de cada modalidade**: benefícios, turmas Kids e Adulto, como funciona a graduação (Jiu-Jitsu), como é uma aula (Funcional), primeira aula, horários, planos, perguntas frequentes e formulário.
- **Depoimentos e "Quem é o professor"**: editados pelo painel (menu ⋮ → Depoimentos do site; Configurações → Quem é o professor). Só aparecem no site os depoimentos marcados como publicados.
- **Página pública**: apresentação do professor, modalidades, grade de horários, planos/preços e formulário de **aula experimental grátis** (chega no painel como "Interessado").
- **Painel do professor**: indicadores do mês, aulas de hoje, quem está pronto para graduar.
- **Alunos**: cadastro com modalidades, turmas, faixa/graus (sistema infantil e adulto), saúde, emergência e plano.
- **Turmas**: grade semanal (com grade sugerida para começar).
- **Chamada**: presença por turma e dia; conta as aulas desde a última graduação.
- **Graduação**: registra faixa/grau com data e histórico.
- **Financeiro**: gera mensalidades do mês, marca pagamento (Pix/dinheiro/cartão) e envia lembrete pelo WhatsApp com a chave Pix.

**Como ativar (uma vez):**
1. No Supabase, abra o **SQL Editor**, cole `docs/arena_supabase_schema.sql` e clique em **Run**.
2. Crie o usuário do professor em **Authentication → Users → Add user** (marque *Auto Confirm User*).
3. Libere o acesso dele rodando (trocando o e-mail):
   ```sql
   INSERT INTO public.arena_equipe (user_id, nome)
   SELECT id, 'Prof. Fábio Peixoto' FROM auth.users WHERE email = 'email-do-fabio@exemplo.com';
   ```
4. Faça o push: o GitHub Actions publica a escolinha em `/` e o site do Fábio em `/arena/`.
5. Entre em `/arena/` → **Área do Professor** → **Configurações** e preencha WhatsApp, preços e chave Pix.

**Rodar localmente:** `flutter run -d chrome -t lib/main_arena.dart`

---

## Demo: Escolinha de Futebol Wesley (WR Escola de Futebol)

Demonstração com a gestão completa da escolinha e a marca da WR, servida em `/demo/escolinha-wesley/`.

- **Página de entrada:** `web/demo/escolinha-wesley/index.html`.
- **Gestão e área dos pais:** o mesmo app, compilado com `--dart-define=MARCA=wr` e servido em `/demo/escolinha-wesley/app/`. Textos da marca em `lib/marca.dart`; dados fictícios em `lib/data/demo_wr.dart`.
- **Dados:** sai sem as chaves do Supabase e guarda tudo no navegador, separado do site oficial.
