import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';

/// Card de um nicho (grupo muscular) exibido na grade da tela Home.
///
/// Usa [AnimatedContainer] para dar um leve feedback visual ao toque.
class NichoCard extends StatefulWidget {
  final String nome;
  final IconData icone;
  final VoidCallback onTap;

  const NichoCard({
    super.key,
    required this.nome,
    required this.icone,
    required this.onTap,
  });

  @override
  State<NichoCard> createState() => _NichoCardState();
}

class _NichoCardState extends State<NichoCard> {
  bool _pressionado = false;

  void _definirPressionado(bool valor) => setState(() => _pressionado = valor);

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTapDown: (_) => _definirPressionado(true),
      onTapUp: (_) => _definirPressionado(false),
      onTapCancel: () => _definirPressionado(false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..scaleByDouble(
            _pressionado ? 0.95 : 1.0,
            _pressionado ? 0.95 : 1.0,
            1.0,
            1.0,
          ),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: _pressionado ? cor.withValues(alpha: 0.22) : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cor.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icone, size: 42, color: cor),
            const SizedBox(height: 12),
            Text(
              widget.nome,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card clicável que representa um exercício na tela de Exercícios.
class ExercicioCard extends StatelessWidget {
  final String nome;
  final String descricao;
  final VoidCallback onTap;

  const ExercicioCard({
    super.key,
    required this.nome,
    required this.descricao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          nome,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        subtitle: descricao.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  descricao,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
                ),
              )
            : null,
        trailing: Icon(Icons.chevron_right, color: cor),
        onTap: onTap,
      ),
    );
  }
}

/// Item de uma série (carga + repetições) com botão para remover.
class SerieItem extends StatelessWidget {
  final int numero;
  final Serie serie;
  final VoidCallback onRemover;

  const SerieItem({
    super.key,
    required this.numero,
    required this.serie,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: cor.withValues(alpha: 0.2),
            child: Text(
              '$numero',
              style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              '${serie.carga.toStringAsFixed(1)} kg  ×  ${serie.repeticoes} reps',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: onRemover,
          ),
        ],
      ),
    );
  }
}

/// Gráfico de linha mostrando a evolução da carga máxima de um exercício.
class GraficoEvolucao extends StatelessWidget {
  final String exercicio;
  final List<PontoEvolucao> dados;

  const GraficoEvolucao({
    super.key,
    required this.exercicio,
    required this.dados,
  });

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;

    final pontos = <FlSpot>[
      for (var i = 0; i < dados.length; i++) FlSpot(i.toDouble(), dados[i].cargaMaxima),
    ];

    final maiorCarga = dados.map((d) => d.cargaMaxima).reduce((a, b) => a > b ? a : b);
    final eixoMaximo = maiorCarga <= 0 ? 10.0 : maiorCarga * 1.2;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercicio,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Carga máxima ao longo do tempo (kg)',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: eixoMaximo,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: eixoMaximo / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.white.withValues(alpha: 0.08),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final indice = value.toInt();
                        if (indice < 0 || indice >= dados.length) {
                          return const SizedBox.shrink();
                        }
                        final data = dados[indice].data;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: pontos,
                    isCurved: true,
                    color: cor,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: cor.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
