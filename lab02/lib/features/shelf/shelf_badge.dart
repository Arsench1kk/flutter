import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shelf_state.dart';

class ShelfBadge extends StatelessWidget {
  const ShelfBadge({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // Rebuild the badge only when the number of shelf entries changes.
    final count = context.select<ShelfState, int>(
      (state) => state.items.length,
    );
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.bookmark : Icons.bookmark_outline),
    );
  }
}
