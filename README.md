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
