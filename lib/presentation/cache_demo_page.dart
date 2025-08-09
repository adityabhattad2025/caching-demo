import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../data/models/user_data.dart';
import 'bloc/cache_bloc.dart';
import 'bloc/cache_event.dart';
import 'bloc/cache_state.dart';

class CacheDemoPage extends StatefulWidget {
  const CacheDemoPage({super.key});

  @override
  State<CacheDemoPage> createState() => _CacheDemoPageState();
}

class _CacheDemoPageState extends State<CacheDemoPage> {
  late final CacheBloc _cacheBloc;
  final _keyController = TextEditingController();
  final _nameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _getKeyController = TextEditingController();
  Duration? _selectedExpiry;

  @override
  void initState() {
    super.initState();
    _cacheBloc = GetIt.instance<CacheBloc>();
    _cacheBloc.add(LoadCacheItems());
  }

  @override
  void dispose() {
    _keyController.dispose();
    _nameController.dispose();
    _lastnameController.dispose();
    _getKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LRU Cache Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocProvider(
        create: (context) => _cacheBloc,
        child: BlocBuilder<CacheBloc, CacheState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAddSection(context),
                  const SizedBox(height: 20),
                  _buildGetSection(context),
                  const SizedBox(height: 20),
                  _buildStatusSection(state),
                  const SizedBox(height: 20),
                  _buildCacheItemsList(state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAddSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add to Cache', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _keyController,
              decoration: const InputDecoration(
                labelText: 'Cache Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _lastnameController,
              decoration: const InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButton<Duration?>(
              value: _selectedExpiry,
              hint: const Text('Select Expiry'),
              items: [
                const DropdownMenuItem<Duration?>(
                  value: null,
                  child: Text('No Expiry'),
                ),
                const DropdownMenuItem<Duration?>(
                  value: Duration(seconds: 10),
                  child: Text('10 seconds'),
                ),
                const DropdownMenuItem<Duration?>(
                  value: Duration(seconds: 30),
                  child: Text('30 seconds'),
                ),
                const DropdownMenuItem<Duration?>(
                  value: Duration(minutes: 1),
                  child: Text('1 minute'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedExpiry = value;
                });
              },
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                if (_keyController.text.isNotEmpty &&
                    _nameController.text.isNotEmpty &&
                    _lastnameController.text.isNotEmpty) {
                  final userData = UserData(
                    name: _nameController.text,
                    lastname: _lastnameController.text,
                  );
                  
                  context.read<CacheBloc>().add(AddCacheItem(
                    key: _keyController.text,
                    userData: userData,
                    expiry: _selectedExpiry,
                  ));

                  _keyController.clear();
                  _nameController.clear();
                  _lastnameController.clear();
                  setState(() {
                    _selectedExpiry = null;
                  });
                }
              },
              child: const Text('Add to Cache'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGetSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Get from Cache', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _getKeyController,
                    decoration: const InputDecoration(
                      labelText: 'Cache Key',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_getKeyController.text.isNotEmpty) {
                      context.read<CacheBloc>().add(GetCacheItem(_getKeyController.text));
                    }
                  },
                  child: const Text('Get'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => context.read<CacheBloc>().add(LoadCacheItems()),
                  child: const Text('Refresh'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => context.read<CacheBloc>().add(ClearCache()),
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection(CacheState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cache Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (state is CacheLoaded) ...[
              Text('Cache Size: ${state.size} items'),
              if (state.message != null) ...[
                const SizedBox(height: 4),
                Text(state.message!, style: const TextStyle(color: Colors.blue)),
              ],
              if (state.lastRetrievedItem != null) ...[
                const SizedBox(height: 8),
                const Text('Last Retrieved:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${state.lastRetrievedItem!.name} ${state.lastRetrievedItem!.lastname}'),
              ],
            ] else if (state is CacheLoading) ...[
              const CircularProgressIndicator(),
            ] else if (state is CacheError) ...[
              Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCacheItemsList(CacheState state) {
    if (state is! CacheLoaded) return const SizedBox.shrink();

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cache Items (LRU Order)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (state.items.isEmpty)
                const Text('No items in cache')
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      final userData = UserData.fromJson(item.data);
                      final isExpired = item.isExpired;
                      
                      return Card(
                        color: isExpired ? Colors.red.shade100 : null,
                        child: ListTile(
                          title: Text(item.key),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${userData.name} ${userData.lastname}'),
                              Text('Accessed ${item.accessCount} times'),
                              if (item.expiresAt != null)
                                Text('Expires: ${DateTime.fromMillisecondsSinceEpoch(item.expiresAt!)}'),
                              if (isExpired)
                                const Text('EXPIRED', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              context.read<CacheBloc>().add(RemoveCacheItem(item.key));
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}