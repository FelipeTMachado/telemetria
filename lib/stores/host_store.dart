import 'package:flutter_triple/flutter_triple.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/api_service.dart';

/// Store responsável por gerenciar o estado da lista de Servidores (Hosts).
/// Implementa o padrão Triple (Loading, Error e State) garantindo que a UI
/// apenas reaja aos estados, isolando a regra de negócio e de cache.
class HostStore extends Store<List<Map<String, dynamic>>> {
  HostStore() : super([]);

  Future<void> loadHosts() async {
    // 1. Muda o estado para Loading (a UI exibirá um spinner automaticamente)
    setLoading(true);

    try {
      // 2. Tenta buscar os dados reais da API
      final hosts = await ApiService.instance.getHosts();
      
      // 3. Sucesso! Salva uma cópia exata no banco de dados offline (Hive)
      final box = Hive.box('telemetry_cache');
      await box.put('ultimos_hosts', hosts);
      
      // 4. Atualiza o estado da Store com os novos dados
      update(hosts);
    } catch (e) {
      // 5. Deu erro na API (ex: Caiu a internet). Vamos procurar o Cache!
      final box = Hive.box('telemetry_cache');
      final cachedHosts = box.get('ultimos_hosts');
      
      if (cachedHosts != null) {
        // Encontrou cache! Converte de volta para a tipagem correta e exibe na tela
        final List<Map<String, dynamic>> parsedCache = List<Map<String, dynamic>>.from(
          (cachedHosts as List).map((e) => Map<String, dynamic>.from(e as Map))
        );
        update(parsedCache); // A tela mostra os dados velhos sem perceber a queda
      } else {
        // Sem internet e sem cache prévio, aí sim quebramos para a tela de erro
        setError(Exception('Sem conexão com a API e sem cache local salvo.'));
      }
    } finally {
      // Independente de dar erro ou sucesso, desliga o Loading
      setLoading(false);
    }
  }
}
