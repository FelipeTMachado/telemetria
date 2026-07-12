import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/metric.dart';

void main() {
  group('MetricModel Unit Tests', () {
    test('Should parse JSON correctly', () {
      final json = {
        'cpu_usage': 45.5,
        'ram_usage': 1024,
        'timestamp': 1714578000000,
      };

      final metric = MetricModel.fromJson(json);

      expect(metric.cpuUsage, 45.5);
      expect(metric.ramUsage, 1024);
      expect(metric.timestamp, DateTime.fromMillisecondsSinceEpoch(1714578000000));
    });

    test('Should handle int being passed as double for cpu_usage', () {
      final json = {
        'cpu_usage': 45,
        'ram_usage': 2048,
        'timestamp': 1714578000000,
      };

      final metric = MetricModel.fromJson(json);

      expect(metric.cpuUsage, 45.0);
    });
  });
}
