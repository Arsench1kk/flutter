import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({required this.package, super.key});

  final PackageInfo package;

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    final version = '${package.version} (${package.buildNumber})';
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.auto_stories_rounded, size: 52),
          const SizedBox(height: 12),
          Text(
            'Reading Shelf',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          ListTile(title: const Text('Version'), subtitle: Text(version)),
          const ListTile(title: Text('Build mode'), subtitle: Text(mode)),
          const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
          const ListTile(
            title: Text('Catalogue host'),
            subtitle: Text(Env.host),
          ),
          ListTile(
            title: const Text('Shelf server'),
            subtitle: Text(
              Env.useFakes
                  ? 'Offline demo'
                  : Env.shelfOrigin?.host ?? 'Needs configuration',
            ),
          ),
          ListTile(
            title: const Text('Open-source licences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Reading Shelf',
              applicationVersion: version,
            ),
          ),
        ],
      ),
    );
  }
}
