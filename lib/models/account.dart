class Account {
  final int? id;
  final String name;
  final double balance;
  final String? color;

  Account({this.id, required this.name, required this.balance, this.color});

  factory Account.fromMap(Map<String, dynamic> json) => Account(
        id: json['id'] as int?,
        name: json['name'] as String,
        balance: (json['balance'] as num).toDouble(),
        color: json['color'] as String?,
      );
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'balance': balance,
        'color': color,
      };
}
