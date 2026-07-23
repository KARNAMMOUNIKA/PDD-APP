import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MedSecureApp());
}

class MedSecureApp extends StatefulWidget {
  const MedSecureApp({super.key});

  @override
  State<MedSecureApp> createState() => _MedSecureAppState();
}

class _MedSecureAppState extends State<MedSecureApp> {
  late final AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
  }

  @override
  Widget build(BuildContext context) {
    return AuthProviderScope(
      authProvider: _authProvider,
      child: MaterialApp.router(
        title: 'MedSecure',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router(_authProvider),
      ),
    );
  }
}
