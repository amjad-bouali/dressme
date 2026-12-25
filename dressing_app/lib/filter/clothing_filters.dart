import 'clothing_constants.dart';
import 'filters_bottom_sheet.dart';

class ClothingFilters {
  Set<String> selectedCategories = {};
  Set<String> selectedColors = {};
  Set<String> selectedMeteo = {};

  ClothingFilters();

  bool get hasActiveFilters => selectedCategories.isNotEmpty || selectedColors.isNotEmpty || selectedMeteo.isNotEmpty;

  ClothingFilters copyWith({
    Set<String>? selectedCategories,
    Set<String>? selectedColors,
    Set<String>? selectedMeteo
  }) {
    return ClothingFilters()
      ..selectedCategories = selectedCategories ?? this.selectedCategories
      ..selectedColors = selectedColors ?? this.selectedColors
      ..selectedMeteo = selectedMeteo ?? this.selectedMeteo;
  }

  Map<String, dynamic> toJson() => {
        'categories': selectedCategories.toList(),
        'colors': selectedColors.toList(),
        'meteo' : selectedMeteo.toList(),
      };

  factory ClothingFilters.fromJson(Map<String, dynamic> json) {
    return ClothingFilters()
      ..selectedCategories = (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          {}
      ..selectedColors = (json['colors'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          {}
      ..selectedMeteo = (json['meteo'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          {};
  }
}