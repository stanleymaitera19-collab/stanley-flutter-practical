import 'package:flutter/foundation.dart';

/// Debug switches used to demo the error states.
class DebugFlags extends ChangeNotifier {
  bool _failDashboard = false;
  bool _failLiveness = false;

  bool get failDashboard => _failDashboard;
  bool get failLiveness => _failLiveness;

  set failDashboard(bool value) {
    _failDashboard = value;
    notifyListeners();
  }

  set failLiveness(bool value) {
    _failLiveness = value;
    notifyListeners();
  }
}