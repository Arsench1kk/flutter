import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import '../users/users_model.dart';
import '../users/widgets/city_filter_field.dart';
import 'about_screen.dart';
import 'settings_model.dart';
import 'widgets/developer_api_host_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    final auth = context.read<AuthModel>();
    setState(() => _signingOut = true);
    try {
      await auth.logout();
    } on PlatformException {
      if (mounted) _showMessage('Could not remove your saved session.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _saveSetting(Future<void> write) async {
    try {
      await write;
    } on PlatformException {
      if (mounted) _showMessage('Could not save this setting on the device.');
    }
  }

  void _showMessage(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = context.watch<UsersModel>().cities;
    final currentCity = settings.city;
    if (currentCity != null && !cities.contains(currentCity)) {
      cities.add(currentCity);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) => _saveSetting(settings.setDark(value)),
          ),
          CityFilterField(
            cities: cities,
            selectedCity: currentCity,
            onChanged: (value) => _saveSetting(settings.setCity(value)),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Profile'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          if (kDebugMode) const DeveloperApiHostTile(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            enabled: !_signingOut,
            onTap: _signingOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
