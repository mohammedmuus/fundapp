import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'api/token_store.dart';
import 'app.dart';
import 'config/env.dart';

/// True in release builds. Android blocks plain http only for its own network
/// code; Dart's HTTP client does not follow that rule, so the app checks it here.
const bool isReleaseBuild = bool.fromEnvironment('dart.vm.product');

void main() {
  final secure = Env.apiBaseUrl.startsWith('https://');
  if ((isReleaseBuild || Env.isProduction) && !secure) {
    throw StateError('Release builds must use an https API address.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient(baseUrl: Env.apiBaseUrl, tokens: SecureTokenStore());
  runApp(FundApp(api: api));
}
