import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/rep_providers.dart';

class RepRetailerListScreen extends ConsumerWidget {
  const RepRetailerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final retailersAsync = ref.watch(filteredRetailersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Retailers'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) =>
                  ref.read(retailerSearchProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Search retailers...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: retailersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (retailers) {
          if (retailers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_outlined, size: 64,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No retailers assigned',
                      style: theme.textTheme.titleMedium),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: retailers.length,
            itemBuilder: (ctx, i) {
              final data = retailers[i].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      (data['shopName'] ?? 'S')
                          .toString()
                          .substring(0, 1)
                          .toUpperCase(),
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ),
                  title: Text(data['shopName'] ?? '',
                      style: theme.textTheme.titleSmall),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['ownerName'] ?? ''),
                      Text(data['area'] ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      context.push('/rep/order/${retailers[i].id}');
                    },
                    child: const Text('Order'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
