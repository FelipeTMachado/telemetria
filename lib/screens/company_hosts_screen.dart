import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'metrics_screen.dart';

class CompanyHostsScreen extends StatefulWidget {
  final String empresaId;
  final String empresaNome;

  const CompanyHostsScreen({super.key, required this.empresaId, required this.empresaNome});

  @override
  State<CompanyHostsScreen> createState() => _CompanyHostsScreenState();
}

class _CompanyHostsScreenState extends State<CompanyHostsScreen> {
  late Future<List<dynamic>> _hostsFuture;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    setState(() {
      _hostsFuture = ApiService.instance.adminGetHosts(widget.empresaId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Servidores: ${widget.empresaNome}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.secondary),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _hostsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)));
          }

          final hosts = snapshot.data ?? [];
          if (hosts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'Esta empresa ainda não possui nenhum servidor ativo enviando métricas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 16),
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
      ),
    );
  }

  Widget _buildHostCard(Map<String, dynamic> hostData, BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final String host = hostData['host_id'];
    final bool isOnline = hostData['status'] == 'online';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MetricsScreen(
              hostId: host,
              empresaId: widget.empresaId, // Passa o empresaId para usar a rota admin
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).colorScheme.surface),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                Icon(Icons.dns_rounded, size: 48, color: isOnline ? colors.primary : Theme.of(context).colorScheme.primary.withOpacity(0.24)),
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
                color: isOnline ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              isOnline ? 'Status: Online' : 'Status: Offline',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isOnline ? Theme.of(context).colorScheme.primary.withOpacity(0.6) : Colors.redAccent.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
