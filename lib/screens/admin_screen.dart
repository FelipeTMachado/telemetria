import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'company_hosts_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _companies = [];
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild para esconder/mostrar FAB entre abas
    });
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final comps = await ApiService.instance.getCompanies();
      final usrs = await ApiService.instance.getUsers();
      setState(() {
        _companies = comps;
        _users = usrs;
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _createNewCompany() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('Registrar Nova Empresa', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        content: TextField(
          controller: ctrl,
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
          decoration: InputDecoration(
            labelText: 'Nome da Empresa',
            labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.24))),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancelar', style: TextStyle(color: Theme.of(context).colorScheme.secondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary),
            onPressed: () async {
              if (ctrl.text.isEmpty) return;
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              try {
                await ApiService.instance.createCompany(ctrl.text);
                await _loadData();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                setState(() => _isLoading = false);
              }
            },
            child: const Text('CRIAR'),
          )
        ],
      )
    );
  }

  void _generateInviteDialog(String tipo, [String? empresaId, String? empresaNome]) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      final code = await ApiService.instance.generateInvite(tipo, empresaId);
      if (!mounted) return;
      Navigator.pop(context); // Fechar loading

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text(
            tipo == 'admin' ? 'Convite de NOVO ADMINISTRADOR' : 'Convite: $empresaNome',
            style: TextStyle(color: tipo == 'admin' ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tipo == 'admin' 
                  ? 'ATENÇÃO: Este código serve para criar um NOVO ADMINISTRADOR. Ele terá poder para cadastrar empresas e convidar desenvolvedores. Envie com cuidado.' 
                  : 'Envie este código para um DESENVOLVEDOR para que ele tenha acesso exclusivamente a gerenciar os servidores desta empresa.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: tipo == 'admin' ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary),
                ),
                child: Text(code, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: tipo == 'admin' ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary, letterSpacing: 2)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Fechar', style: TextStyle(color: Theme.of(context).colorScheme.secondary))),
            ElevatedButton.icon(
              icon: Icon(Icons.copy),
              label: Text('COPIAR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: tipo == 'admin' ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Código copiado para a área de transferência!')));
                Navigator.pop(ctx);
              },
            )
          ],
        )
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancelar', style: TextStyle(color: Theme.of(context).colorScheme.secondary))),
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
    // Checagem segura caso a variável seja super_admin ou admin
    final isSuper = ApiService.instance.currentRole == 'super_admin';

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
        title: Text('Painel Corporativo', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (isSuper)
            IconButton(
              tooltip: 'Adicionar Novo Administrador (Agência)',
              icon: Icon(Icons.security, color: Theme.of(context).colorScheme.secondary),
              onPressed: () => _generateInviteDialog('admin'),
            ),
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.secondary),
            tooltip: 'Atualizar Dados',
            onPressed: _loadData,
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Theme.of(context).colorScheme.secondary),
            tooltip: 'Configurações',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            icon: Icon(Icons.exit_to_app, color: Theme.of(context).colorScheme.secondary),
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.business), text: 'Minhas Empresas'),
            Tab(icon: Icon(Icons.people), text: 'Desenvolvedores'),
          ],
        ),
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _buildCompaniesTab(),
              _buildUsersTab(),
            ],
          ),
      floatingActionButton: _tabController.index == 0 
        ? FloatingActionButton.extended(
            onPressed: _createNewCompany,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            icon: const Icon(Icons.add_business),
            label: const Text('Nova Empresa', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        : null,
    ));
  }

  Widget _buildCompaniesTab() {
    if (_companies.isEmpty) {
      return Center(child: Text('Nenhuma empresa cadastrada no seu portfólio.', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 16)));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 80),
      itemCount: _companies.length,
      itemBuilder: (ctx, i) {
        final comp = _companies[i];
        final bool ativa = comp['ativa'] ?? true;
        
        return Card(
          color: ativa ? Theme.of(context).colorScheme.surface : Colors.redAccent.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: ativa ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.redAccent.withOpacity(0.5))),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ativa ? Theme.of(context).colorScheme.primary : Colors.redAccent,
                    child: Icon(ativa ? Icons.business : Icons.block, color: Theme.of(context).colorScheme.onPrimary),
                  ),
                  title: Text(comp['nome'] ?? 'Sem nome', style: TextStyle(fontWeight: FontWeight.bold, color: ativa ? Theme.of(context).colorScheme.primary : Colors.redAccent, decoration: ativa ? null : TextDecoration.lineThrough, fontSize: 18)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('ID: ${comp['id']}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      if (!ativa)
                        Text('EMPRESA SUSPENSA', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      if (comp['admin_usuario'] != null) ...[
                        const SizedBox(height: 2),
                        Text('Gestor (Admin): ${comp['admin_usuario']}', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),
              ),
              Divider(color: Theme.of(context).colorScheme.surface, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Botão de Suspender/Reativar
                    IconButton(
                      tooltip: ativa ? 'Suspender Empresa' : 'Reativar Empresa',
                      icon: Icon(ativa ? Icons.pause_circle_outline : Icons.play_circle_outline, color: ativa ? Colors.orangeAccent : Colors.greenAccent),
                      onPressed: () async {
                        try {
                          setState(() => _isLoading = true);
                          await ApiService.instance.toggleCompanyStatus(comp['id'], !ativa);
                          await _loadData();
                        } catch (e) {
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                          setState(() => _isLoading = false);
                        }
                      },
                    ),
                    
                    // O ícone de servidor (Espionagem/Auditoria) só aparece para a Revenda (admin)
                    if (ApiService.instance.currentRole == 'admin')
                      IconButton(
                        tooltip: 'Inspecionar Servidores',
                        icon: const Icon(Icons.dns_rounded, color: Colors.blueAccent),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CompanyHostsScreen(
                                empresaId: comp['id'],
                                empresaNome: comp['nome'] ?? 'Empresa',
                              ),
                            ),
                          );
                        },
                      ),
                    
                    const Spacer(), // Empurra os ícones para a esquerda e o botão para a direita (ou remove o spacer para deixar tudo na direita)
                    
                    ElevatedButton.icon(
                      icon: Icon(Icons.person_add, size: 18),
                      label: Text('CONVIDAR'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        elevation: 0,
                        side: BorderSide(color: Theme.of(context).colorScheme.primary),
                      ),
                      onPressed: () => _generateInviteDialog('client', comp['id'], comp['nome']),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUsersTab() {
    if (_users.isEmpty) {
      return Center(child: Text('Nenhum usuário foi convidado por você ainda.', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 16)));
    }

    // Agrupar usuários por empresa (Admins caem num grupo separado)
    final Map<String, List<dynamic>> groupedUsers = {};
    for (var u in _users) {
      final role = u['role'] ?? 'client';
      final isAdmin = role == 'admin' || role == 'super_admin';
      final empresaNome = u['empresa_nome'] ?? (isAdmin ? 'Administração do Sistema' : 'Sem Empresa Vinculada');
      
      if (!groupedUsers.containsKey(empresaNome)) {
        groupedUsers[empresaNome] = [];
      }
      groupedUsers[empresaNome]!.add(u);
    }

    final List<Widget> listItems = [];
    
    groupedUsers.forEach((empresaNome, users) {
      // Header da Empresa
      listItems.add(
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8, left: 4),
          child: Text(
            empresaNome.toUpperCase(),
            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.2),
          ),
        )
      );
      
      // Cards dos Usuários
      for (var u in users) {
        final role = u['role'] ?? 'client';
        final isAdmin = role == 'admin' || role == 'super_admin';
        final bool ativo = u['ativo'] ?? true;

        listItems.add(
          Card(
            color: ativo ? Theme.of(context).colorScheme.surface : Colors.redAccent.withOpacity(0.05),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: ativo ? Colors.transparent : Colors.redAccent.withOpacity(0.5))),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: !ativo ? Colors.redAccent : (isAdmin ? Theme.of(context).colorScheme.secondary.withOpacity(0.2) : Theme.of(context).colorScheme.primary.withOpacity(0.2)),
                child: Icon(
                  !ativo ? Icons.block : (isAdmin ? Icons.security : Icons.code),
                  color: !ativo ? Theme.of(context).colorScheme.primary : (isAdmin ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary),
                ),
              ),
              title: Text(u['usuario'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, color: ativo ? Theme.of(context).colorScheme.primary : Colors.redAccent, decoration: ativo ? null : TextDecoration.lineThrough)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAdmin ? 'Cargo: Gestor/Revenda' : 'Cargo: Desenvolvedor (DevOps)',
                    style: TextStyle(color: isAdmin ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.secondary),
                  ),
                  if (isAdmin && u['empresas_gerenciadas'] != null)
                    Text('Gerencia: ${u['empresas_gerenciadas']}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                  if (!ativo)
                    const Text('ACESSO REVOGADO', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ]
              ),
              trailing: IconButton(
                tooltip: ativo ? 'Desativar Usuário' : 'Reativar Usuário',
                icon: Icon(ativo ? Icons.pause_circle_outline : Icons.play_circle_outline, color: ativo ? Colors.orangeAccent : Colors.greenAccent),
                onPressed: () async {
                  setState(() => _isLoading = true);
                  try {
                    await ApiService.instance.toggleUserStatus(u['id'], !ativo);
                    await _loadData();
                  } catch (e) {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                    setState(() => _isLoading = false);
                  }
                }
              ),
            ),
          )
        );
      }
    });

    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
      children: listItems,
    );
  }
}
