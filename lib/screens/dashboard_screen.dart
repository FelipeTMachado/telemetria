import 'package:flutter/material.dart';
import 'package:flutter_triple/flutter_triple.dart';
import '../services/api_service.dart';
import '../stores/host_store.dart';
import 'login_screen.dart';
import 'metrics_screen.dart';
import 'admin_screen.dart';
import 'agent_setup_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final HostStore _hostStore = HostStore();
  String _empresaNome = 'Carregando empresa...';
  int _selectedIndex = 0; // Controle da BottomNavigationBar

  @override
  void initState() {
    super.initState();
    _fetchData();
    _fetchCompanyData();
  }

  void _fetchData() {
    _hostStore.loadHosts();
  }

  Future<void> _fetchCompanyData() async {
    try {
      final details = await ApiService.instance.getCompanyDetails();
      if (mounted) {
        setState(() {
          _empresaNome = details['nome'] ?? 'Minha Empresa';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _empresaNome = 'Sua Empresa');
    }
  }

  Future<bool> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('Encerrar Sessão', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        content: Text('Tem certeza que deseja sair do sistema?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('SAIR'),
          )
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final confirm = await _confirmLogout();
        if (confirm) {
          await ApiService.instance.logout();
          if (mounted) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
          }
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedIndex == 0 ? 'Meus Servidores' : 'Painel de Operações',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              _empresaNome,
              style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Mostrar Refresh apenas na aba de Servidores
          if (_selectedIndex == 0)
            IconButton(
              icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.primary),
              tooltip: 'Atualizar Dados',
              onPressed: _fetchData,
            ),
          IconButton(
            icon: Icon(Icons.settings, color: Theme.of(context).colorScheme.primary),
            tooltip: 'Configurações',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          // Botão de Sair agora está discreto, mesma cor do resto da AppBar
          IconButton(
            icon: Icon(Icons.exit_to_app, color: Theme.of(context).colorScheme.primary),
            tooltip: 'Sair',
            onPressed: () async {
              final confirm = await _confirmLogout();
              if (confirm) {
                await ApiService.instance.logout();
                if (mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _selectedIndex == 0 ? _buildServidoresTab() : _buildOperacoesTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            // Se voltou para servidores, forçamos um refresh suave dos dados
            if (index == 0) _fetchData();
          });
        },
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dns_rounded),
            label: 'Servidores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_customize_rounded),
            label: 'Operações',
          ),
        ],
      ),
    ));
  }

  // ==========================================
  // ABA 1: SERVIDORES (Gerenciado pelo Triple + Hive)
  // ==========================================
  Widget _buildServidoresTab() {
    return ScopedBuilder<HostStore, List<Map<String, dynamic>>>(
      store: _hostStore,
      onLoading: (context) => Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary)),
      onError: (context, error) => Center(
        child: Text(
          '${error.toString().replaceAll("Exception: ", "")}',
          style: const TextStyle(color: Colors.redAccent, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
      onState: (context, hosts) {
        if (hosts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Nenhum servidor encontrado.\n\nVá para a aba "Operações" e instale um Agente.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 16),
              ),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.9,
          ),
          itemCount: hosts.length,
          itemBuilder: (context, index) {
            return _buildHostCard(hosts[index], context);
          },
        );
      },
    );
  }

  // ==========================================
  // ABA 2: OPERAÇÕES (PAINEL)
  // ==========================================
  Widget _buildOperacoesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ferramentas da Empresa',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(
            'Acesse as configurações do seu ambiente.',
            style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.secondary),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              // Botão Instalar Agente aparece apenas para clientes/desenvolvedores
              if (ApiService.instance.currentRole == 'client' || ApiService.instance.currentRole == null)
                _buildActionCard(
                  title: 'Instalar Agente',
                  icon: Icons.terminal,
                  color: Theme.of(context).colorScheme.primary,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AgentSetupScreen()));
                  },
                ),
              // Botão Painel Admin aparece apenas para administradores
              if (ApiService.instance.currentRole == 'admin' || ApiService.instance.currentRole == 'super_admin')
                _buildActionCard(
                  title: 'Painel Corporativo',
                  icon: Icons.admin_panel_settings,
                  color: Theme.of(context).colorScheme.primary,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen()));
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // COMPONENTES AUXILIARES
  // ==========================================
  Widget _buildHostCard(Map<String, dynamic> hostData, BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final String host = hostData['host_id'];
    final bool isOnline = hostData['status'] == 'online';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MetricsScreen(hostId: host)),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.primary.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                Icon(Icons.dns_rounded, size: 48, color: isOnline ? colors.primary : Colors.grey),
                Container(
                  margin: const EdgeInsets.only(left: 32, bottom: 32),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isOnline ? Colors.greenAccent : Colors.redAccent,
                    shape: BoxShape.circle,
                    boxShadow: isOnline
                        ? const [BoxShadow(color: Colors.greenAccent, blurRadius: 8, spreadRadius: 2)]
                        : const [BoxShadow(color: Colors.redAccent, blurRadius: 8, spreadRadius: 2)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              host,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isOnline ? colors.onSurface : Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              isOnline ? 'Status: Online' : 'Status: Offline',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isOnline ? colors.primary : Colors.redAccent.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            border: Border.all(color: color.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 42),
              const SizedBox(height: 16),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
