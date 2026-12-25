// ─────────────────────────────────────────────────────────────────────────────
//  AttributeDetector
//
//  Analyse le texte saisi par l'utilisateur et extrait automatiquement :
//    • la couleur standardisée  (ex: "bleu", "blue", "blauw"  → "Bleu")
//    • la catégorie standardisée (ex: "t-shirt", "shirt", "hemd" → "Haut")
//
//  Usage (dans un TextEditingController.addListener) :
//    final result = AttributeDetector.detect(_nameController.text);
//    if (result.color    != null) setState(() => _selectedColor    = result.color!);
//    if (result.category != null) setState(() => _selectedCategory = result.category!);
// ─────────────────────────────────────────────────────────────────────────────

class DetectedAttributes {
  /// Couleur standardisée au format de l'app (ex: "Bleu"), ou null si non détectée.
  final String? color;

  /// Catégorie standardisée au format de l'app (ex: "Haut"), ou null si non détectée.
  final String? category;

  const DetectedAttributes({this.color, this.category});

  bool get hasColor    => color    != null;
  bool get hasCategory => category != null;
  bool get isEmpty     => color == null && category == null;
}

// ─────────────────────────────────────────────────────────────────────────────

class AttributeDetector {
  // ── Dictionnaire COULEURS (FR / EN / NL) ─────────────────────────────────
  //
  //  Clé   : mot-clé dans la saisie utilisateur (minuscules)
  //  Valeur : tag couleur standardisé de l'app (correspond à _colorMap dans
  //           add_clothing_bottom_sheet.dart et clothing_constants.dart)
  //
  static const Map<String, String> _colorKeywords = {
    // Noir
    'noir':    'Noir',
    'black':   'Noir',
    'zwart':   'Noir',

    // Blanc
    'blanc':   'Blanc',
    'blanche': 'Blanc',
    'white':   'Blanc',
    'wit':     'Blanc',

    // Gris
    'gris':    'Gris',
    'grise':   'Gris',
    'grey':    'Gris',
    'gray':    'Gris',
    'grijs':   'Gris',

    // Bleu
    'bleu':    'Bleu',
    'bleue':   'Bleu',
    'blue':    'Bleu',
    'blauw':   'Bleu',
    'navy':    'Bleu',   // English alias
    'marine':  'Bleu',   // French alias
    'indigo':  'Bleu',

    // Rouge
    'rouge':   'Rouge',
    'red':     'Rouge',
    'rood':    'Rouge',
    'bordeaux':'Rouge',
    'cramoisi':'Rouge',
    'crimson': 'Rouge',

    // Vert
    'vert':    'Vert',
    'verte':   'Vert',
    'green':   'Vert',
    'groen':   'Vert',
    'kaki':    'Vert',
    'khaki':   'Vert',
    'olive':   'Vert',

    // Jaune
    'jaune':   'Jaune',
    'yellow':  'Jaune',
    'geel':    'Jaune',
    'doré':    'Jaune',
    'dore':    'Jaune',
    'golden':  'Jaune',

    // Rose
    'rose':    'Rose',
    'pink':    'Rose',
    'roze':    'Rose',
    'fuschia': 'Rose',
    'fuchsia': 'Rose',
    'saumon':  'Rose',
    'salmon':  'Rose',

    // Beige
    'beige':   'Beige',
    'crème':   'Beige',
    'creme':   'Beige',
    'cream':   'Beige',
    'ecru':    'Beige',
    'ivoire':  'Beige',
    'ivory':   'Beige',
    'nude':    'Beige',
    'camel':   'Beige',

    // Marron
    'marron':  'Marron',
    'brown':   'Marron',
    'bruin':   'Marron',
    'chocolat':'Marron',
    'chocolate':'Marron',
    'caramel': 'Marron',
    'cognac':  'Marron',

    // Multicolore
    'multicolore': 'Multicolore',
    'multicolor':  'Multicolore',
    'multicolored':'Multicolore',
    'multicolour': 'Multicolore',
    'imprimé':     'Multicolore',
    'imprime':     'Multicolore',
    'printed':     'Multicolore',
    'floral':      'Multicolore',
    'rayé':        'Multicolore',
    'raye':        'Multicolore',
    'striped':     'Multicolore',
  };

