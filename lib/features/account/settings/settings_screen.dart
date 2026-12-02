import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/api_message.dart';
import '../../../core/ui/progress_mark.dart';
import '../../../core/ui/route_names.dart';
import '../auth/auth_state.dart';
import 'settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _picking = false;
  static const _queries = ['Tolkien', 'Austen', 'Ursula K. Le Guin'];

  Future<void> _photo() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      switch (status) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
        case PermissionStatus.provisional:
          final photo = await ImagePicker().pickImage(
            source: ImageSource.camera,
          );
          if (mounted && photo != null) {
            await context.read<SettingsState>().setPhoto(photo.path);
          }
        case PermissionStatus.permanentlyDenied:
          await _cameraSettings();
        case PermissionStatus.restricted:
          _message('This device restricts access to the camera.');
        case PermissionStatus.denied:
          _message('Camera permission was denied. You can try again.');
      }
    } on PlatformException {
      if (mounted) _message('The camera could not be opened on this device.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _cameraSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Allow camera access'),
        content: const Text(
          'You can enable camera access in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true && !await openAppSettings() && mounted) {
      _message('Could not open device settings.');
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    final auth = context.watch<AuthState>();
    final photo = settings.photo;
    final busy = _picking || settings.saving;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            foregroundImage: photo == null ? null : FileImage(photo),
            child: const Icon(Icons.person_outline, size: 38),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: busy ? null : _photo,
            icon: busy
                ? const ProgressMark()
                : const Icon(Icons.camera_alt_outlined),
            label: const Text('Take profile photo'),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Dark mode'),
          value: settings.dark,
          onChanged: busy ? null : settings.setDark,
        ),
        _query(settings, busy),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed<void>(context, RouteNames.about),
        ),
        if ((auth.error ?? settings.error) case final error?)
          Text(
            apiMessage(error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        OutlinedButton(
          onPressed: auth.loading || busy ? null : auth.signOut,
          child: auth.loading ? const ProgressMark() : const Text('Sign out'),
        ),
      ],
    );
  }

  Widget _query(SettingsState settings, bool busy) =>
      DropdownButtonFormField<String>(
        initialValue: settings.defaultQuery,
        decoration: const InputDecoration(
          labelText: 'Default catalogue search',
        ),
        items: [
          for (final query in _queries)
            DropdownMenuItem(value: query, child: Text(query)),
        ],
        onChanged: busy
            ? null
            : (value) {
                if (value != null) settings.setDefaultQuery(value);
              },
      );
}
