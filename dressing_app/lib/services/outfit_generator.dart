import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/clothing_item.dart';
import '../filter/clothing_filters.dart';
import 'ai_stylist_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  OutfitGenerator
//
//  Usage :
//    final outfit = OutfitGenerator.generateOutfit(provider.items);
//    if (outfit == null) { /* afficher alerte "Pas assez de vêtements propres" */ }
// ─────────────────────────────────────────────────────────────────────────────

class OutfitGenerator {
  // ── Dictionnaire de compatibilité couleurs ──────────────────────────────
  //
  // Les couleurs neutres (Noir, Blanc, Gris, Beige) sont compatibles avec
  // TOUTES les autres couleurs. Les couleurs fortes ne sont compatibles qu'avec
  // les neutres et quelques couleurs harmonieuses choisies.
  //
  // Règles clés :
  //   • Rouge  ≠ Rose   (clash)
  //   • Multicolore va avec tout (on le traite comme neutre)
  //   • La relation est symétrique : si A→B alors B→A (vérifié dans colorsMatch)
  //
  static const Map<String, List<String>> _colorCompatibility = {
    // Neutres → tout
    'Noir':        ['Noir','Blanc','Gris','Beige','Bleu','Rouge','Vert','Jaune','Rose','Marron','Multicolore'],
    'Blanc':       ['Noir','Blanc','Gris','Beige','Bleu','Rouge','Vert','Jaune','Rose','Marron','Multicolore'],
    'Gris':        ['Noir','Blanc','Gris','Beige','Bleu','Rouge','Vert','Jaune','Rose','Marron','Multicolore'],
    'Beige':       ['Noir','Blanc','Gris','Beige','Bleu','Rouge','Vert','Jaune','Rose','Marron','Multicolore'],
    'Multicolore': ['Noir','Blanc','Gris','Beige','Bleu','Rouge','Vert','Jaune','Rose','Marron','Multicolore'],

    // Couleurs fortes → neutres + harmonieux
    'Bleu':   ['Noir','Blanc','Gris','Beige','Bleu','Marron','Multicolore'],
    'Rouge':  ['Noir','Blanc','Gris','Beige','Marron','Multicolore'],   // exclut Rose
    'Vert':   ['Noir','Blanc','Gris','Beige','Marron','Bleu','Multicolore'],
    'Jaune':  ['Noir','Blanc','Gris','Beige','Bleu','Marron','Multicolore'],
    'Rose':   ['Noir','Blanc','Gris','Beige','Bleu','Multicolore'],     // exclut Rouge
    'Marron': ['Noir','Blanc','Gris','Beige','Bleu','Vert','Jaune','Marron','Multicolore'],
  };

  // ── Vérifie si deux couleurs sont compatibles (relation symétrique) ──────
  static bool colorsMatch(String color1, String color2) {
    final c1 = color1.trim();
    final c2 = color2.trim();

    // Si l'une des deux est inconnue, on accepte par défaut (dégradation gracieuse)
    if (!_colorCompatibility.containsKey(c1) || !_colorCompatibility.containsKey(c2)) {
      return true;
    }

    return _colorCompatibility[c1]!.contains(c2) ||
           _colorCompatibility[c2]!.contains(c1);
  }

  static List<ClothingItem> _applySoftFilter(List<ClothingItem> source, ClothingFilters filters) {
    if (!filters.hasActiveFilters) return source;

    final filtered = source.where((item) {
      bool okColor = filters.selectedColors.isEmpty || filters.selectedColors.contains(item.color);
      bool okMeteo = filters.selectedMeteo.isEmpty || item.meteoConditions.any((m) => filters.selectedMeteo.contains(m));
      // On ignore volontairement le filtre "Catégorie" ici car le générateur a besoin de piocher dans toutes les catégories nécessaires (Haut/Bas/Chaussures).
      return okColor && okMeteo;
    }).toList();

    // Si le filtre est trop strict et qu'il n'y a plus aucun vêtement (le fameux "trou"), 
    // on renvoie la liste source complète pour pouvoir quand même générer quelque chose.
    if (filtered.isEmpty) {
      return source;
    }
    return filtered;
  }

