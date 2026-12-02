import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(const CounterApp());

class Counter extends ChangeNotifier {
  int _value = 0;
  int get value => _value;

  void increment() {
    _value++;
    notifyListeners();
  }
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => Counter(),
    child: const MaterialApp(home: CounterScreen()),
  );
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key, this.second = false});

  final bool second;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value;
    return Scaffold(
      appBar: AppBar(title: Text(second ? 'Second screen' : 'Counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: $count'),
            FilledButton(
              onPressed: () => context.read<Counter>().increment(),
              child: const Text('Add one'),
            ),
            if (!second)
              TextButton(
                onPressed: () async {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const CounterScreen(second: true),
                    ),
                  );
                },
                child: const Text('Open second screen'),
              ),
          ],
        ),
      ),
    );
  }
}
