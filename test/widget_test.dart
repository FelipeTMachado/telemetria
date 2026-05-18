import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:segundo/main.dart'; 

class MockPathProvider extends Fake with MockPlatformInterfaceMixin implements PathProviderPlatform {
  String? _path;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    _path ??= Directory.systemTemp.createTempSync('teste_nitrite_doc').path;
    return _path;
  }

  @override
  Future<String?> getApplicationSupportPath() async => getApplicationDocumentsPath();
  @override
  Future<String?> getTemporaryPath() async => getApplicationDocumentsPath();
}

void main() {
  setUpAll(() {
    PathProviderPlatform.instance = MockPathProvider();
  });

  testWidgets('Deve adicionar uma nova métrica na lista ao clicar no botão', (WidgetTester tester) async {
    // CARREGA O APP
    await tester.pumpWidget(const TelemetriaApp());

    // AGUARDA INICIAR O DB (I/O do Nitrite/Hive)
    await tester.runAsync(() async {
      int attempts = 0;
      while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty && attempts < 200) {
        await Future.delayed(const Duration(milliseconds: 100));
        await tester.pump();
        attempts++;
      }
    });

    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      await tester.pumpAndSettle();
    }

    // VERIFICA SE O DB TA PRONTO E INICIADO
    expect(find.byType(FloatingActionButton), findsOneWidget, reason: 'O banco de dados não inicializou a tempo.');
    expect(find.byType(ListTile), findsNothing);

    // CLICA NO BOTAO
    await tester.tap(find.byType(FloatingActionButton));
    
    // ESPERA O DB
    await tester.runAsync(() async {
      int attempts = 0;
      while (find.byType(ListTile).evaluate().isEmpty && attempts < 100) {
        await Future.delayed(const Duration(milliseconds: 100));
        await tester.pump();
        attempts++;
      }
    });
    
    await tester.pumpAndSettle();

    // VALIDA OS DADOS FINAIS
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.textContaining('Servidor: arch-prod-1'), findsOneWidget);
    expect(find.textContaining('CPU:'), findsOneWidget);
    expect(find.textContaining('RAM:'), findsOneWidget);
  });
}
