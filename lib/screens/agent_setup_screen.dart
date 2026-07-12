import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

class AgentSetupScreen extends StatefulWidget {
  const AgentSetupScreen({super.key});
  @override
  State<AgentSetupScreen> createState() => _AgentSetupScreenState();
}

class _AgentSetupScreenState extends State<AgentSetupScreen> {
  String? _apiKey;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchKey();
  }

  void _fetchKey() async {
    try {
      final key = await ApiService.instance.getCompanyKey();
      setState(() {
        _apiKey = key;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar Servidor'), backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.memory, size: 100, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 24),
              Text('Para monitorar um novo servidor, não é necessário cadastrá-lo manualmente. Basta instalar o Agente na máquina e colar a sua Chave de API única da empresa.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 48),
              if (_isLoading) const CircularProgressIndicator()
              else if (_apiKey != null) ...[
                Text('Sua Chave da Empresa (API Key):', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: Theme.of(context).colorScheme.primary)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(_apiKey!, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: Icon(Icons.copy, color: Theme.of(context).colorScheme.primary),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _apiKey!));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API Key copiada para a área de transferência!')));
                        },
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Assim que o servidor for ligado, ele aparecerá automaticamente no Painel!', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
