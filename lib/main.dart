import 'package:material_ui/material_ui.dart';

import 'config/env.dart';

void main() {
  runApp(const FundApp());
}

class FundApp extends StatelessWidget {
  const FundApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'FundApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B7F4B),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FundApp')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Environment: ${Env.name}'),
            SizedBox(height: 8),
            Text('API: ${Env.apiBaseUrl}'),
          ],
        ),
      ),
    );
  }
}
