import 'package:flutter/material.dart';

enum CategoriaMaterial {
  bolas('bolas', 'Bolas', Icons.sports_soccer, Color(0xFF27500A)),
  coletes('coletes', 'Coletes', Icons.checkroom, Color(0xFF185FA5)),
  redes('redes', 'Redes', Icons.grid_on, Color(0xFFBA7517)),
  cones('cones', 'Cones / Treino', Icons.change_history, Color(0xFFE65100)),
  outros('outros', 'Outros', Icons.inventory_2_outlined, Color(0xFF5B4B8A));

  const CategoriaMaterial(this.codigo, this.label, this.icone, this.cor);

  final String codigo;
  final String label;
  final IconData icone;
  final Color cor;

  static CategoriaMaterial fromCodigo(String? codigo) {
    return CategoriaMaterial.values.firstWhere(
      (c) => c.codigo == codigo,
      orElse: () => CategoriaMaterial.outros,
    );
  }
}

enum EstadoMaterial {
  bom('bom', 'Bom estado', Color(0xFF3B6D11)),
  atencao('atencao', 'Atenção / Desgaste', Color(0xFFBA7517)),
  manutencao('manutencao', 'Manutenção / Trocar', Color(0xFFC62828));

  const EstadoMaterial(this.codigo, this.label, this.cor);

  final String codigo;
  final String label;
  final Color cor;

  static EstadoMaterial fromCodigo(String? codigo) {
    return EstadoMaterial.values.firstWhere(
      (e) => e.codigo == codigo,
      orElse: () => EstadoMaterial.bom,
    );
  }
}

class MaterialItem {
  final String id;
  final String nome;
  final CategoriaMaterial categoria;
  final int quantidadeTotal;
  final int quantidadeEmUso;
  final EstadoMaterial estado;
  final String corTamanho;
  final String localGuarda;
  final String observacao;
  final DateTime atualizadoEm;

  const MaterialItem({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.quantidadeTotal,
    this.quantidadeEmUso = 0,
    this.estado = EstadoMaterial.bom,
    this.corTamanho = '',
    this.localGuarda = '',
    this.observacao = '',
    required this.atualizadoEm,
  });

  int get quantidadeDisponivel =>
      (quantidadeTotal - quantidadeEmUso).clamp(0, quantidadeTotal);

  MaterialItem copyWith({
    String? id,
    String? nome,
    CategoriaMaterial? categoria,
    int? quantidadeTotal,
    int? quantidadeEmUso,
    EstadoMaterial? estado,
    String? corTamanho,
    String? localGuarda,
    String? observacao,
    DateTime? atualizadoEm,
  }) {
    final total = quantidadeTotal ?? this.quantidadeTotal;
    final emUso = (quantidadeEmUso ?? this.quantidadeEmUso).clamp(0, total);
    return MaterialItem(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      categoria: categoria ?? this.categoria,
      quantidadeTotal: total,
      quantidadeEmUso: emUso,
      estado: estado ?? this.estado,
      corTamanho: corTamanho ?? this.corTamanho,
      localGuarda: localGuarda ?? this.localGuarda,
      observacao: observacao ?? this.observacao,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'categoria': categoria.codigo,
      'quantidade_total': quantidadeTotal,
      'quantidade_em_uso': quantidadeEmUso,
      'estado': estado.codigo,
      'cor_tamanho': corTamanho,
      'local_guarda': localGuarda,
      'observacao': observacao,
      'atualizado_em': atualizadoEm.toIso8601String(),
    };
  }

  factory MaterialItem.fromMap(Map<String, dynamic> map) {
    final total = (map['quantidade_total'] as int?) ?? 0;
    final emUso = ((map['quantidade_em_uso'] as int?) ?? 0).clamp(0, total);
    return MaterialItem(
      id: map['id'] as String,
      nome: (map['nome'] as String?) ?? '',
      categoria: CategoriaMaterial.fromCodigo(map['categoria'] as String?),
      quantidadeTotal: total,
      quantidadeEmUso: emUso,
      estado: EstadoMaterial.fromCodigo(map['estado'] as String?),
      corTamanho: (map['cor_tamanho'] as String?) ?? '',
      localGuarda: (map['local_guarda'] as String?) ?? '',
      observacao: (map['observacao'] as String?) ?? '',
      atualizadoEm: DateTime.tryParse(map['atualizado_em'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
