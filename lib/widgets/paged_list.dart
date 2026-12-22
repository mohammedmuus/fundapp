import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../api/models.dart';

/// A vertical list that loads 20 at a time, with Load more and Try again.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyText,
    required this.onSessionExpired,
  });

  final Future<ResultPage<T>> Function(int page) load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;
  final VoidCallback onSessionExpired;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final List<T> _items = [];
  int _page = 0;
  bool _hasNext = true;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_fetch());
  }

  void _loadMore() {
    if (_loading || !_hasNext) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    unawaited(_fetch());
  }

  Future<void> _fetch() async {
    try {
      final result = await widget.load(_page + 1);
      if (!mounted) {
        return;
      }
      setState(() {
        _page += 1;
        _items.addAll(result.items);
        _hasNext = result.hasNext;
        _loading = false;
      });
    } on SessionExpired {
      if (mounted) {
        widget.onSessionExpired();
      }
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'Could not load. Check your connection.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading && _error == null && _items.isEmpty) {
      return Center(child: Text(widget.emptyText));
    }
    return ListView.builder(
      itemCount: _items.length + 1,
      itemBuilder: (context, index) {
        if (index < _items.length) {
          return widget.itemBuilder(context, _items[index]);
        }
        return _footer();
      },
    );
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(_error!),
            const SizedBox(height: 8),
            TextButton(onPressed: _loadMore, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_hasNext) {
      return Center(
        child: TextButton(onPressed: _loadMore, child: const Text('Load more')),
      );
    }
    return const SizedBox(height: 16);
  }
}
