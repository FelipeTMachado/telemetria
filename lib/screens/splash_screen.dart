import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'admin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Prepara o controlador de tempo da animação
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    
    // Animação de expansão (efeito de "pulo")
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack)
    );
    
    // Animação de surgimento gradual
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn)
    );

    // Dá o "play" na animação
    _controller.forward();

    // Ao mesmo tempo que a animação roda, nós verificamos a inteligência de rotas (Tokens)
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Garante que o usuário assista a logo elegante por pelo menos 2,5 segundos
    await Future.delayed(const Duration(milliseconds: 2500));
    
    if (!mounted) return;

    // Redireciona de forma suave baseada no estado interno
    if (ApiService.instance.isAuthenticated) {
      final role = ApiService.instance.currentRole;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (_, __, ___) => (role == 'admin' || role == 'super_admin') 
              ? const AdminScreen() 
              : const DashboardScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.hub_rounded, 
                  size: 140, 
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(height: 24),
                Text(
                  'Telemetria SaaS',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: 3.0,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
