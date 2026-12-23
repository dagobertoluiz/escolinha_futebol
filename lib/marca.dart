/// Marca do app, escolhida na hora do build.
///
/// O código é um só. Sem nada, sai o Futebol da Criançada de sempre:
///   flutter build web
/// Com a chave, sai a demonstração da WR Escola de Futebol:
///   flutter build web --dart-define=MARCA=wr
///
/// A versão WR é só demonstração: guarda os dados no próprio navegador, em
/// uma gaveta separada, e é publicada SEM as chaves do Supabase. Ela nunca
/// lê nem grava os dados reais do Flor do Ananin.
class Marca {
  Marca._();

  static const bool wr = String.fromEnvironment('MARCA') == 'wr';

  /// Prefixo das chaves no navegador. A demo fica no mesmo domínio do site
  /// oficial; sem isso, as duas versões misturariam os dados.
  static const String prefixoDados = 'wr_demo.';

  static const String nome =
      wr ? 'WR Escola de Futebol' : 'Futebol da Criançada';
  static const String nomeCaps =
      wr ? 'WR ESCOLA DE FUTEBOL' : 'FUTEBOL DA CRIANÇADA';
  static const String curto = wr ? 'Gestão da escola' : 'Flor do Ananin';
  static const String tituloApp = wr
      ? 'WR Escola de Futebol'
      : 'Futebol da Criançada — Flor do Ananin';
  static const String projeto = wr
      ? 'WR Escola de Futebol'
      : 'Projeto Futebol Educativo — Condomínio Flor do Ananin';
  static const String localCaps =
      wr ? 'WR ESCOLA DE FUTEBOL' : 'CONDOMÍNIO FLOR DO ANANIN';
  static const String fichaCaps =
      wr ? 'WR ESCOLA DE FUTEBOL' : 'FUT DA CRIANÇADA FLOR DO ANANIN';
  static const String listaCaps = wr
      ? 'WR ESCOLA DE FUTEBOL'
      : 'PROJETO FUTEBOL EDUCATIVO - CONDOMÍNIO FLOR DO ANANIN';
  static const String saudacao =
      wr ? 'da WR Escola de Futebol' : 'do Projeto Futebol Educativo Flor do Ananin';
  static const String termo = wr
      ? 'da WR Escola de Futebol'
      : 'do Futebol da Criançada — Condomínio Flor do Ananin';
  static const String responsaveis = wr
      ? 'Área dos Responsáveis'
      : 'Área dos Responsáveis • Flor do Ananin';
  static const String login =
      wr ? 'Equipe e Famílias' : 'Condomínio Flor do Ananin • Equipe e Famílias';

  // Títulos das mensagens de WhatsApp.
  static const String zap = wr
      ? 'WR ESCOLA DE FUTEBOL'
      : 'FUTEBOL DA CRIANÇADA — FLOR DO ANANIN';
  static const String zapProjeto = wr
      ? 'WR ESCOLA DE FUTEBOL'
      : 'PROJETO FUTEBOL EDUCATIVO — FLOR DO ANANIN';
  static const String zapTema = wr
      ? 'WR ESCOLA DE FUTEBOL'
      : 'PROJETO FUTEBOL EDUCATIVO — CONDOMÍNIO FLOR DO ANANIN';
  static const String coracoes = wr ? '💙🤍' : '💚💛';

  static const String quadra = wr ? 'Quadra da WR' : 'Quadra Flor do Ananin';
  static const String endereco = wr ? '' : 'Condomínio Flor do Ananin';
  static const String bairro = wr ? '' : 'Ananindeua';
  static const String arquivo = wr ? 'WR' : 'Flor_do_Ananin';
  static const String arquivoBackup =
      wr ? 'backup_wr' : 'backup_flor_do_ananin';
  static const String prefixoQr = wr ? 'WR_ATLETA:' : 'FLOR_ANANIN_ATLETA:';

  // Fora do condomínio não existe bloco: o mesmo campo guarda camisa/posição.
  static const String rotuloBloco = wr ? 'Camisa / Posição' : 'Bloco / Apto';
  static const String exemploBloco =
      wr ? 'Ex.: Nº 10 / Meia' : 'Ex.: Bloco B / Apto 204';
  static const String semBloco =
      wr ? 'Camisa não informada' : 'Bloco/Apto não informado';
  static const String buscaAluno = wr
      ? 'Buscar por nome, camisa ou responsável...'
      : 'Buscar por nome, bloco/apto ou responsável...';

  static const String planejamento = wr
      ? 'Objetivo do Planejamento — WR Escola de Futebol'
      : 'Objetivo do Planejamento — Condomínio Flor do Ananin';
  static const String planejamentoTexto = wr
      ? 'Utilizar a prática esportiva como ferramenta de formação cidadã, trabalhando valores humanos, convivência, saúde e cultura regional de forma lúdica.'
      : 'Utilizar a prática esportiva como ferramenta de formação cidadã, trabalhando valores humanos, convivência em condomínio, saúde e cultura regional de forma lúdica.';

  static const String semRede = wr ? 'Demonstração' : 'Offline';

  static const String icone =
      wr ? 'assets/images/wr/icone.jpg' : 'assets/images/app_icon.jpg';
  static const String carteirinha = wr
      ? 'assets/images/wr/carteirinha.jpg'
      : 'assets/images/carteirinha_template.jpeg';
}
