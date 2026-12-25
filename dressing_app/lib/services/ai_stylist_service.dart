import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/clothing_item.dart';

class OutfitValidationResult {
  final bool isValid;
  final int score;
  final String reason;

  OutfitValidationResult({
    required this.isValid,
    required this.score,
    required this.reason,
  });
}

class AiStylistService {
  // Clé fournie au lancement avec --dart-define, jamais écrite dans le code.
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Demande à Gemini si l'outfit est cohérent et l'évalue avec un score.
  static Future<OutfitValidationResult> isValidOutfit(List<ClothingItem> outfit, String meteo) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        // Force l'API à renvoyer un format JSON valide
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
      );

      final outfitDesc = outfit.map((i) => "${i.category} ${i.name} (Couleur: ${i.color})").join(", ");

      final prompt = '''
Tu es un styliste expert. Voici une tenue : $outfitDesc. Météo : $meteo. 
Évalue selon : 
(1) harmonie des couleurs — les neutres (noir, blanc, gris, beige) s'accordent avec tout, les couleurs vives doivent être complémentaires ou monochromatiques. 
(2) cohérence stylistique. 
(3) adaptation météo. 
Réponds UNIQUEMENT en JSON brut sans markdown avec ce format exact : {"score": nombre de 1 à 10, "reason": "explication 10 mots max en français"}.
''';

      final content = [Content.text(prompt)];
      
      debugPrint("Tentative d'appel à Gemini Validator pour: $outfitDesc");
      final response = await model.generateContent(content);
      
      // Récupération de la réponse textuelle
      String textResponse = response.text?.trim() ?? '{}';

      // Nettoyage de sécurité au cas où le modèle renverrait quand même du Markdown malgré la configuration
      if (textResponse.startsWith('```json')) {
        textResponse = textResponse.replaceAll(RegExp(r'^```json\n?'), '').replaceAll(RegExp(r'\n?```$'), '');
      } else if (textResponse.startsWith('```')) {
        textResponse = textResponse.replaceAll(RegExp(r'^```\n?'), '').replaceAll(RegExp(r'\n?```$'), '');
      }

      // Parsing du JSON
      final Map<String, dynamic> jsonMap = jsonDecode(textResponse);
      
      // Extraction des valeurs avec fallbacks
      final int score = (jsonMap['score'] as num?)?.toInt() ?? 5;
      final String reason = jsonMap['reason'] as String? ?? "Analyse terminée";
      
      // Validation : valide si le score est supérieur ou égal à 6
      final bool isValid = score >= 6;

      return OutfitValidationResult(
        isValid: isValid, 
        score: score, 
        reason: reason
      );
      
    } catch (error) {
      debugPrint("Erreur IA Styliste Validator : $error");
      // En cas d'erreur (réseau, parsing JSON, etc.), on retourne le fallback par défaut
      return OutfitValidationResult(
        isValid: true, 
        score: 5, 
        reason: "Analyse indisponible"
      );
    }
  }
}