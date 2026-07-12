import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/metric.dart';
import '../services/api_service.dart';

/// Tela de Métricas Avançadas (Versão Assíncrona / Real-Time)
class MetricsScreen extends StatefulWidget {
  final String hostId;
  final String? empresaId; // Usado pelo painel de admin para inspecionar

  const MetricsScreen({super.key, required this.hostId, this.empresaId});

  @override
  State<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends State<MetricsScreen> {
  List<MetricModel> _metrics = [];
  bool _isLoading = true;
  String? _error;
  Timer? _timer;
  String _selectedRange = '15m';

  @override
  void initState() {
    super.initState();
    _fetchData();
    // Inicia o Polling: Atualiza a tela a cada 5 segundos de forma invisível
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchData(isBackground: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Limpa o timer para não gastar bateria ao sair da tela
    super.dispose();
  }

  Future<void> _fetchData({bool isBackground = false}) async {
    try {
      List<MetricModel> data;
      if (widget.empresaId != null) {
        data = await ApiService.instance.adminGetMetrics(widget.empresaId!, widget.hostId, range: _selectedRange);
      } else {
        data = await ApiService.instance.getMetrics(widget.hostId, range: _selectedRange);
      }
      if (mounted) {
        setState(() {
          _metrics = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!isBackground && mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _metrics.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Métricas: ${widget.hostId}', style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && _metrics.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Métricas: ${widget.hostId}'), backgroundColor: Colors.transparent, elevation: 0),
        body: Center(child: Text('Erro: $_error')),
      );
    }

    int thresholdSeconds = 20;
    if (_selectedRange == '1h') thresholdSeconds = 120; // Bloco de 1m + margem
    if (_selectedRange == '5h') thresholdSeconds = 360; // Bloco de 5m + margem
    if (_selectedRange == '24h') thresholdSeconds = 2100; // Bloco de 30m + margem (35 mins)

    return Scaffold(
      appBar: AppBar(
        title: Text('Ao Vivo: ${widget.hostId}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Icon(
              Icons.circle, 
              color: (_metrics.isNotEmpty && (DateTime.now().difference(_metrics.last.timestamp).inSeconds < thresholdSeconds)) 
                  ? Colors.greenAccent 
                  : Colors.redAccent, 
              size: 12,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Uso de CPU',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                DropdownButton<String>(
                  value: _selectedRange,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold),
                  underline: const SizedBox(),
                  icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface),
                  items: const [
                    DropdownMenuItem(value: '15m', child: Text('15 Minutos')),
                    DropdownMenuItem(value: '1h', child: Text('1 Hora')),
                    DropdownMenuItem(value: '5h', child: Text('5 Horas')),
                    DropdownMenuItem(value: '24h', child: Text('24 Horas')),
                  ],
                  onChanged: (val) {
                    if (val != null && val != _selectedRange) {
                      setState(() {
                        _selectedRange = val;
                        _isLoading = true;
                      });
                      _fetchData();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.only(right: 18, left: 12, top: 32, bottom: 12),
                child: _metrics.isEmpty
                    ? const Center(child: Text('Aguardando envio do agente...'))
                    : _buildChart(_metrics, context),
              ),
            ),
            const SizedBox(height: 24),
            _buildStatsSummary(_metrics),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<MetricModel> metrics, BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final spots = metrics.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.cpuUsage);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (value) {
            return const FlLine(color: Colors.white10, strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // Mantido oculto para focar na linha em tempo real
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                );
              },
              reservedSize: 42,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (metrics.length > 1 ? metrics.length - 1 : 1).toDouble(),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: colors.primary,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  colors.primary.withOpacity(0.3),
                  colors.primary.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary(List<MetricModel> metrics) {
    if (metrics.isEmpty) return const SizedBox();
    
    final latest = metrics.last;
    final maxCpu = metrics.map((m) => m.cpuUsage).reduce((a, b) => a > b ? a : b);

    // O agente envia em Bytes crus. 1024 * 1024 * 1024 = 1 GB.
    final ramGb = latest.ramUsage / (1024 * 1024 * 1024);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _statCard('CPU Atual', '${latest.cpuUsage.toStringAsFixed(1)}%'),
        _statCard('RAM Atual', '${ramGb.toStringAsFixed(1)} GB'),
        _statCard('Pico CPU', '${maxCpu.toStringAsFixed(1)}%'),
      ],
    );
  }

  Widget _statCard(String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}
