import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/register_screen.dart';

void main() {
  group('Autenticação e Registro', () {
    testWidgets('LoginScreen exibe os campos corretamente', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      // VERIFICA SE OS TEXTOS DE BOAS VINDAS E BOTOES EXISTEM
      expect(find.text('Telemetria SaaS'), findsOneWidget);
      expect(find.text('ACESSAR PAINEL'), findsOneWidget);
      expect(find.text('Não tem uma conta? Cadastre-se com um Convite'), findsOneWidget);

      // VERIFICA SE EXISTEM 2 CAMPOS DE TEXTO (USUARIO E SENHA)
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('RegisterScreen exibe os campos corretamente', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

      // VERIFICAR SE OS BOTOES E TEXTOS ESTAO CORRETOS
      expect(find.text('Criar Nova Conta'), findsOneWidget);
      expect(find.text('REGISTRAR'), findsOneWidget);

      // VERIFICA SE EXISTEM 3 CAMPOS DE TEXTO (USUARIO, SENHA, CONVITE)
      expect(find.byType(TextField), findsNWidgets(3));
    });

    testWidgets('Navegação do Login para Registro', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      // TOCA NO BOTAO DE CADASTRAR
      await tester.tap(find.text('Não tem uma conta? Cadastre-se com um Convite'));
      await tester.pumpAndSettle(); // AGUARDA A ANIMACAO DA TRANSICAO

      // VERIFICA SE A TELA DE REGISTRO APARECEU
      expect(find.byType(RegisterScreen), findsOneWidget);
    });
  });
}
