import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';

class ImageRecognitionService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static Future<Map<String, String>?> analyzeImage(File imageFile) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      final imageBytes = await imageFile.readAsBytes();

      const prompt =
          "Analyse ce vêtement. Réponds UNIQUEMENT en JSON brut avec trois clés : 'name', 'category' et 'color'. "
          "La valeur de 'name' doit être une courte description du vêtement en 2-3 mots maximum en français (ex: \"Haut Bleu\", \"Veste Noire\", \"Short Beige\"). "
          "La valeur de 'category' doit être exactement l'une de : Haut, Bas, Robe/Combinaison, Veste/Manteau, Chaussures, Accessoire. "
          "La valeur de 'color' doit être la couleur DOMINANTE du vêtement, et doit être exactement l'une de : "
          "Noir, Blanc, Gris, Bleu, Rouge, Vert, Jaune, Rose, Beige, Marron, Multicolore. "
          "Aucune explication, aucun markdown, uniquement le JSON brut.";

      final content = [
        Content.multi([
          DataPart('image/png', imageBytes),
          TextPart(prompt),
        ]),
      ];

      final response = await model.generateContent(content);
      final rawText = response.text?.trim() ?? '';

      // Strip potential markdown fences
      final jsonText = rawText
          .replaceAll(RegExp(r'```json\s*'), '')
          .replaceAll(RegExp(r'```\s*'), '')
          .trim();

      final parsed = jsonDecode(jsonText) as Map<String, dynamic>;
      return {
        'name': parsed['name']?.toString() ?? '',
        'category': parsed['category']?.toString() ?? '',
        'color': parsed['color']?.toString() ?? '',
      };
    } catch (e) {
      print('ImageRecognitionService.analyzeImage error: $e');
      return null;
    }
  }
}
