import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'config/env.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

class FundApp extends StatelessWidget {
  const FundApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'FundApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B7F4B),
        useMaterial3: true,
      ),
      home: AuthGate(api: api),
    );
    if (Env.isProduction) {
      return app;
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Banner(
        message: Env.name.toUpperCase(),
        location: BannerLocation.topEnd,
        child: app,
      ),
    );
  }
}

/// Shows sign in or the home screen, depending on whether tokens are stored.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.api});

  final ApiClient api;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _signedIn;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    final signedIn = await widget.api.hasSession();
    if (mounted) {
      setState(() => _signedIn = signedIn);
    }
  }

  void _setSignedIn(bool value) {
    setState(() => _signedIn = value);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_signedIn) {
      null => const Scaffold(body: Center(child: CircularProgressIndicator())),
      true => HomeScreen(
        api: widget.api,
        onSignedOut: () => _setSignedIn(false),
      ),
      false => LoginScreen(
        api: widget.api,
        onSignedIn: () => _setSignedIn(true),
      ),
    };
  }
}
