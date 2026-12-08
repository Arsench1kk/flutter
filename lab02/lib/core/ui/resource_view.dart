import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'api_message.dart';

class ResourceView extends StatelessWidget {
  const ResourceView({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.onRetry,
    required this.emptyText,
    required this.emptyActionText,
    required this.onEmptyAction,
    required this.data,
  });

  final bool loading;
  final ApiException? error;
  final bool empty;
  final VoidCallback onRetry;
  final String emptyText;
  final String emptyActionText;
  final VoidCallback onEmptyAction;
  final Widget data;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    if (loading) return const Center(child: CircularProgressIndicator());
    if (failure == null && !empty) return data;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failure == null
                  ? Icons.auto_stories_outlined
                  : failure is NoConnectionException
                  ? Icons.cloud_off_outlined
                  : Icons.error_outline,
              size: 38,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              failure == null ? emptyText : apiMessage(failure),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: failure == null ? onEmptyAction : onRetry,
              child: Text(failure == null ? emptyActionText : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
