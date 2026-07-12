import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import '../models/metric.dart';

/// Padrão Singleton & Service Pattern
/// Garante uma única instância do serviço de rede ao longo de todo o ciclo de vida do App,
/// abstraindo a complexidade das chamadas HTTP da camada de Visualização (Views).
class ApiService {
  ApiService._privateConstructor();
  static final ApiService instance = ApiService._privateConstructor();

  String? _jwtToken;
  String? _role;

  /// Cliente HTTP injetável para permitir testes unitários (Mocking)
  http.Client httpClient = http.Client();

  /// Retorna o token em cache
  String? get currentToken => _jwtToken;
  
  /// Retorna o role em cache
  String? get currentRole => _role;

  /// Tenta restaurar a sessão ao abrir o App
  Future<bool> init() async {
    final prefs = await SharedPreferences.getInstance();
    _jwtToken = prefs.getString('jwt_token');
    _role = prefs.getString('user_role');
    return _jwtToken != null;
  }

  bool get isAuthenticated => _jwtToken != null;

  /// Realiza o login, abstraindo o endpoint da tela
  Future<void> login(String usuario, String password) async {
    final response = await httpClient.post(
      Uri.parse('${AppConfig.baseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'usuario': usuario, 'senha_plana': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _jwtToken = data['token_jwt'];
      _role = data['role'] ?? 'client';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', _jwtToken!);
      await prefs.setString('user_role', _role!);
      return;
    }
    throw Exception(response.body);
  }

  /// Registro com Convite
  Future<bool> register(String usuario, String senha, String convite) async {
    final response = await httpClient.post(
      Uri.parse('${AppConfig.baseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'usuario': usuario,
        'senha_plana': senha,
        'codigo_convite': convite,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _jwtToken = data['token_jwt'];
      _role = data['role'] ?? 'client';
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', _jwtToken!);
      await prefs.setString('user_role', _role!);
      return true;
    }
    throw Exception('Erro no cadastro: ${response.body}');
  }

  /// Limpa a sessão
  Future<void> logout() async {
    _jwtToken = null;
    _role = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
  }

  /// Repositório de Hosts (Online e Offline)
  Future<List<Map<String, dynamic>>> getHosts() async {
    if (_jwtToken == null) throw Exception("Não autenticado");
    
    // Admins e Super Admins não possuem servidores pessoais, eles monitoram por empresa
    if (_role == 'admin' || _role == 'super_admin') return [];

    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/hosts'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }
    throw Exception('Falha ao ler os servidores no Banco');
  }

  /// Repositório de Métricas
  Future<List<MetricModel>> getMetrics(String hostId, {String range = '15m'}) async {
    if (_jwtToken == null) throw Exception("Não autenticado");

    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/metrics/$hostId?range=$range'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MetricModel.fromJson(json)).toList();
    }
    throw Exception('Falha ao ler o histórico: ${response.body}');
  }

  /// Geração de Convite
  Future<String> generateInvite(String tipo, [String? empresaId]) async {
    if (_jwtToken == null) throw Exception("Não autenticado");

    final response = await httpClient.post(
      Uri.parse('${AppConfig.baseUrl}/admin/invites'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
      body: jsonEncode({
        'tipo': tipo,
        if (empresaId != null) 'empresa_id': empresaId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['codigo'];
    }
    throw Exception('Erro ao gerar convite: ${response.body}');
  }

  Future<void> createCompany(String nome) async {
    if (_jwtToken == null) throw Exception("Não autenticado");
    final response = await httpClient.post(
      Uri.parse('${AppConfig.baseUrl}/admin/companies'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
      body: jsonEncode({'nome': nome}),
    );
    if (response.statusCode != 200) throw Exception('Erro ao criar empresa: ${response.body}');
  }

  Future<List<dynamic>> getCompanies() async {
    if (_jwtToken == null) return [];
    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/admin/companies'),
      headers: {'Authorization': 'Bearer $_jwtToken'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  Future<List<dynamic>> adminGetHosts(String empresaId) async {
    if (_jwtToken == null) return [];
    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/admin/companies/$empresaId/hosts'),
      headers: {'Authorization': 'Bearer $_jwtToken'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Falha ao ler servidores: ${response.body}');
  }

  Future<List<MetricModel>> adminGetMetrics(String empresaId, String hostId, {String range = '15m'}) async {
    if (_jwtToken == null) return [];
    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/admin/companies/$empresaId/hosts/$hostId/metrics?range=$range'),
      headers: {'Authorization': 'Bearer $_jwtToken'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MetricModel.fromJson(json)).toList();
    }
    throw Exception('Falha ao ler métricas: ${response.body}');
  }

  Future<List<dynamic>> getUsers() async {
    if (_jwtToken == null) return [];
    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/admin/users'),
      headers: {'Authorization': 'Bearer $_jwtToken'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  Future<void> toggleCompanyStatus(String empresaId, bool ativa) async {
    if (_jwtToken == null) throw Exception("Não autenticado");
    final response = await httpClient.put(
      Uri.parse('${AppConfig.baseUrl}/admin/companies/$empresaId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
      body: jsonEncode({'ativa': ativa}),
    );
    if (response.statusCode != 200) throw Exception('Erro ao atualizar status: ${response.body}');
  }

  Future<void> toggleUserStatus(String userId, bool ativo) async {
    if (_jwtToken == null) throw Exception("Não autenticado");
    final response = await httpClient.put(
      Uri.parse('${AppConfig.baseUrl}/admin/users/$userId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
      body: jsonEncode({'ativa': ativo}),
    );
    if (response.statusCode != 200) throw Exception('Erro ao atualizar usuário: ${response.body}');
  }

  /// Retorna os detalhes da Empresa (API Key e Nome)
  Future<Map<String, String>> getCompanyDetails() async {
    if (_jwtToken == null) throw Exception("Não autenticado");

    final response = await httpClient.get(
      Uri.parse('${AppConfig.baseUrl}/company/key'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_jwtToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'api_key': data['api_key'],
        'nome': data['nome'] ?? 'Desconhecida',
      };
    }
    throw Exception('Erro ao buscar a chave da empresa.');
  }

  /// Retorna a API Key da Empresa para configurar o Agente (mantida para compatibilidade)
  Future<String> getCompanyKey() async {
    final details = await getCompanyDetails();
    return details['api_key']!;
  }
}