  // ── Fonction principale ──────────────────────────────────────────────────
  //
  //  Retourne : List<ClothingItem> avec les vêtements [haut(s), bas, chaussures]
  //             null si pas assez de vêtements propres (pas de haut OU pas de bas)
  //
  static Future<List<ClothingItem>?> generateOutfit(List<ClothingItem> allItems, {ClothingFilters? filters}) async {
    final rng = Random();

    String currentMeteo = 'Tempérée';
    if (filters != null && filters.selectedMeteo.isNotEmpty) {
      // On prend la première météo sélectionnée comme référence pour le prompt IA
      currentMeteo = filters.selectedMeteo.first;
    }

    // ① Filtre : exclure tous les vêtements sales
    final clean = allItems.where((i) => !i.isDirty).toList();

    // ② Séparer par catégorie
    final tops    = clean.where((i) => i.category == 'Haut').toList();
    final bottoms = clean.where((i) =>
        i.category == 'Bas' || i.category == 'Robe/Combinaison').toList();
    final shoes   = clean.where((i) => i.category == 'Chaussures').toList();

    // ③ Vérification des minimums obligatoires
    if (tops.isEmpty || bottoms.isEmpty) {
      return null; // Déclenchera l'alerte UI côté appelant
    }

    // --- ① TENTATIVE IA GEMINI (VALIDATOR LOOP) ---
    // On essaie jusqu'à 3 fois de générer une tenue random et la faire valider par l'IA
    for (int i = 0; i < 3; i++) {
        // Application du Soft Filter : On puise en priorité dans les vêtements matchant le filtre
        List<ClothingItem> currentTops = tops;
        List<ClothingItem> currentBottoms = bottoms;
        List<ClothingItem> currentShoes = shoes;

        if (filters != null) {
           currentTops = _applySoftFilter(tops, filters);
           currentBottoms = _applySoftFilter(bottoms, filters);
           currentShoes = _applySoftFilter(shoes, filters);
        }

        currentTops.shuffle(rng);
        currentBottoms.shuffle(rng);
        currentShoes.shuffle(rng);

        final testOutfit = <ClothingItem>[currentTops.first, currentBottoms.first];
        if (currentShoes.isNotEmpty) testOutfit.add(currentShoes.first);

        // 🟢 NOUVEAU CODE : Utilisation de OutfitValidationResult
        OutfitValidationResult result = await AiStylistService.isValidOutfit(testOutfit, currentMeteo);
        
        if (result.isValid) {
            debugPrint("✅ L'IA a APPROUVÉ cet outfit à l'itération $i (Score: ${result.score}/10). Raison: ${result.reason}");
            debugPrint("Tenue: ${testOutfit.map((e)=>e.name)}");
            return testOutfit;
        } else {
            debugPrint("❌ L'IA a REJETÉ cet outfit à l'itération $i (Score: ${result.score}/10). Raison: ${result.reason}");
            debugPrint("Tenue: ${testOutfit.map((e)=>e.name)}");
        }
    }
    // --- FIN TENTATIVE IA ---
    
    // Si l'IA rejette 3 fois (ou échoue), on sécurise avec l'algo déterministe
    debugPrint("⚠️ L'IA a tout rejeté après 3 itérations. Utilisation de l'algorithme de matching des couleurs local.");

    // ④ Fallback algorithme aléatoire originel
    tops.shuffle(rng);
    bottoms.shuffle(rng);
    shoes.shuffle(rng);

    // ⑤ Recherche de la meilleure combinaison avec matching couleurs
    ClothingItem? selectedTop;
    ClothingItem? selectedBottom;
    ClothingItem? selectedShoe;

    bool found = false;

    for (final top in tops) {
      for (final bottom in bottoms) {
        if (colorsMatch(top.color, bottom.color)) {
          selectedTop    = top;
          selectedBottom = bottom;

          // Chercher une chaussure compatible avec les deux
          for (final shoe in shoes) {
            if (colorsMatch(top.color, shoe.color) &&
                colorsMatch(bottom.color, shoe.color)) {
              selectedShoe = shoe;
              break;
            }
          }
          // Si pas de chaussure parfaitement matchante, on prend la première dispo
          if (selectedShoe == null && shoes.isNotEmpty) {
            selectedShoe = shoes.first;
          }

          found = true;
          break;
        }
      }
      if (found) break;
    }

    // ⑥ Fallback : si aucune combinaison de couleurs ne matche,
    //    on retourne quand même un outfit aléatoire (dégradation gracieuse)
    if (!found) {
      selectedTop    = tops.first;
      selectedBottom = bottoms.first;
      selectedShoe   = shoes.isNotEmpty ? shoes.first : null;
    }

    // ⑦ Construire la liste résultat
    final resultList = <ClothingItem>[selectedTop!, selectedBottom!];
    if (selectedShoe != null) resultList.add(selectedShoe);

    return resultList;
  }
}