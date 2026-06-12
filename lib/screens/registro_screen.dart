import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Tela de Registro: recebe o nome do exercício e permite adicionar séries
/// (carga + repetições), salvando o treino localmente via SharedPreferences.
class RegistroScreen extends StatefulWidget {
  final String exercicio;

  const RegistroScreen({super.key, required this.exercicio});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _cargaController = TextEditingController();
  final _repsController = TextEditingController();
  final _storage = StorageService();

  final List<Serie> _series = [];

  @override
  void dispose() {
    _cargaController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _adicionarSerie() {
    final carga = double.tryParse(_cargaController.text.replaceAll(',', '.'));
    final reps = int.tryParse(_repsController.text);

    if (carga == null || reps == null || carga <= 0 || reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe carga e repetições válidas.')),
      );
      return;
    }

    setState(() {
      _series.add(Serie(carga: carga, repeticoes: reps));
      _cargaController.clear();
      _repsController.clear();
    });
  }

  void _removerSerie(int indice) {
    setState(() => _series.removeAt(indice));
  }

  Future<void> _salvarTreino() async {
    if (_series.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos uma série.')),
      );
      return;
    }

    final registro = RegistroTreino(
      exercicio: widget.exercicio,
      data: DateTime.now(),
      series: List.of(_series),
    );

    await _storage.salvarRegistro(registro);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Treino salvo com sucesso!')),
    );

    setState(() => _series.clear());
  }

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: Text(widget.exercicio)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nova série',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _cargaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Carga (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _repsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Repetições',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed: _adicionarSerie,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(backgroundColor: cor),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Séries (${_series.length})',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _series.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhuma série adicionada ainda.',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _series.length,
                      itemBuilder: (context, indice) => SerieItem(
                        numero: indice + 1,
                        serie: _series[indice],
                        onRemover: () => _removerSerie(indice),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _salvarTreino,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: cor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Salvar treino', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
