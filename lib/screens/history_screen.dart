import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_history_provider.dart';
import '../utils/date_formatter.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanHistoryProvider>().loadHistory();
    });
  }

  void _showDeleteAllDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tout supprimer'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer tout l\'historique ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              context.read<ScanHistoryProvider>().clearAll();
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Tout supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        actions: [
          Consumer<ScanHistoryProvider>(
            builder: (context, provider, _) {
              if (provider.allHistory.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_sweep),
                onPressed: _showDeleteAllDialog,
                tooltip: 'Tout supprimer',
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(),
          Expanded(
            child: Consumer<ScanHistoryProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.history.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 80,
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.filter == 'Tous'
                              ? 'Aucun historique'
                              : 'Aucun ${provider.filter.toLowerCase()}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: provider.history.length,
                  itemBuilder: (context, index) {
                    final entry = provider.history[index];
                    return Dismissible(
                      key: Key(entry.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: Icon(
                          Icons.delete,
                          color: theme.colorScheme.onError,
                        ),
                      ),
                      onDismissed: (_) {
                        provider.removeEntry(entry.id);
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _getTypeColor(entry.type, theme)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getTypeIcon(entry.type),
                              color: _getTypeColor(entry.type, theme),
                            ),
                          ),
                          title: Text(
                            entry.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTypeColor(entry.type, theme)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  entry.type,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getTypeColor(entry.type, theme),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormatter.format(entry.createdAt),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          isThreeLine: false,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'QR Code':
        return Icons.qr_code;
      case 'Code-barres':
        return Icons.upcoming;
      case 'Généré':
        return Icons.qr_code_rounded;
      default:
        return Icons.history;
    }
  }

  Color _getTypeColor(String type, ThemeData theme) {
    switch (type) {
      case 'QR Code':
        return theme.colorScheme.primary;
      case 'Code-barres':
        return theme.colorScheme.secondary;
      case 'Généré':
        return theme.colorScheme.tertiary;
      default:
        return theme.colorScheme.surface;
    }
  }
}

class _FilterBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ScanHistoryProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'Tous',
                label: Text('Tous'),
                icon: Icon(Icons.all_inclusive),
              ),
              ButtonSegment(
                value: 'QR Code',
                label: Text('Scans'),
                icon: Icon(Icons.qr_code_scanner),
              ),
              ButtonSegment(
                value: 'Généré',
                label: Text('Générations'),
                icon: Icon(Icons.qr_code),
              ),
            ],
            selected: {provider.filter},
            onSelectionChanged: (selected) {
              provider.setFilter(selected.first);
            },
          ),
        );
      },
    );
  }
}
