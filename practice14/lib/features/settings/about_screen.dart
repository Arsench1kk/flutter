import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    final override = kDebugMode
        ? context.select((SettingsModel model) => model.developerHost)
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          FutureBuilder<PackageInfo>(
            future: _packageInfo,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const ListTile(title: Text('Version unavailable'));
              }
              final info = snapshot.data;
              return ListTile(
                title: Text(
                  info == null
                      ? 'Reading version…'
                      : 'Version ${info.version} (${info.buildNumber})',
                ),
              );
            },
          ),
          const ListTile(title: Text('Build mode'), subtitle: Text(mode)),
          const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
          const ListTile(title: Text('API host'), subtitle: Text(Env.host)),
          if (override != null && override != Env.host)
            ListTile(
              title: const Text('Active API host'),
              subtitle: Text(override),
            ),
          if (Env.useFakes)
            const ListTile(
              title: Text('Data source'),
              subtitle: Text('Offline demo'),
            ),
          ListTile(
            title: const Text('Open source licences'),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Users'),
          ),
        ],
      ),
    );
  }
}
