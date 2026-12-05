enum PapelUsuario {
  monitor('monitor', 'Monitor / Equipe'),
  responsavel('responsavel', 'Pai / Responsável');

  final String codigo;
  final String label;

  const PapelUsuario(this.codigo, this.label);

  static PapelUsuario fromCodigo(String? codigo) {
    final limpo = (codigo ?? '').trim().toLowerCase();
    if (limpo == 'monitor' || limpo == 'admin') {
      return PapelUsuario.monitor;
    }
    return PapelUsuario.responsavel;
  }
}

class PerfilUsuario {
  final String userId;
  final String email;
  final String nome;
  final PapelUsuario papel;

  const PerfilUsuario({
    required this.userId,
    required this.email,
    required this.nome,
    required this.papel,
  });

  factory PerfilUsuario.fromMap(Map<String, dynamic> map) {
    return PerfilUsuario(
      userId: (map['user_id'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      nome: (map['nome'] as String?) ?? '',
      papel: PapelUsuario.fromCodigo(map['papel'] as String?),
    );
  }
}
