import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config.dart';
import 'services/api_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  // PADRAO DE INICIALIZACAO ASSINCRONA ANTES DO CARREGAMENTO DA INTERFACE (SPLASH/INIT PHASE)
  WidgetsFlutterBinding.ensureInitialized();
  
  // INICIALIZA O BANCO DE DADOS NOSQL OFFLINE (HIVE)
  await Hive.initFlutter();
  await Hive.openBox('telemetry_cache');

  // CARREGA CONFIGURAÇÕES DO USUÁRIO (URL DA API)
  final prefs = await SharedPreferences.getInstance();
  final savedUrl = prefs.getString('api_base_url');
  if (savedUrl != null && savedUrl.isNotEmpty) {
    AppConfig.baseUrl = savedUrl;
  }

  // CARREGA PREFERÊNCIA DO MODO ESCURO
  final isDark = prefs.getBool('is_dark') ?? false;
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  await ApiService.instance.init();
  
  runApp(const TelemetriaApp());
}

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

/// APLICACAO PRINCIPAL COM DESIGN SYSTEM CENTRALIZADO
class TelemetriaApp extends StatelessWidget {
  const TelemetriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Telemetria',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F6F4), // FUNDO CLARO PASTEL
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF344D41), // VERDE PROFUNDO DA IMAGEM
              secondary: Color(0xFF5A7264), // VERDE SECUNDARIO
              surface: Color(0xFFFFFFFF), // SUPERFICIE DOS CARDS (BRANCO)
              error: Color(0xFFFF4B4B),
              onPrimary: Colors.white,
              onSurface: Color(0xFF344D41),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF4F6F4),
              foregroundColor: Color(0xFF344D41),
              elevation: 0,
              systemOverlayStyle: SystemUiOverlayStyle.dark,
            ),
            textTheme: GoogleFonts.outfitTextTheme(
              ThemeData.light().textTheme,
            ).apply(
              bodyColor: const Color(0xFF344D41),
              displayColor: const Color(0xFF344D41),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF16201A), // FUNDO ESCURO ESVERDEADO
            colorScheme: const ColorScheme.dark(
              primary: Colors.white, // TEXTOS E BOTÕES BRANCOS NO MODO ESCURO
              secondary: Colors.white70, // TEXTOS SECUNDÁRIOS
              surface: Color(0xFF1E2B24), // SUPERFICIE DOS CARDS
              error: Color(0xFFFF6B6B),
              onPrimary: Colors.black, // TEXTO DO BOTÃO PRETO
              onSurface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF16201A),
              foregroundColor: Colors.white, // TÍTULOS BRANCOS
              elevation: 0,
              systemOverlayStyle: SystemUiOverlayStyle.light,
            ),
            textTheme: GoogleFonts.outfitTextTheme(
              ThemeData.dark().textTheme,
            ).apply(
              bodyColor: Colors.white,
              displayColor: Colors.white,
            ),
          ),
          // ROTEAMENTO DELEGADO PARA A SPLASHSCREEN
          home: const SplashScreen(),
        );
      },
    );
  }
}
