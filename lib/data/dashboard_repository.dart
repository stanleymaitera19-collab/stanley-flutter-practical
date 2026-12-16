import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../debug_flags.dart';
import 'models.dart';

class DashboardException implements Exception {
  const DashboardException(this.message);
  final String message;
}

abstract class DashboardRepository {
  Future<DashboardData> load();
}

/// Reads bundled JSON after a simulated delay. No network involved.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository(this._flags);

  final DebugFlags _flags;

  @override
  Future<DashboardData> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));

    if (_flags.failDashboard) {
      throw const DashboardException(
        'We could not load your account. Please try again.',
      );
    }

    final raw = await rootBundle.loadString('assets/data/dashboard.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final customer = json['customer'] as Map<String, dynamic>;
    final balance = json['balance'] as Map<String, dynamic>;
    final card = json['card'] as Map<String, dynamic>;

    return DashboardData(
      customer: Customer(name: customer['name'] as String),
      balance: Balance(
        amount: (balance['amount'] as num).toDouble(),
        currency: balance['currency'] as String,
      ),
      card: CardInfo(
        brand: card['brand'] as String,
        last4: card['last4'] as String,
        expiry: card['expiry'] as String,
      ),
      activity: _generateActivity(),
    );
  }

  /// 1,000 items, seeded so they are identical on every run.
  List<ActivityItem> _generateActivity() {
    final rnd = Random(42);
    const spends = [
      'Supermarket',
      'Airtime top-up',
      'Electricity tokens',
      'Streaming subscription',
      'Ride',
      'Fast food',
      'Online order',
      'Pharmacy',
    ];
    const credits = ['Salary', 'Transfer received', 'Refund', 'Top up'];
    final start = DateTime(2026, 12, 15, 18);

    return List.generate(1000, (i) {
      final isCredit = rnd.nextInt(5) == 0;
      final title = isCredit
          ? credits[rnd.nextInt(credits.length)]
          : spends[rnd.nextInt(spends.length)];
      final cents = 200 + rnd.nextInt(15000);
      final amount = (isCredit ? 1 : -1) * cents / 100;
      final date = start.subtract(Duration(hours: i * 7 + rnd.nextInt(6)));
      return ActivityItem(id: i, title: title, date: date, amount: amount);
    });
  }
}