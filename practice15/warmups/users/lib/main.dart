import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'users_model.dart';

void main() => runApp(const UsersApp());

class UsersApp extends StatelessWidget {
  const UsersApp({super.key});

  @override
  Widget build(BuildContext context) => Provider(
    create: (_) => FakeUserRepository(),
    child: ChangeNotifierProvider(
      create: (context) {
        final model = UsersModel(context.read<FakeUserRepository>());
        unawaited(model.load());
        return model;
      },
      child: const MaterialApp(home: UsersScreen()),
    ),
  );
}

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final busy = model.state == UsersState.loading;
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Wrap(
            children: [
              TextButton(
                onPressed: busy ? null : () => _load(context, Result.error),
                child: const Text('Simulate failure'),
              ),
              TextButton(
                onPressed: busy ? null : () => _load(context, Result.empty),
                child: const Text('Simulate empty'),
              ),
            ],
          ),
          Expanded(
            child: switch (model.state) {
              UsersState.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              UsersState.error => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load users'),
                    FilledButton(
                      onPressed: context.read<UsersModel>().load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              UsersState.empty => const Center(child: Text('No users')),
              UsersState.data => ListView(
                children: [
                  for (final user in model.users) ListTile(title: Text(user)),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }

  Future<void> _load(BuildContext context, Result result) {
    context.read<FakeUserRepository>().next = result;
    return context.read<UsersModel>().load();
  }
}
