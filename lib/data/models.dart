class Customer {
  const Customer({required this.name});
  final String name;
}

class Balance {
  const Balance({required this.amount, required this.currency});
  final double amount;
  final String currency;
}

class CardInfo {
  const CardInfo({
    required this.brand,
    required this.last4,
    required this.expiry,
  });
  final String brand;
  final String last4;
  final String expiry;
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.date,
    required this.amount,
  });
  final int id;
  final String title;
  final DateTime date;

  /// Negative = money out, positive = money in.
  final double amount;

  bool get isCredit => amount > 0;
}

class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });
  final Customer customer;
  final Balance balance;
  final CardInfo card;
  final List<ActivityItem> activity;
}