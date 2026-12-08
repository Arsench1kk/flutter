import 'package:flutter/foundation.dart';

abstract class FeatureState extends ChangeNotifier {
  bool _disposed = false;

  void changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
