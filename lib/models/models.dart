import 'package:flutter/material.dart';

/// Uma série de um exercício: carga (kg) e número de repetições.
class Serie {
  final double carga;
  final int repeticoes;

  Serie({required this.carga, required this.repeticoes});

  Map<String, dynamic> toJson() => {
        'carga': carga,
        'repeticoes': repeticoes,
      };

  factory Serie.fromJson(Map<String, dynamic> json) => Serie(
        carga: (json['carga'] as num).toDouble(),
        repeticoes: json['repeticoes'] as int,
      );
}

/// Registro de um treino: exercício, data e séries realizadas.
class RegistroTreino {
  final String exercicio;
  final DateTime data;
  final List<Serie> series;

  RegistroTreino({
    required this.exercicio,
    required this.data,
    required this.series,
  });

  /// Maior carga registrada entre todas as séries deste treino.
  double get cargaMaxima {
    if (series.isEmpty) return 0;
    return series.map((s) => s.carga).reduce((a, b) => a > b ? a : b);
  }

  Map<String, dynamic> toJson() => {
        'exercicio': exercicio,
        'data': data.toIso8601String(),
        'series': series.map((s) => s.toJson()).toList(),
      };

  factory RegistroTreino.fromJson(Map<String, dynamic> json) => RegistroTreino(
        exercicio: json['exercicio'] as String,
        data: DateTime.parse(json['data'] as String),
        series: (json['series'] as List<dynamic>)
            .map((e) => Serie.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

// ============================================================
// MODELO DA RESPOSTA DA API WGER
// ============================================================
/// Exercício retornado pela API do WGER.
class Exercicio {
  final int id;
  final String nome;
  final String descricao;

  Exercicio({required this.id, required this.nome, required this.descricao});

  /// Constrói um [Exercicio] a partir do retorno do endpoint `exerciseinfo`
  /// da API do WGER, buscando o nome/descrição na lista `translations`.
  factory Exercicio.fromJson(Map<String, dynamic> json) {
    final traducoes = json['translations'] as List<dynamic>? ?? [];
    final traducao = _escolherTraducao(traducoes);

    return Exercicio(
      id: json['id'] as int,
      nome: (traducao?['name'] as String? ?? '').trim(),
      descricao: _limparHtml(traducao?['description'] as String? ?? ''),
    );
  }

  /// Prioriza a tradução em português (idioma 7); usa o inglês (idioma 2)
  /// como alternativa quando não houver tradução em português.
  static Map<String, dynamic>? _escolherTraducao(List<dynamic> traducoes) {
    Map<String, dynamic>? emIngles;

    for (final item in traducoes) {
      final mapa = item as Map<String, dynamic>;
      final nome = mapa['name'] as String? ?? '';
      if (nome.isEmpty) continue;

      if (mapa['language'] == 7) return mapa;
      if (mapa['language'] == 2) emIngles = mapa;
    }

    if (emIngles != null) return emIngles;
    return traducoes.isNotEmpty ? traducoes.first as Map<String, dynamic> : null;
  }

  static String _limparHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}

/// Representa um nicho (grupo muscular) exibido na tela Home.
class Nicho {
  final String nome;
  final IconData icone;

  /// ID da categoria correspondente na API do WGER.
  final int categoriaWger;

  const Nicho({
    required this.nome,
    required this.icone,
    required this.categoriaWger,
  });
}

const List<Nicho> nichos = [
  Nicho(nome: 'Peito', icone: Icons.fitness_center, categoriaWger: 11),
  Nicho(nome: 'Costas', icone: Icons.accessibility_new, categoriaWger: 12),
  Nicho(nome: 'Pernas', icone: Icons.directions_walk, categoriaWger: 9),
  Nicho(nome: 'Ombros', icone: Icons.sports_gymnastics, categoriaWger: 13),
  Nicho(nome: 'Braços', icone: Icons.sports_martial_arts, categoriaWger: 8),
  Nicho(nome: 'Core', icone: Icons.self_improvement, categoriaWger: 10),
];

/// Representa um ponto no gráfico de evolução de carga de um exercício.
class PontoEvolucao {
  final DateTime data;
  final double cargaMaxima;

  const PontoEvolucao({required this.data, required this.cargaMaxima});
}
