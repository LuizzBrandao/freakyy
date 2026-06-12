import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'registro_screen.dart';

/// Tela de Exercícios: recebe o nome do nicho e lista exercícios da API WGER.
class ExerciciosScreen extends StatefulWidget {
  final String nicho;

  const ExerciciosScreen({super.key, required this.nicho});

  @override
  State<ExerciciosScreen> createState() => _ExerciciosScreenState();
}

class _ExerciciosScreenState extends State<ExerciciosScreen> {
  final WgerService _servico = WgerService();
  late Future<List<Exercicio>> _futureExercicios;

  bool _visivel = false;

  @override
  void initState() {
    super.initState();
    // Consome a API do WGER (via WgerService, em services.dart) ao abrir a tela.
    _futureExercicios = _servico.buscarExercicios(widget.nicho);

    // Pequeno atraso para disparar o fade-in da lista assim que ela aparece.
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _visivel = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nicho)),
      body: FutureBuilder<List<Exercicio>>(
        future: _futureExercicios,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Não foi possível carregar os exercícios.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
              ),
            );
          }

          final exercicios = snapshot.data ?? [];

          if (exercicios.isEmpty) {
            return Center(
              child: Text(
                'Nenhum exercício encontrado para ${widget.nicho}.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            );
          }

          return AnimatedOpacity(
            opacity: _visivel ? 1 : 0,
            duration: const Duration(milliseconds: 400),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: exercicios.length,
              itemBuilder: (context, indice) {
                final exercicio = exercicios[indice];
                return ExercicioCard(
                  nome: exercicio.nome,
                  descricao: exercicio.descricao,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegistroScreen(exercicio: exercicio.nome),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
