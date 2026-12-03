# Projeto Futebol Educativo — Condomínio Flor do Ananin

Aplicativo em **Flutter** (Android, Web e Windows) para gestão da escolinha de futebol do Condomínio Flor do Ananin, com build automatizado via **GitHub Actions** (sem precisar instalar Flutter localmente).

## Funcionalidades

- **Painel Inicial (Dashboard)**: contagem de atletas por faixa etária (**Sub-7**, **Sub-11**, **Sub-14**), tema pedagógico do mês atual, alertas de saúde/imagem e atalhos rápidos.
- **Cadastro Completo de Crianças**: baseado fielmente na ficha `FUT_DA_CRIANCADA_FLOR_DO_ANANIN.pdf` (dados da criança, foto para carteirinha, Bloco/Apto, tamanho da camisa, responsável, saúde com alertas destacados, acompanhantes autorizados, autorização de fotos/vídeos e contato de emergência).
- **Lista de Frequência e Controle Pedagógico**: encontros mensais por turma, presença (**P / F / J**), **Cartões Verdes (★)** por atitudes positivas, exibição automática de alergias/saúde/saída e exportação em **PDF paisagem** no padrão oficial.
- **Cronograma Pedagógico Anual**: os 12 meses pré-carregados com *Tema Gerador*, *Foco Educativo*, *Dinâmica/Regra na Quadra*, roteiro das 4 semanas, anotações dos monitores e botão para enviar o tema no **WhatsApp dos pais**.
- **Carteirinha do Atleta**: renderizada sobre a arte oficial (*Atleta da Cooperação e do Respeito*) com foto, nome, idade, Bloco/Apto, marcação automática de turma e 5 estrelas (automáticas via Cartões Verdes ou ajuste manual), pronta para imprimir/salvar em PDF.
- **Armazenamento Offline + Backup JSON**: SQLite local no Android e Windows, armazenamento local na Web, com exportação e importação de backup `.json`.

---

## Build Automático no GitHub Actions

Todo `push` na branch `main` (ou execução manual em **Actions → Build & Artifacts (Flutter) → Run workflow**) executa automaticamente:
1. **Analyze & Test**: `flutter analyze` e `flutter test`
2. **Build Android (APK)**: gera `escolinha-futebol-android.apk`
3. **Build Web**: gera `escolinha-futebol-web.zip`
4. **Build Windows Desktop**: gera `escolinha-futebol-windows-x64.zip`

Para publicar uma **Release** oficial com todos os instaladores anexados, basta criar e enviar uma tag (ex.: `git tag v1.0.0 && git push origin v1.0.0`).
