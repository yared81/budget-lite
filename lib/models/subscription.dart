class Subscription {
  final int? id;
  final String name;
  final double amount;
  final String interval;

  Subscription({this.id, required this.name, required this.amount, required this.interval});

  factory Subscription.fromMap(Map<String, dynamic> json) => Subscription(
    id: json['id'] as int?,
    name: json['name'] as String,
    amount: (json['amount'] as num).toDouble(),
    interval: json['interval'] as String,
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'amount': amount,
    'interval': interval,
  };
}
