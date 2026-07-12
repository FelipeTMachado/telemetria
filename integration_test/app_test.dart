import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End App Test', () {
    testWidgets('Should complete full login flow', (WidgetTester tester) async {
      // Limpa os dados de sessão para simular uma primeira instalação limpa
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      app.main();
      
      // Espera a SplashScreen sumir e as animações terminarem
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verifica se estamos na tela de Login (procura pelo botão de Acessar)
      expect(find.text('ACESSAR PAINEL'), findsOneWidget);

      // Encontra os campos de texto
      final userField = find.byType(TextField).first;
      final passField = find.byType(TextField).last;
      final loginButton = find.text('ACESSAR PAINEL');

      // Limpa os campos por segurança (caso venham preenchidos) e digita as credenciais
      await tester.enterText(userField, 'eds.riodosul');
      await tester.pumpAndSettle();
      
      await tester.enterText(passField, '123456');
      await tester.pumpAndSettle();

      // Fecha o teclado virtual
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      // Rola a tela até o botão (caso a tela do emulador seja pequena)
      await tester.ensureVisible(loginButton);
      await tester.pumpAndSettle();

      // Clica no botão de login (pegamos o ElevatedButton ao invés do texto pra evitar bugs de HitTest)
      final btn = find.ancestor(of: loginButton, matching: find.byType(ElevatedButton));
      await tester.tap(btn.evaluate().isNotEmpty ? btn : loginButton);
      
      // Dá tempo para a requisição de API acontecer e a nova tela carregar
      await tester.pump(const Duration(seconds: 5));

      // Se por acaso a tela de login ainda estiver visível, vamos ver se tem alguma mensagem de erro de API
      if (find.text('ACESSAR PAINEL').evaluate().isNotEmpty) {
        final errorText = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).join(', ');
        fail('O Login falhou! A tela não mudou. Textos na tela: $errorText');
      }

      // Se o login for um sucesso, a AppBar de uma das telas pós-login vai estar presente.
      expect(find.text('ACESSAR PAINEL'), findsNothing);
      expect(find.byType(AppBar), findsWidgets);
    });
  });
}