  // ── Dictionnaire CATÉGORIES (FR / EN / NL) ────────────────────────────────
  //
  //  Clé   : type de vêtement spécifique (minuscules)
  //  Valeur : catégorie globale de l'app (doit correspondre à
  //           clothingCategories dans clothing_constants.dart)
  //
  static const Map<String, String> _categoryKeywords = {
    // ── Haut ──────────────────────────────────────────────────────
    'haut':      'Haut',
    't-shirt':   'Haut',
    'tshirt':    'Haut',
    'tee':       'Haut',
    'chemise':   'Haut',
    'chemisier': 'Haut',
    'pull':      'Haut',
    'pullover':  'Haut',
    'sweat':     'Haut',
    'sweater':   'Haut',
    'hoodie':    'Haut',
    'top':       'Haut',
    'débardeur': 'Haut',
    'debardeur': 'Haut',
    'tank':      'Haut',
    'polo':      'Haut',
    'blouse':    'Haut',
    'brassière': 'Haut',
    'brassiere': 'Haut',
    'crop':      'Haut',
    // EN
    'shirt':     'Haut',
    // NL
    'hemd':      'Haut',
    'trui':      'Haut',

    // ── Bas ───────────────────────────────────────────────────────
    'bas':       'Bas',
    'pantalon':  'Bas',
    'jean':      'Bas',
    'jeans':     'Bas',
    'denim':     'Bas',
    'jupe':      'Bas',
    'short':     'Bas',
    'legging':   'Bas',
    'leggings':  'Bas',
    'jogging':   'Bas',
    'cargo':     'Bas',
    'chino':     'Bas',
    'chinos':    'Bas',
    'bermuda':   'Bas',
    'slim':      'Bas',
    'skinny':    'Bas',
    // EN
    'pants':     'Bas',
    'trousers':  'Bas',
    'skirt':     'Bas',
    // NL
    'broek':     'Bas',
    'rok':       'Bas',

    // ── Robe/Combinaison ─────────────────────────────────────────
    'robe':          'Robe/Combinaison',
    'combinaison':   'Robe/Combinaison',
    'combi':         'Robe/Combinaison',
    'combinaison-short':'Robe/Combinaison',
    // EN
    'dress':         'Robe/Combinaison',
    'jumpsuit':      'Robe/Combinaison',
    'romper':        'Robe/Combinaison',
    'overall':       'Robe/Combinaison',   // EN & NL alias
    // NL
    'jurk':          'Robe/Combinaison',

    // ── Veste/Manteau ─────────────────────────────────────────────
    'veste':     'Veste/Manteau',
    'manteau':   'Veste/Manteau',
    'blouson':   'Veste/Manteau',
    'parka':     'Veste/Manteau',
    'trench':    'Veste/Manteau',
    'imperméable':'Veste/Manteau',
    'impermeable':'Veste/Manteau',
    'doudoune':  'Veste/Manteau',
    'blazer':    'Veste/Manteau',
    'cardigan':  'Veste/Manteau',
    'gilet':     'Veste/Manteau',
    'kimono':    'Veste/Manteau',
    // EN
    'jacket':    'Veste/Manteau',
    'coat':      'Veste/Manteau',
    'windbreaker':'Veste/Manteau',
    // NL
    'jas':       'Veste/Manteau',
    'vest':      'Veste/Manteau',

    // ── Chaussures ────────────────────────────────────────────────
    'chaussures': 'Chaussures',
    'chaussure':  'Chaussures',
    'baskets':    'Chaussures',
    'basket':     'Chaussures',
    'sneakers':   'Chaussures',
    'sneaker':    'Chaussures',
    'tennis':     'Chaussures',
    'boots':      'Chaussures',
    'bottes':     'Chaussures',
    'botte':      'Chaussures',
    'bottines':   'Chaussures',
    'bottine':    'Chaussures',
    'mocassin':   'Chaussures',
    'mocassins':  'Chaussures',
    'loafer':     'Chaussures',
    'loafers':    'Chaussures',
    'sandales':   'Chaussures',
    'sandale':    'Chaussures',
    'sandals':    'Chaussures',
    'talons':     'Chaussures',
    'talon':      'Chaussures',
    'espadrilles':'Chaussures',
    'espadrille': 'Chaussures',
    'derbies':    'Chaussures',
    'derby':      'Chaussures',
    'oxford':     'Chaussures',
    'oxfords':    'Chaussures',
    // EN
    'shoes':      'Chaussures',
    'shoe':       'Chaussures',
    'heels':      'Chaussures',
    'pumps':      'Chaussures',
    'mules':      'Chaussures',
    // NL
    'schoenen':   'Chaussures',
    'schoen':     'Chaussures',
    'laarzen':    'Chaussures',

    // ── Accessoire ────────────────────────────────────────────────
    'accessoire':  'Accessoire',
    'accessoires': 'Accessoire',
    'ceinture':    'Accessoire',
    'ceintures':   'Accessoire',
    'chapeau':     'Accessoire',
    'casquette':   'Accessoire',
    'bonnet':      'Accessoire',
    'écharpe':     'Accessoire',
    'echarpe':     'Accessoire',
    'foulard':     'Accessoire',
    'sac':         'Accessoire',
    'sacoche':     'Accessoire',
    'lunettes':    'Accessoire',
    'montre':      'Accessoire',
    'bijou':       'Accessoire',
    'bijoux':      'Accessoire',
    // EN
    'accessory':   'Accessoire',
    'accessories': 'Accessoire',
    'belt':        'Accessoire',
    'hat':         'Accessoire',
    'cap':         'Accessoire',
    'scarf':       'Accessoire',
    'bag':         'Accessoire',
    'sunglasses':  'Accessoire',
    'watch':       'Accessoire',
    // NL
    'riem':        'Accessoire',
    'hoed':        'Accessoire',
    'sjaal':       'Accessoire',
    'tas':         'Accessoire',
  };

  // ─────────────────────────────────────────────────────────────────────────
  //  Fonction principale
  // ─────────────────────────────────────────────────────────────────────────

  /// Analyse [text] et retourne les attributs détectés.
  ///
  /// • Insensible à la casse.
  /// • Utilise des word-boundaries (\b) pour éviter les faux positifs
  ///   (ex: "bas" ne matche pas dans "baskets").
  /// • Retourne [DetectedAttributes] avec les champs à null si non détectés.
  static DetectedAttributes detect(String text) {
    final normalized = text.toLowerCase();
    String? detectedColor;
    String? detectedCategory;

    // ── Détection de la couleur ──────────────────────────────────────────
    for (final entry in _colorKeywords.entries) {
      final pattern = RegExp(r'\b' + RegExp.escape(entry.key) + r'\b');
      if (pattern.hasMatch(normalized)) {
        detectedColor = entry.value;
        break; // on garde la première couleur trouvée
      }
    }

    // ── Détection de la catégorie ────────────────────────────────────────
    for (final entry in _categoryKeywords.entries) {
      final pattern = RegExp(r'\b' + RegExp.escape(entry.key) + r'\b');
      if (pattern.hasMatch(normalized)) {
        detectedCategory = entry.value;
        break; // on garde la première catégorie trouvée
      }
    }

    return DetectedAttributes(
      color:    detectedColor,
      category: detectedCategory,
    );
  }
}