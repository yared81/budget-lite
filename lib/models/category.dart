class Category {
  final int? id;
  final String name;
  final String? color;
  final String? icon;

  Category({this.id, required this.name, this.color, this.icon});

  factory Category.fromMap(Map<String, dynamic> json) => Category(
        id: json['id'] as int?,
        name: json['name'] as String,
        color: json['color'] as String?,
        icon: json['icon'] as String?,
      );
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'color': color,
        'icon': icon,
      };
}
