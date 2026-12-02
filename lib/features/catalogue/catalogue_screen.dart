import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/progress_mark.dart';
import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'book_tile.dart';
import 'catalogue_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _searchFor(String query) async {
    if (query.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    await context.read<CatalogueState>().load(query);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: _searchField(state),
        ),
        if (state.stale && state.error == null)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text('Offline · Showing your last saved results.'),
          ),
        Expanded(
          child: ResourceView(
            loading: state.loading,
            error: state.error,
            empty: state.books.isEmpty,
            onRetry: () => state.load(),
            emptyText:
                'No books matched “${state.query}”. Try a title or author.',
            emptyActionText: 'Search Tolkien',
            onEmptyAction: () {
              _search.clear();
              _searchFor('Tolkien');
            },
            data: _results(state),
          ),
        ),
      ],
    );
  }

  Widget _searchField(CatalogueState state) => TextField(
    controller: _search,
    enabled: !state.loading,
    textInputAction: TextInputAction.search,
    onSubmitted: _searchFor,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    decoration: InputDecoration(
      labelText: 'Search books or authors',
      hintText: state.query,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: 4),
        child: IconButton(
          tooltip: 'Search',
          onPressed: state.loading ? null : () => _searchFor(_search.text),
          icon: state.loading
              ? const ProgressMark()
              : const Icon(Icons.arrow_forward),
        ),
      ),
    ),
  );

  Widget _results(CatalogueState state) => LayoutBuilder(
    builder: (context, constraints) {
      final books = state.books;
      Widget tile(BuildContext context, int index) => BookTile(
        book: books[index],
        onTap: () => Navigator.pushNamed<void>(
          context,
          RouteNames.catalogueDetail,
          arguments: books[index],
        ),
      );
      const padding = EdgeInsets.fromLTRB(18, 0, 18, 20);
      return RefreshIndicator(
        onRefresh: () => state.load(),
        child: constraints.maxWidth >= 600
            ? GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3.05,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: books.length,
                itemBuilder: tile,
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding,
                itemCount: books.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: tile,
              ),
      );
    },
  );
}
