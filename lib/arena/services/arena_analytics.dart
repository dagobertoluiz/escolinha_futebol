import 'arena_analytics_stub.dart'
    if (dart.library.js_interop) 'arena_analytics_web.dart' as impl;

/// Eventos de medição da página pública (Google Analytics 4).
///
/// Na Web chama `window.arenaTrack(nome, parametros)`, definido no index.html
/// da Arena por tool/arena_html.py. Sem ID do GA4 configurado, nada é enviado.
class ArenaAnalytics {
  static const agendarAula = 'agendar_aula_click';
  static const whatsapp = 'whatsapp_click';
  static const ligar = 'ligar_click';
  static const formularioEnviado = 'generate_lead';
  static const plano = 'plano_click';
  static const mapa = 'mapa_click';

  static void evento(String nome, [Map<String, String> parametros = const {}]) {
    try {
      impl.enviar(nome, parametros);
    } catch (_) {
      // Medição nunca pode quebrar a página.
    }
  }
}
