class AppTransaction {
  final int? id;
  final String? name; // Title/Payee
  final double amount;
  final String date;
  final int accountId;
  final int categoryId;
  final String? note;

  AppTransaction({
    this.id,
    this.name,
    required this.amount,
    required this.date,
    required this.accountId,
    required this.categoryId,
    this.note,
  });

  factory AppTransaction.fromMap(Map<String, dynamic> json) => AppTransaction(
        id: json['id'] as int?,
        name: json['name'] as String?,
        amount: (json['amount'] as num).toDouble(),
        date: json['date'] as String,
        accountId: json['account_id'] as int,
        categoryId: json['category_id'] as int,
        note: json['note'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'date': date,
        'account_id': accountId,
        'category_id': categoryId,
        'note': note,
      };

  AppTransaction copyWith({
    int? id,
    String? name,
    double? amount,
    String? date,
    int? accountId,
    int? categoryId,
    String? note,
  }) {
    return AppTransaction(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
    );
  }
}
