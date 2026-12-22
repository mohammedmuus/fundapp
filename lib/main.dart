import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'api/token_store.dart';
import 'app.dart';
import 'config/env.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient(baseUrl: Env.apiBaseUrl, tokens: SecureTokenStore());
  runApp(FundApp(api: api));
}
