import 'dart:math';
import 'package:flutter/material.dart';
import 'package:nitrite/nitrite.dart';
import 'package:nitrite_hive_adapter/nitrite_hive_adapter.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const TelemetriaApp());
}

class TelemetriaApp extends StatelessWidget {
  const TelemetriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telemetria Nitrite',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const PainelTelemetria(),
    );
  }
}

class PainelTelemetria extends StatefulWidget {
  const PainelTelemetria({super.key});

  @override
  State<PainelTelemetria> createState() => _PainelTelemetriaState();
}

class _PainelTelemetriaState extends State<PainelTelemetria> {
  late Nitrite _db;
  late NitriteCollection _collection;
  List<Document> _metricas = [];
  bool _isDbReady = false;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _initDb();
  }

  Future<void> _initDb() async {
    // OBTEM O DIRETORIO 
    final directory = await getApplicationDocumentsDirectory();
    final dbPath = '${directory.path}/telemetria_server.db';

    // UTILIZAR O ADAPTADOR HIVE (ENTENDER POR QUE)
    // TENTEI SO SALVANDO DIRETO EM MEMORIA, MAS PELO QUE VI É OBRIGATORIO USAR UM ADAPTER AQUI
    var storeModule = HiveModule.withConfig()
        .path(dbPath)
        .build();

    // INICIALIZA O BANCO
    _db = await Nitrite.builder()
        .loadModule(storeModule)
        .openOrCreate();

    _collection = await _db.getCollection('server_metrics');
    await _collection.createIndex(['server_id'], indexOptions(IndexType.nonUnique));
    
    _carregarMetricas();
  }

  Future<void> _carregarMetricas() async {
    var cursor = _collection.find();
    var docs = await cursor.toList();
    
    docs.sort((a, b) {
      int timeA = a['timestamp'] as int;
      int timeB = b['timestamp'] as int;
      return timeB.compareTo(timeA); 
    });
    
    setState(() {
      _metricas = docs;
      _isDbReady = true;
    });
  }

  Future<void> _coletarMetricaMock() async {
    double cpu = 30.0 + _random.nextDouble() * 65.0;
    double ram = 40.0 + _random.nextDouble() * 50.0;

    var novaMetrica = emptyDocument()
      ..put('server_id', 'arch-prod-1')
      ..put('cpu_usage', cpu)
      ..put('ram_usage', ram)
      ..put('timestamp', DateTime.now().millisecondsSinceEpoch);

    await _collection.insert(novaMetrica);
    _carregarMetricas();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Métricas (Persistente)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: !_isDbReady
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _metricas.length,
              itemBuilder: (context, index) {
                var doc = _metricas[index];
                
                var cpu = (doc['cpu_usage'] as double).toStringAsFixed(1);
                var ram = (doc['ram_usage'] as double).toStringAsFixed(1);
                var date = DateTime.fromMillisecondsSinceEpoch(doc['timestamp'] as int);
                var formatTime = '${date.hour}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
                
                bool alertaCpu = (doc['cpu_usage'] as double) > 80.0;

                return ListTile(
                  leading: Icon(
                    alertaCpu ? Icons.warning : Icons.dns,
                    color: alertaCpu ? Colors.red : Colors.green,
                  ),
                  title: Text('CPU: $cpu% | RAM: $ram%'),
                  subtitle: Text('Servidor: ${doc['server_id']} - $formatTime'),
                );
              },
            ),
      floatingActionButton: !_isDbReady 
        ? null 
        : FloatingActionButton.extended(
            onPressed: _coletarMetricaMock,
            icon: const Icon(Icons.add_chart),
            label: const Text('Coletar Métrica'),
          ),
    );
  }
}