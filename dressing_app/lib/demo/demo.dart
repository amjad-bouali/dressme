import '../models/clothing_item.dart';

final List<ClothingItem> demoClothingItems = [
  // ==================== HAUTS (9) ====================
  ClothingItem(id: 'demo1', name: 'T-shirt Coton Noir', category: 'Haut', color: 'Noir', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/tshirt_noir.png'),
  ClothingItem(id: 'demo2', name: 'Polo Bleu Marine', category: 'Haut', color: 'Bleu', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/polo_bleu.png'),
  ClothingItem(id: 'demo3', name: 'Chemise Oxford Blanche', category: 'Haut', color: 'Blanc', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/chemise_blanche.png'),
  ClothingItem(id: 'demo4', name: 'Pull Col V Gris Chiné', category: 'Haut', color: 'Gris', meteoConditions: {'Soleil', 'Froid'}, imagePath: 'assets/demo/pull_v.png'),
  ClothingItem(id: 'demo5', name: 'Hoodie Oversize Beige', category: 'Haut', color: 'Beige', meteoConditions: {'Soleil', 'Froid'}, imagePath: 'assets/demo/hoodie_beige.png'),
  ClothingItem(id: 'demo6', name: 'Sweatshirt Vert Forêt', category: 'Haut', color: 'Vert', meteoConditions: {'Soleil', 'Froid'}, imagePath: 'assets/demo/sweet_vert.png'),
  ClothingItem(id: 'demo7', name: 'Chemise Denim Bleue', category: 'Haut', color: 'Bleu', meteoConditions: {'Soleil'}, imagePath: 'assets/demo/chemise_bleue.png'),
  ClothingItem(id: 'demo8', name: 'T-shirt Slim Rouge', category: 'Haut', color: 'Rouge', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/tshirt_rouge.png'),
  ClothingItem(id: 'demo9', name: 'Chemise Flanelle Carreaux', category: 'Haut', color: 'Multicolore', meteoConditions: {'Froid'}, imagePath: 'assets/demo/flanelle.png'),

  // ==================== BAS (6) ====================
  ClothingItem(id: 'demo10', name: 'Jean Slim Noir', category: 'Bas', color: 'Noir', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/jean_slim.png'),
  ClothingItem(id: 'demo11', name: 'Pantalon Chino Beige', category: 'Bas', color: 'Beige', meteoConditions: {'Soleil'}, imagePath: 'assets/demo/chino_beige.png'),
  ClothingItem(id: 'demo12', name: 'Jogging Gris', category: 'Bas', color: 'Gris', meteoConditions: {'Froid'}, imagePath: 'assets/demo/jogging.png'),
  ClothingItem(id: 'demo13', name: 'Short Cargo Kaki', category: 'Bas', color: 'Vert', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/short.png'),
  ClothingItem(id: 'demo14', name: 'Pantalon Droit Bleu', category: 'Bas', color: 'Bleu', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/pantalon.png'),
  ClothingItem(id: 'demo15', name: 'Jean Brut Brut', category: 'Bas', color: 'Noir', meteoConditions: {'Pluie', 'Froid'}, imagePath: 'assets/demo/jean_brut.png'),

  // ==================== VESTE / MANTEAU (5) ====================
  ClothingItem(id: 'demo16', name: 'Veste en Jean Bleue', category: 'Veste/Manteau', color: 'Bleu', meteoConditions: {'Soleil'}, imagePath: 'assets/demo/veste_jean.png'),
  ClothingItem(id: 'demo17', name: 'Blouson Bomber Noir', category: 'Veste/Manteau', color: 'Noir', meteoConditions: {'Froid'}, imagePath: 'assets/demo/bomber.png'),
  ClothingItem(id: 'demo18', name: 'Manteau Laine Gris', category: 'Veste/Manteau', color: 'Gris', meteoConditions: {'Froid', 'Neige'}, imagePath: 'assets/demo/manteau.png'),
  ClothingItem(id: 'demo19', name: 'Parka Technique Verte', category: 'Veste/Manteau', color: 'Vert', meteoConditions: {'Pluie', 'Froid', 'Neige'}, imagePath: 'assets/demo/parka.png'),
  ClothingItem(id: 'demo20', name: 'Veste Cuir Marron', category: 'Veste/Manteau', color: 'Marron', meteoConditions: {'Soleil', 'Froid'}, imagePath: 'assets/demo/veste_cuir.png'),

  // ==================== CHAUSSURES (3) ====================
  ClothingItem(id: 'demo21', name: 'Sneakers Blanches Minimal', category: 'Chaussures', color: 'Blanc', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/sneakers.png'),
  ClothingItem(id: 'demo22', name: 'Bottes Chelsea Marron', category: 'Chaussures', color: 'Marron', meteoConditions: {'Froid'}, imagePath: 'assets/demo/bottes.png'),
  ClothingItem(id: 'demo23', name: 'Derby Cuir Noir', category: 'Chaussures', color: 'Noir', meteoConditions: {'Pluie', 'Froid'}, imagePath: 'assets/demo/derby.png'),

  // ==================== ACCESSOIRES (2) ====================
  ClothingItem(id: 'demo24', name: 'Casquette NY Noire', category: 'Accessoire', color: 'Noir', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/casquette.png'),
  ClothingItem(id: 'demo25', name: 'Montre en argent', category: 'Accessoire', color: 'Gris', meteoConditions: {'Soleil', 'Chaud', 'Pluie', 'Froid'}, imagePath: 'assets/demo/montre.png'),


  ClothingItem(id: 'demo26', name: 'Doudoune Noire Épaisse', category: 'Veste/Manteau', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/doudoune.png'),
  ClothingItem(id: 'demo27', name: 'Pull Col Roulé Noir', category: 'Haut', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/roule.png'),
  ClothingItem(id: 'demo28', name: 'Pantalon Ski Noir', category: 'Bas', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/ski.png'),
  ClothingItem(id: 'demo29', name: 'Bonnet Laine Gris', category: 'Accessoire', color: 'Gris', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/bonnet.png'),
  ClothingItem(id: 'demo30', name: 'Gants Cuir Noirs', category: 'Accessoire', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/gants_cuir.png'),
  ClothingItem(id: 'demo31', name: 'Manteau Parka Longue', category: 'Veste/Manteau', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/manteau_parka.png'),
  ClothingItem(id: 'demo32', name: 'Bottes de Neige Imperméables', category: 'Chaussures', color: 'Noir', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/bottes_neige.png'),
  ClothingItem(id: 'demo33', name: 'Sweat à Capuche Sherpa', category: 'Haut', color: 'Beige', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/sweat_sherpa.png'),
  ClothingItem(id: 'demo34', name: 'Pantalon Cargo Doublé', category: 'Bas', color: 'Marron', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/pantalon_cargo.png'),
  ClothingItem(id: 'demo35', name: 'Écharpe Laine Grise', category: 'Accessoire', color: 'Gris', meteoConditions: {'Neige', 'Froid'}, imagePath: 'assets/demo/echarpe.png'),

    // 5 vêtements pour la PLUIE
  ClothingItem(id: 'demo37', name: 'Pantalon Imperméable Gris', category: 'Bas', color: 'Gris', meteoConditions: {'Pluie'}, imagePath: 'assets/demo/pantalon_imper.png'),
  ClothingItem(id: 'demo39', name: 'Veste Softshell Bleue', category: 'Veste/Manteau', color: 'Bleu', meteoConditions: {'Pluie'}, imagePath: 'assets/demo/veste_bleue.png'),
  ClothingItem(id: 'demo40', name: 'Casquette Imperméable', category: 'Accessoire', color: 'Rouge', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/casquette_rouge.png'),

    // 5 vêtements libres (mix soleil / chaud)
  ClothingItem(id: 'demo42', name: 'Short en Lin Beige', category: 'Bas', color: 'Beige', meteoConditions: {'Chaud'}, imagePath: 'assets/demo/short_beige.png'),
  ClothingItem(id: 'demo43', name: 'T-shirt Oversize Blanc', category: 'Haut', color: 'Blanc', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/tshirt_blanc.png'),
  ClothingItem(id: 'demo44', name: 'Espadrilles Beiges', category: 'Chaussures', color: 'Beige', meteoConditions: {'Soleil', 'Chaud'}, imagePath: 'assets/demo/espadrilles.png'),
  ClothingItem(id: 'demo45', name: 'Lunettes de Soleil', category: 'Accessoire', color: 'Noir', meteoConditions: {'Soleil'}, imagePath: 'assets/demo/lunettes.png'),
];