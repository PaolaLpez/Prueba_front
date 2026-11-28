import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/constants/api_constants.dart';
import 'core/constants/app_theme.dart';
import 'data/services/storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/history_provider.dart';
import 'providers/payment_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar URL guardada del backend o usar por defecto Render (https://prueba-3-faos.onrender.com)
  try {
    final savedUrl = await StorageService().getServerUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      ApiConstants.setCustomBaseUrl(savedUrl);
    }
  } catch (_) {}

  final authProvider = AuthProvider();
  await authProvider.initSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: const GestoPagoApp(),
    ),
  );
}

class GestoPagoApp extends StatelessWidget {
  const GestoPagoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Listener(
      // Reinicia el temporizador de inactividad de sesión (5 minutos) con cualquier interacción del usuario
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => context.read<AuthProvider>().resetInactivityTimer(),
      onPointerMove: (_) => context.read<AuthProvider>().resetInactivityTimer(),
      onPointerUp: (_) => context.read<AuthProvider>().resetInactivityTimer(),
      child: MaterialApp(
        navigatorKey: AuthProvider.navigatorKey,
        title: 'GestoPago Portal de Pagos y Servicios',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('es', ''),
          Locale('en', ''),
        ],
        locale: const Locale('es', 'MX'),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isAuthenticated) {
              return const HomeScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
