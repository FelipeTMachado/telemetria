/// Padrão DTO (Data Transfer Object) e Data Class
/// Utilizado para isolar o parsing JSON do código de visualização.
class MetricModel {
  final double cpuUsage;
  final int ramUsage;
  final DateTime timestamp;

  MetricModel({
    required this.cpuUsage,
    required this.ramUsage,
    required this.timestamp,
  });

  /// Factory Constructor para desserialização segura
  factory MetricModel.fromJson(Map<String, dynamic> json) {
    return MetricModel(
      cpuUsage: (json['cpu_usage'] as num).toDouble(),
      ramUsage: json['ram_usage'] as int,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }
}
