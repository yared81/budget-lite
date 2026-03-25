class Budget {
  final int? id;
  final String name;
  final double amount;
  final int? categoryId;
  final String? color;
  final String? startDate;
  final String? endDate;

  Budget({
    this.id,
    required this.name,
    required this.amount,
    this.categoryId,
    this.color,
    this.startDate,
    this.endDate,
  });

  factory Budget.fromMap(Map<String, dynamic> json) => Budget(
        id: json['id'] as int?,
        name: json['name'] as String? ?? 'Budget',
        amount: (json['amount'] as num?)?.toDouble() ??
            (json['limit_amount'] as num?)?.toDouble() ??
            0.0,
        categoryId: json['category_id'] as int?,
        color: json['color'] as String?,
        startDate: json['start_date'] as String?,
        endDate: json['end_date'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'category_id': categoryId,
        'color': color,
        'start_date': startDate,
        'end_date': endDate,
      };
}
