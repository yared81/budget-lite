class TitleModel {
  final int? id;
  final String name;
  final int? defaultCategoryId;

  TitleModel({
    this.id,
    required this.name,
    this.defaultCategoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'default_category_id': defaultCategoryId,
    };
  }

  factory TitleModel.fromMap(Map<String, dynamic> map) {
    return TitleModel(
      id: map['id'],
      name: map['name'],
      defaultCategoryId: map['default_category_id'],
    );
  }
}
