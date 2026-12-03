import 'package:flutter/material.dart';

enum EstiloFoto {
  normal(
    codigo: 'normal',
    nome: 'Original',
    subtitulo: 'Foto normal',
    tag: '',
    coresGradiente: [Color(0xFF1B873F), Color(0xFF146C2E)],
    corDestaque: Color(0xFF1B873F),
    icone: Icons.photo_outlined,
  ),
  freeFire(
    codigo: 'free_fire',
    nome: 'Free Fire',
    subtitulo: 'Fogo lendário',
    tag: 'FF',
    coresGradiente: [Color(0xFFFF6B00), Color(0xFFFFB800), Color(0xFFD50000)],
    corDestaque: Color(0xFFFF6B00),
    icone: Icons.local_fire_department,
  ),
  gta6(
    codigo: 'gta_6',
    nome: 'GTA 6 Vice',
    subtitulo: 'Neon tropical',
    tag: 'VI',
    coresGradiente: [Color(0xFFFF2E93), Color(0xFF9B5DE5), Color(0xFF00F5D4)],
    corDestaque: Color(0xFFFF2E93),
    icone: Icons.wb_twilight,
  ),
  craqueOuro(
    codigo: 'craque_ouro',
    nome: 'Craque Ouro',
    subtitulo: 'Card lendário',
    tag: 'PRO',
    coresGradiente: [Color(0xFFFFD700), Color(0xFFF59E0B), Color(0xFFFFF3B0)],
    corDestaque: Color(0xFFD97706),
    icone: Icons.emoji_events,
  ),
  estrelaPop(
    codigo: 'estrela_pop',
    nome: 'Estrela Pop',
    subtitulo: 'Brilhos rosa',
    tag: 'POP',
    coresGradiente: [Color(0xFFFF4D94), Color(0xFFFF85C0), Color(0xFFC084FC)],
    corDestaque: Color(0xFFEC4899),
    icone: Icons.auto_awesome,
  ),
  heroinaGalaxia(
    codigo: 'heroina_galaxia',
    nome: 'Heroína',
    subtitulo: 'Aura galáxia',
    tag: 'STAR',
    coresGradiente: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFF06B6D4)],
    corDestaque: Color(0xFF8B5CF6),
    icone: Icons.bolt,
  ),
  princesaGuerreira(
    codigo: 'princesa_guerreira',
    nome: 'Princesa',
    subtitulo: 'Ouro rosê',
    tag: 'TOP',
    coresGradiente: [Color(0xFFF43F5E), Color(0xFFFB7185), Color(0xFFFBBF24)],
    corDestaque: Color(0xFFE11D48),
    icone: Icons.workspace_premium,
  ),
  cyberGamer(
    codigo: 'cyber_gamer',
    nome: 'Cyber Gamer',
    subtitulo: 'Neon elétrico',
    tag: 'GG',
    coresGradiente: [Color(0xFF00F5D4), Color(0xFF2563EB), Color(0xFF22C55E)],
    corDestaque: Color(0xFF0EA5E9),
    icone: Icons.sports_esports,
  );

  const EstiloFoto({
    required this.codigo,
    required this.nome,
    required this.subtitulo,
    required this.tag,
    required this.coresGradiente,
    required this.corDestaque,
    required this.icone,
  });

  final String codigo;
  final String nome;
  final String subtitulo;
  final String tag;
  final List<Color> coresGradiente;
  final Color corDestaque;
  final IconData icone;

  static EstiloFoto fromCodigo(String? codigo) {
    return EstiloFoto.values.firstWhere(
      (e) => e.codigo == codigo,
      orElse: () => EstiloFoto.normal,
    );
  }
}
