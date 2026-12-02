import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_message.dart';
import '../../core/ui/progress_mark.dart';
import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'shelf_entry.dart';
import 'shelf_state.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({required this.onBrowse, super.key});

  final VoidCallback onBrowse;

  Future<void> _edit(BuildContext context, ShelfEntry item) async {
    try {
      final fresh = await context.read<ShelfState>().open(item.id);
      if (fresh == null || !context.mounted) return;
      final saved = await Navigator.pushNamed<ShelfEntry>(
        context,
        RouteNames.shelfForm,
        arguments: fresh,
      );
      if (saved == null || !context.mounted) return;
      _message(context, 'Updated “${saved.title}”.');
    } on ApiException catch (error) {
      if (context.mounted) _message(context, apiMessage(error));
    }
  }

  Future<void> _delete(BuildContext context, ShelfEntry item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Remove from shelf?'),
        content: Text('Remove “${item.title}” and its reading notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<ShelfState>().delete(item.id);
    } on ApiException catch (error) {
      if (context.mounted) _message(context, apiMessage(error));
    }
  }

  void _message(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    return ResourceView(
      loading: state.loading,
      error: state.error,
      empty: state.items.isEmpty,
      onRetry: state.load,
      emptyText: 'Your shelf is empty. Add your first book from the catalogue.',
      emptyActionText: 'Browse catalogue',
      onEmptyAction: onBrowse,
      data: RefreshIndicator(
        onRefresh: state.load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
          itemCount: state.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) =>
              _row(context, state.items[index], state.busy),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ShelfEntry item, bool busy) => Card(
    elevation: 0,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: ListTile(
      onTap: busy ? null : () => _edit(context, item),
      leading: Icon(
        item.finished ? Icons.check_circle_outline : Icons.bookmark_outline,
      ),
      title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${item.status} · ${item.pagesRead} pages'),
      trailing: busy
          ? const ProgressMark()
          : PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'edit') {
                  _edit(context, item);
                } else {
                  _delete(context, item);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit entry')),
                PopupMenuItem(value: 'delete', child: Text('Remove entry')),
              ],
            ),
    ),
  );
}
