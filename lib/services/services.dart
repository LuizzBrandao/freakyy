import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

// ============================================================
// API EXTERNA: WGER (https://wger.de/api/v2/)
// Esta classe é o único ponto do app que faz requisições HTTP.
// ============================================================
/// Responsável por consumir a API pública do WGER (https://wger.de/api/v2/).
class WgerService {
  static const _baseUrl = 'https://wger.de/api/v2';

  /// Quantidade máxima de exercícios exibidos por nicho.
  static const _maxExercicios = 5;

  /// Retorna o ID de categoria do WGER correspondente ao nome do nicho.
  int _categoriaPorNicho(String nicho) {
    final encontrado = nichos.firstWhere(
      (n) => n.nome == nicho,
      orElse: () => nichos.first,
    );
    return encontrado.categoriaWger;
  }

  /// Busca os exercícios de uma categoria do WGER, priorizando traduções
  /// em português e limitando o total exibido por nicho.
  Future<List<Exercicio>> buscarExercicios(String nicho) async {
    final categoria = _categoriaPorNicho(nicho);

    // --- Chamada à API WGER ---
    final uri = Uri.parse(
      '$_baseUrl/exerciseinfo/?category=$categoria&language=2&limit=20&format=json',
    );
    final resposta = await http.get(uri);
    // --- Fim da chamada à API ---

    if (resposta.statusCode != 200) {
      throw Exception('Falha ao carregar exercícios (HTTP ${resposta.statusCode})');
    }

    final dados = json.decode(resposta.body) as Map<String, dynamic>;
    final resultados = dados['results'] as List<dynamic>? ?? [];

    // Converte cada item do JSON da API em um objeto Exercicio (ver models.dart)
    return resultados
        .map((item) => Exercicio.fromJson(item as Map<String, dynamic>))
        .where((exercicio) => exercicio.nome.isNotEmpty)
        .take(_maxExercicios)
        .toList();
  }
}

/// Persiste os registros de treino localmente usando SharedPreferences.
class StorageService {
  static const _chave = 'registros_treino';

  /// Carrega todos os registros de treino salvos.
  Future<List<RegistroTreino>> carregarRegistros() async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getStringList(_chave) ?? [];

    return dados
        .map((item) => RegistroTreino.fromJson(json.decode(item) as Map<String, dynamic>))
        .toList();
  }

  /// Adiciona um novo registro de treino à lista salva.
  Future<void> salvarRegistro(RegistroTreino registro) async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getStringList(_chave) ?? [];

    dados.add(json.encode(registro.toJson()));
    await prefs.setStringList(_chave, dados);
  }
}
