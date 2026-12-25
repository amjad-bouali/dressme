import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing_item.dart';

class DressingStorage {
  static const String _itemsKey = 'dressing_items_v1';
  static const String _imagesFolderName = 'dressing_images';

  static Future<void> saveItems(List<ClothingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final data = items.map((e) => e.toJson()).toList();
    await prefs.setString(_itemsKey, jsonEncode(data));
  }

  static Future<List<ClothingItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey);
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => ClothingItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String> persistImage({
    required String sourcePath,
    required String itemId,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(docsDir.path, _imagesFolderName));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final ext =
        p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final destPath = p.join(imagesDir.path, '$itemId$ext');

    final sourceFile = File(sourcePath);
    final savedFile = await sourceFile.copy(destPath);
    return savedFile.path;
  }

  static Future<void> deleteImageIfOwned(String? imagePath) async {
    if (imagePath == null) return;
    if (!imagePath.contains(_imagesFolderName)) return;

    try {
      final f = File(imagePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}