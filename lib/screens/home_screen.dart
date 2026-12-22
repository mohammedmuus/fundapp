import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../api/fund_api.dart';
import '../api/models.dart';
import '../util/format.dart';
import '../widgets/paged_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api, required this.onSignedOut});

  final ApiClient api;
  final VoidCallback onSignedOut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FundApi _fundApi = FundApi(widget.api);
  int _tab = 0;
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    await widget.api.logout();
    if (mounted) {
      widget.onSignedOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Funds' : 'My investments'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signingOut ? null : _signOut,
            icon: const Icon(Icons.logout, size: 20),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          PagedList<Fund>(
            load: _fundApi.funds,
            emptyText: 'No funds are open yet.',
            onSessionExpired: widget.onSignedOut,
            itemBuilder: (context, fund) => ListTile(
              dense: true,
              title: Text(fund.name),
              subtitle: Text(
                '${fund.code}, minimum ${formatTzs(fund.minInitialAmount)}',
              ),
            ),
          ),
          PagedList<Subscription>(
            load: _fundApi.subscriptions,
            emptyText: 'You have no investments yet.',
            onSessionExpired: widget.onSignedOut,
            itemBuilder: (context, item) => ListTile(
              dense: true,
              title: Text('${item.fundCode}  ${formatTzs(item.amount)}'),
              subtitle: Text('${item.status}, ${shortDate(item.createdAt)}'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            label: 'Funds',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            label: 'My investments',
          ),
        ],
      ),
    );
  }
}
