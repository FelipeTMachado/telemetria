import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/services/api_service.dart';

void main() {
  setUp(() {
    // PERMITE QUE TESTES UNITARIOS INICIALIZEM O SHAREDPREFERECES EM MEMORIA
    SharedPreferences.setMockInitialValues({});
  });

  group('ApiService Unit Tests', () {
    test('Login bem-sucedido salva token e altera estado', () async {
      // 1. INJETAR UM MOCKCLIENT SIMULANDO UMA RESPOSTA 200 OK DA API
      ApiService.instance.httpClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response('{"token_jwt": "mock_token_abc", "role": "admin"}', 200);
        }
        return http.Response('Not Found', 404);
      });

      // 2. CHAMAR O LOGIN
      await ApiService.instance.login('admin', '123456');

      // 3. VALIDAR SE O TOKEN E O PAPEL FORAM ARMAZENADOS EM CACHE
      expect(ApiService.instance.currentToken, 'mock_token_abc');
      expect(ApiService.instance.currentRole, 'admin');
      expect(ApiService.instance.isAuthenticated, isTrue);
    });

    test('Login com senha incorreta joga Exception', () async {
      // 1. INJETAR UM MOCKCLIENT SIMULANDO UMA RESPOSTA 401 DA API
      ApiService.instance.httpClient = MockClient((request) async {
        return http.Response('Credenciais inválidas', 401);
      });

      // 2. VALIDAR QUE A CHAMADA DISPARA UMA EXCEPTION
      expect(
        () async => await ApiService.instance.login('admin', 'wrong'),
        throwsException,
      );
    });

    test('Logout limpa os dados em cache', () async {
      await ApiService.instance.logout();
      
      expect(ApiService.instance.currentToken, isNull);
      expect(ApiService.instance.currentRole, isNull);
      expect(ApiService.instance.isAuthenticated, isFalse);
    });

    test('getHosts lança Exception se não estiver autenticado', () async {
      await ApiService.instance.logout(); // GARANTE O ESTADO DESLOGADO

      expect(
        () async => await ApiService.instance.getHosts(),
        throwsException,
      );
    });
  });
}
