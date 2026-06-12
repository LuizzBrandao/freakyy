import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Tela de Histórico: exibe os registros salvos por data e o gráfico de
/// evolução da carga máxima de cada exercício.
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => HistoricoScreenState();
}

class HistoricoScreenState extends State<HistoricoScreen> {
  final _storage = StorageService();
  late Future<List<RegistroTreino>> _futureRegistros;

  @override
  void initState() {
    super.initState();
    _futureRegistros = _storage.carregarRegistros();
  }

  /// Recarrega os registros salvos (chamado ao voltar para esta tela).
  Future<void> recarregar() async {
    setState(() {
      _futureRegistros = _storage.carregarRegistros();
    });
    await _futureRegistros;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: FutureBuilder<List<RegistroTreino>>(
        future: _futureRegistros,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final registros = snapshot.data ?? [];

          if (registros.isEmpty) {
            return RefreshIndicator(
              onRefresh: recarregar,
              child: ListView(
                children: [
                  SizedBox(
                    height: 400,
                    child: Center(
                      child: Text(
                        'Nenhum treino registrado ainda.',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final agrupados = <String, List<RegistroTreino>>{};
          for (final registro in registros) {
            agrupados.putIfAbsent(registro.exercicio, () => []).add(registro);
          }
          for (final lista in agrupados.values) {
            lista.sort((a, b) => a.data.compareTo(b.data));
          }

          return RefreshIndicator(
            onRefresh: recarregar,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                for (final entrada in agrupados.entries)
                  ..._construirSecao(entrada.key, entrada.value),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _construirSecao(String exercicio, List<RegistroTreino> registros) {
    final pontos = [
      for (final r in registros) PontoEvolucao(data: r.data, cargaMaxima: r.cargaMaxima),
    ];

    return [
      if (pontos.length >= 2)
        GraficoEvolucao(exercicio: exercicio, dados: pontos)
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            exercicio,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      for (final registro in registros.reversed) _construirCartaoRegistro(registro),
      const Divider(color: Colors.white12, height: 24),
    ];
  }

  Widget _construirCartaoRegistro(RegistroTreino registro) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatarData(registro.data),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final serie in registro.series)
                Chip(
                  label: Text('${serie.carga.toStringAsFixed(1)}kg × ${serie.repeticoes}'),
                  backgroundColor: const Color(0xFF2A2A2A),
                  labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year} às $hora:$minuto';
  }
}
