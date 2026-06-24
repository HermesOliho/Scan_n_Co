import 'package:flutter/material.dart';
import '../models/scan_history.dart';
import '../utils/date_formatter.dart';

class HistoryTile extends StatelessWidget {
  final ScanHistory entry;
  final VoidCallback onDelete;

  const HistoryTile({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  IconData _getIcon() {
    switch (entry.type) {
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

  Color _getColor(ThemeData theme) {
    switch (entry.type) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColor(theme);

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
        child: Icon(Icons.delete, color: theme.colorScheme.onError),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getIcon(), color: color),
          ),
          title: Text(
            entry.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.type,
                  style: TextStyle(fontSize: 12, color: color),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormatter.format(entry.createdAt),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
