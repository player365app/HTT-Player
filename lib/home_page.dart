import 'package:flutter/material.dart';
import 'xtream_api.dart';
import 'player_page.dart';

class HomePage extends StatelessWidget {
  final XtreamApi api;
  const HomePage({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Player'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Live TV'),
              Tab(text: 'Movies'),
              Tab(text: 'Series'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ListTab(loader: api.liveStreams, kind: 'live', api: api),
            _ListTab(loader: api.movies, kind: 'movie', api: api),
            _ListTab(loader: api.series, kind: 'series', api: api),
          ],
        ),
      ),
    );
  }
}

class _ListTab extends StatefulWidget {
  final Future<List<dynamic>> Function() loader;
  final String kind;
  final XtreamApi api;
  const _ListTab(
      {required this.loader, required this.kind, required this.api});

  @override
  State<_ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<_ListTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<dynamic>> _future;
  String _search = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  void _open(dynamic item) {
    if (widget.kind == 'series') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Series episodes agle version mein aayenge')),
      );
      return;
    }
    final String url;
    if (widget.kind == 'live') {
      url = widget.api.liveUrl(item['stream_id']);
    } else {
      url = widget.api
          .movieUrl(item['stream_id'], (item['container_extension'] ?? 'mp4').toString());
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PlayerPage(url: url, title: (item['name'] ?? '').toString()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<dynamic>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              final items = (snap.data ?? [])
                  .where((e) => (e['name'] ?? '')
                      .toString()
                      .toLowerCase()
                      .contains(_search))
                  .toList();
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  return ListTile(
                    title: Text((item['name'] ?? '').toString(),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => _open(item),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
