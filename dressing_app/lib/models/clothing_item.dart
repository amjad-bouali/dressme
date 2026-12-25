class ClothingItem {
  final String id;
  final String name;
  final String category;
  final String color;
  final String? imagePath;
  final bool isDirty;
  final Set<String> meteoConditions;   // ← NOUVEAU (multiple sélection)

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.imagePath,
    this.isDirty = false,
    this.meteoConditions = const {},
       // ← NOUVEAU
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'color': color,
        'imagePath': imagePath,
        'isDirty': isDirty,
        'meteoConditions': meteoConditions.toList(),   // ← AJOUT
      };

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      color: json['color'] as String,
      imagePath: json['imagePath'] as String?,
      isDirty: (json['isDirty'] as bool?) ?? false,
      meteoConditions: (json['meteoConditions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          {},   // ← AJOUT
    );
  }
}