import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';
import '../../core/ui/progress_mark.dart';
import '../../core/ui/route_names.dart';
import '../shelf/shelf_entry.dart';
import '../shelf/shelf_state.dart';
import 'book.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({required this.book, super.key});

  final Book book;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.https(Env.host, book.key);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // The platform could not handle this link.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Open Library.')),
      );
    }
  }

  Future<void> _add(BuildContext context) async {
    final now = DateTime.now();
    final entry = ShelfEntry(
      id: '',
      workKey: book.key,
      title: book.title,
      status: ShelfEntry.statuses.first,
      pagesRead: 0,
      targetDate: DateTime(now.year, now.month, now.day + 7),
      review: '',
    );
    final saved = await Navigator.pushNamed<ShelfEntry>(
      context,
      RouteNames.shelfForm,
      arguments: entry,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved “${saved.title}” to your shelf.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.select<ShelfState, bool>((state) => state.busy);
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: 72,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 18),
          Text(book.title, style: theme.textTheme.headlineMedium),
          Text(book.author ?? 'Unknown author'),
          if (book.year case final year?) Text('First published $year'),
          if (book.edition case final edition?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.book_outlined),
              title: Text(edition.title),
              subtitle: Text('Edition · ${edition.key.split('/').last}'),
            ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: busy ? null : () => _add(context),
            icon: busy ? const ProgressMark() : const Icon(Icons.add),
            label: const Text('Add to my collection'),
          ),
          TextButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open in Open Library'),
          ),
        ],
      ),
    );
  }
}
