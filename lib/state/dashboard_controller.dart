import 'package:flutter/foundation.dart';

import '../data/dashboard_repository.dart';
import '../data/models.dart';

enum DashboardStatus { loading, success, error }

/// Holds what the dashboard screen needs: the status, the data,
/// any error message, and whether the balance is hidden.
class DashboardController extends ChangeNotifier {
  DashboardController(this._repository);

  final DashboardRepository _repository;

  DashboardStatus _status = DashboardStatus.loading;
  DashboardData? _data;
  String? _error;
  bool _balanceHidden = false;

  DashboardStatus get status => _status;
  DashboardData? get data => _data;
  String? get error => _error;
  bool get balanceHidden => _balanceHidden;

  Future<void> load() async {
    _status = DashboardStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _data = await _repository.load();
      _status = DashboardStatus.success;
    } on DashboardException catch (e) {
      _error = e.message;
      _status = DashboardStatus.error;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      _status = DashboardStatus.error;
    }
    notifyListeners();
  }

  void toggleBalanceHidden() {
    _balanceHidden = !_balanceHidden;
    notifyListeners();
  }
}