import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/dressing_storage.dart';
import '../filter/clothing_constants.dart';
import '../filter/clothing_filters.dart';
import '../demo/demo.dart';

class DressingProvider extends ChangeNotifier {
  final List<ClothingItem> _items = [];
  bool _loaded = false;

  List<ClothingItem> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  DressingProvider() {
    _loadFromDisk();
  }

  Future<void> _loadFromDisk() async {
    final loadedItems = await DressingStorage.loadItems();
    _items
      ..clear()
      ..addAll(loadedItems);

    _loaded = true;
    notifyListeners();
  }

  void addClothing(ClothingItem item) {
    _items.add(item);
    notifyListeners();
    DressingStorage.saveItems(_items); // sauvegarde en local
  }

  void removeClothing(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final removed = _items.removeAt(index);
    notifyListeners();

    DressingStorage.saveItems(_items); // sauvegarde en local
    DressingStorage.deleteImageIfOwned(removed.imagePath); // supprime image si on l'a copiée
  }

  // ───────────────────────────────────────────────────────
  //  Gestion des vêtements sales
  // ───────────────────────────────────────────────────────
  List<ClothingItem> get dirtyItems =>
      _items.where((item) => item.isDirty).toList(growable: false);

  void setDirty(String id, bool isDirty) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final old = _items[index];
    _items[index] = ClothingItem(
      id: old.id,
      name: old.name,
      category: old.category,
      color: old.color,
      imagePath: old.imagePath,
      isDirty: isDirty,
    );

    notifyListeners();
    DressingStorage.saveItems(_items);
  }

  void toggleDirty(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    setDirty(id, !_items[index].isDirty);
  }

  ClothingFilters _filters = ClothingFilters();
  ClothingFilters _generatorFilters = ClothingFilters();

  ClothingFilters get filters => _filters;
  ClothingFilters get generatorFilters => _generatorFilters;

  List<ClothingItem> get filteredItems {
    return items.where((item) {
      bool matchCategory = true;
      bool matchColor = true;
      bool matchMeteo = true;

      if (_filters.selectedCategories.isNotEmpty) {
        matchCategory = _filters.selectedCategories.contains(item.category);
      }

      if (_filters.selectedColors.isNotEmpty) {
        matchColor = _filters.selectedColors.contains(item.color);
      }

      // Filtrage météo (au moins une correspondance)
      if (_filters.selectedMeteo.isNotEmpty) {
        matchMeteo = item.meteoConditions
            .any((m) => _filters.selectedMeteo.contains(m));
      }

      return matchCategory && matchColor && matchMeteo;
    }).toList();
  }

  void updateFilters(ClothingFilters newFilters) {
    _filters = newFilters;
    notifyListeners();
  }

  void clearFilters() {
    _filters = ClothingFilters();
    notifyListeners();
  }

  Future<void> loadDemoDressing() async {
      _items.clear();

      _items.addAll(demoClothingItems);

      await DressingStorage.saveItems(_items);
      notifyListeners();
    }

  void updateGeneratorFilters(ClothingFilters newFilters) {
    _generatorFilters = newFilters;
    notifyListeners();
  }

  void clearGeneratorFilters() {
    _generatorFilters = ClothingFilters();
    notifyListeners();
  }
}