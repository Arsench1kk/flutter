import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

class DeveloperApiHostTile extends StatelessWidget {
  const DeveloperApiHostTile({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<SettingsModel>();
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(model.developerHost ?? Env.host),
      onTap: () async {
        final host = await showDialog<String>(
          context: context,
          builder: (_) => _HostDialog(initial: model.developerHost ?? ''),
        );
        if (host == null || !context.mounted) return;
        try {
          await model.setDeveloperHost(host.isEmpty ? null : host);
        } on PlatformException {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save the API host.')),
          );
        }
      },
    );
  }
}

class _HostDialog extends StatefulWidget {
  const _HostDialog({required this.initial});

  final String initial;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  final _form = GlobalKey<FormState>();
  late final _host = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  String? _validate(String? input) {
    final host = input?.trim() ?? '';
    if (host.isEmpty) return null;
    if (!RegExp(
      r'^[a-z0-9.-]+(?::[0-9]{1,5})?$',
      caseSensitive: false,
    ).hasMatch(host)) {
      return 'Enter a hostname with an optional port, without https://.';
    }
    final uri = Uri.tryParse('https://$host');
    if (uri == null || uri.host.isEmpty || uri.port < 1 || uri.port > 65535) {
      return 'Enter a valid host and port.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Developer: API host'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _host,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          labelText: 'HTTPS host',
          helperText: 'Leave empty to use the build default.',
        ),
        validator: _validate,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState?.validate() ?? false) {
            Navigator.pop(context, _host.text.trim().toLowerCase());
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
