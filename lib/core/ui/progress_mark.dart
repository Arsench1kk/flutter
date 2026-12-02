import 'package:flutter/material.dart';

class ProgressMark extends StatelessWidget {
  const ProgressMark({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
