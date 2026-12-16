import 'dart:js_interop';
import 'dart:js_interop_unsafe';

void enviar(String nome, Map<String, String> parametros) {
  final fn = globalContext['arenaTrack'];
  if (fn == null || !fn.isA<JSFunction>()) return;
  (fn as JSFunction).callAsFunction(null, nome.toJS, parametros.jsify());
}
