import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/clothing_item.dart';
import '../providers/dressing_provider.dart';
import '../services/dressing_storage.dart';
import '../services/attribute_detector.dart';
import '../services/image_recognition_service.dart';
import '../filter/clothing_constants.dart';

// Mapping nom couleur → valeur Color Flutter
const Map<String, Color> _colorMap = {
  'Noir': Color(0xFF111111),
  'Blanc': Color(0xFFF9FAFB),
  'Gris': Color(0xFF9CA3AF),
  'Bleu': Color(0xFF3B82F6),
  'Rouge': Color(0xFFEF4444),
  'Vert': Color(0xFF22C55E),
  'Jaune': Color(0xFFFACC15),
  'Rose': Color(0xFFF472B6),
  'Beige': Color(0xFFD6B89A),
  'Marron': Color(0xFF92400E),
  'Multicolore': Colors.transparent, // cas spécial
};

class AddClothingBottomSheet extends StatefulWidget {
  const AddClothingBottomSheet({super.key});

  @override
  State<AddClothingBottomSheet> createState() =>
      _AddClothingBottomSheetState();
}

class _AddClothingBottomSheetState extends State<AddClothingBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _selectedCategory = 'Haut';

  String _selectedColor = 'Noir';
  Set<String> _selectedMeteo = {};

  // ── Smart-input flags ──────────────────────────────────────────────────
  // Mis à true dès qu'AttributeDetector pré-remplit un champ.
  // Remis à false dès que l'utilisateur modifie manuellement le sélecteur.
  bool _colorAutoFilled    = false;
  bool _categoryAutoFilled = false;

  final List<String> _categories = [
    'Haut',
    'Bas',
    'Robe/Combinaison',
    'Veste/Manteau',
    'Chaussures',
    'Accessoire',
  ];

  final List<String> _colors = [
    'Noir',
    'Blanc',
    'Gris',
    'Bleu',
    'Rouge',
    'Vert',
    'Jaune',
    'Rose',
    'Beige',
    'Marron',
    'Multicolore',
  ];

  String? _selectedImagePath;
  static const String _removeBgApiKey = String.fromEnvironment('REMOVE_BG_API_KEY');
  bool _isProcessingImage = false;
  String _processingMessage = 'Détourage en cours...';
  bool _enableBackgroundRemoval = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // ── Listener smart-input ─────────────────────────────────────────────
    //  Déclenché à chaque frappe dans le champ « Nom du vêtement ».
    //  Met à jour couleur et catégorie uniquement si un mot-clé est reconnu.
    //  L'utilisateur peut toujours sélectionner manuellement — cela écrase
    //  les valeurs auto-détectées et désactive le flag pour ce champ.
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final result = AttributeDetector.detect(_nameController.text);
    setState(() {
      if (result.hasColor) {
        _selectedColor    = result.color!;
        _colorAutoFilled  = true;
      } else {
        // Plus de mot-clé couleur dans le texte → on efface le flag
        _colorAutoFilled  = false;
      }
      if (result.hasCategory) {
        _selectedCategory    = result.category!;
        _categoryAutoFilled  = true;
      } else {
        _categoryAutoFilled  = false;
      }
    });
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    // Cache provider before the async gap
    final provider = context.read<DressingProvider>();

    String? finalImagePath = _selectedImagePath;
    if (_selectedImagePath != null) {
      finalImagePath = await DressingStorage.persistImage(
        sourcePath: _selectedImagePath!,
        itemId: id,
      );
    }

    final newItem = ClothingItem(
      id: id,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      color: _selectedColor,
      imagePath: finalImagePath,
      meteoConditions: {..._selectedMeteo},   // ← AJOUT
    );

    provider.addClothing(newItem);

    if (!mounted) return;
    Navigator.pop(context);
  }

  IconData _getMeteoIcon(String condition) {
    switch (condition) {
      case 'Soleil':
        return Icons.wb_sunny_rounded;
      case 'Chaud':
        return Icons.thermostat_rounded;
      case 'Pluie':
        return Icons.water_drop;
      case 'Froid':
        return Icons.ac_unit_rounded;
      case 'Neige':
        return Icons.snowing;
      default:
        return Icons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 16,
        bottom: bottomInset + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── Handle ───────────────────────────────
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ─── Titre ────────────────────────────────
              Text(
                'Ajouter un vêtement',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 22),

              // ─── Photo ────────────────────────────────
                            // ─── Photo ────────────────────────────────
                            Center(
                              child: GestureDetector(
                                onTap: _isProcessingImage ? null : _showImageSourceDialog,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  width: 140,
                                  height: 140,
                                  decoration: BoxDecoration(
                                    color: _selectedImagePath != null || _isProcessingImage
                                        ? Colors.transparent
                                        : const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: _selectedImagePath != null
                                          ? Colors.transparent
                                          : const Color(0xFFE5E7EB),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _isProcessingImage
                                      ? Center(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const CircularProgressIndicator(color: Color(0xFF1A1A2E)),
                                              const SizedBox(height: 12),
                                              Text(
                                                _processingMessage,
                                                style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                                              ),
                                            ],
                                          ),
                                        )
                                      : _selectedImagePath != null
                                          ? Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(24),
                                                  child: Image.file(
                                                    File(_selectedImagePath!),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                Positioned(
                                                  bottom: 8,
                                                  right: 8,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black.withOpacity(0.6),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: const Text(
                                                      '✎ Modifier',
                                                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          : Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const Icon(Icons.add_photo_alternate_outlined, size: 36, color: Color(0xFF9CA3AF)),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Photo\noptionnelle',
                                                  textAlign: TextAlign.center,
                                                  style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF9CA3AF)),
                                                ),
                                              ],
                                            ),
                                ),
                              ),
                            ),
              const SizedBox(height: 22),

              // ─── AJOUTE ICI LE SWITCH ─────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Détourer automatiquement le fond',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF374151),
                      ),
                    ),
                    Switch(
                      value: _enableBackgroundRemoval,
                      activeColor: const Color(0xFF1A1A2E),
                      onChanged: (value) {
                        setState(() => _enableBackgroundRemoval = value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 22),

              // ─── Nom ──────────────────────────────────
              TextFormField(
                controller: _nameController,
                style: GoogleFonts.outfit(fontSize: 15),
                decoration: InputDecoration(
                  labelText: 'Nom du vêtement',
                  labelStyle: GoogleFonts.outfit(
                      color: const Color(0xFF9CA3AF), fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: Color(0xFF1A1A2E), width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 20),

              // ─── Catégorie ────────────────────────────
              Row(
                children: [
                  Text(
                    'CATÉGORIE',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9CA3AF),
                      letterSpacing: 1.2,
                    ),
                  ),
                  // Badge « auto » visible si la valeur a été pré-remplie
                  if (_categoryAutoFilled) ...
                    [
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A2E).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '✦ auto',
                          style: GoogleFonts.outfit(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A2E),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final sel = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedCategory    = cat;
                      _categoryAutoFilled  = false; // sélection manuelle
                    }),
                    child: AnimatedScale(
                      scale: sel ? 1.06 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: sel
                              ? const Color(0xFF1A1A2E)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: sel
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF1A1A2E)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                        ),
                        child: Text(
                          cat,
                          style: GoogleFonts.outfit(
                            color:
                                sel ? Colors.white : const Color(0xFF374151),
                            fontWeight: sel
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              // ─── Couleur (swatches) ───────────────────
              Row(
                children: [
                  Text(
                    'COULEUR',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9CA3AF),
                      letterSpacing: 1.2,
                    ),
                  ),
                  if (_colorAutoFilled) ...
                    [
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A2E).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '✦ auto',
                          style: GoogleFonts.outfit(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A2E),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _colors.map((colorName) {
                  final sel = _selectedColor == colorName;
                  final colorVal =
                      _colorMap[colorName] ?? const Color(0xFF9CA3AF);
                  final isMulti = colorName == 'Multicolore';
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedColor   = colorName;
                      _colorAutoFilled = false; // sélection manuelle
                    }),
                    child: AnimatedScale(
                      scale: sel ? 1.15 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isMulti
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFFEF4444),
                                    Color(0xFFFACC15),
                                    Color(0xFF22C55E),
                                    Color(0xFF3B82F6),
                                    Color(0xFFF472B6),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: isMulti ? null : colorVal,
                          border: Border.all(
                            color: sel
                                ? const Color(0xFF1A1A2E)
                                : (colorName == 'Blanc')
                                    ? const Color(0xFFE5E7EB)
                                    : Colors.transparent,
                            width: sel ? 2.5 : 1.5,
                          ),
                          boxShadow: sel
                              ? [
                                  BoxShadow(
                                    color: colorVal.withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : [],
                        ),
                        child: sel
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: colorName == 'Blanc' || colorName == 'Jaune'
                                    ? const Color(0xFF1A1A2E)
                                    : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // ─── MÉTÉO ──────────────────────────────────
              Row(
                children: [
                  Text(
                    'MÉTÉO ADAPTÉE',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9CA3AF),
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: clothingMeteo.map((meteo) {
                  final selected = _selectedMeteo.contains(meteo);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _selectedMeteo.remove(meteo);
                        } else {
                          _selectedMeteo.add(meteo);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFF1A1A2E) : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getMeteoIcon(meteo),
                            size: 18,
                            color: selected ? Colors.white : const Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            meteo,
                            style: GoogleFonts.outfit(
                              color: selected ? Colors.white : const Color(0xFF374151),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // ─── Bouton Ajouter ───────────────────────
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: const Color(0xFF1A1A2E).withValues(alpha: 0.3),
                  ),
                  child: Text(
                    'Ajouter au dressing',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Dialog source image ──────────────────────────────
  Future<void> _showImageSourceDialog() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Choisir une source',
                style: GoogleFonts.outfit(
                  fontSize: 18, fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              _SourceTile(
                icon: Icons.camera_alt_outlined,
                label: 'Prendre une photo',
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              const SizedBox(height: 10),
              _SourceTile(
                icon: Icons.photo_library_outlined,
                label: 'Choisir dans la galerie',
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (source != null) await _pickImage(source);
  }

                      Future<void> _pickImage(ImageSource source) async {
                        try {
                          final XFile? image = await _picker.pickImage(
                            source: source,
                            maxWidth: 1200,
                            maxHeight: 1200,
                            imageQuality: 85,
                          );

                          if (image == null) return;

                          setState(() {
                            _isProcessingImage = true;
                            _processingMessage = 'Détourage en cours...';
                          });

                          final bytes = await File(image.path).readAsBytes();
                          Uint8List finalBytes = bytes;

                          if (_enableBackgroundRemoval) {
                            print('🚀 Envoi vers remove.bg...');
                            try {
                              finalBytes = await _removeBackgroundWithRemoveBg(bytes);
                              print('✅ Détourage remove.bg réussi');
                            } catch (e) {
                              print('⚠️ remove.bg a échoué → image originale utilisée : $e');
                              // On garde l'image originale sans planter
                            }
                          }

                          // Sauvegarde
                          final tempDir = await getTemporaryDirectory();
                          final processedFile = File(
                            '${tempDir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.png',
                          );
                          await processedFile.writeAsBytes(finalBytes);

                          setState(() {
                            _selectedImagePath = processedFile.path;
                            _processingMessage = 'IA en cours d\'analyse...';
                            // _isProcessingImage reste true pendant l'analyse IA
                          });

                          // ── Analyse IA ──────────────────────────────────────
                          final aiResult = await ImageRecognitionService.analyzeImage(processedFile);

                          bool anyApplied = false;
                          if (aiResult != null) {
                            final name = aiResult['name'];
                            final cat = aiResult['category'];
                            final col = aiResult['color'];
                            final validName = name != null && name.isNotEmpty;
                            final validCat = cat != null && cat.isNotEmpty && _categories.contains(cat);
                            final validCol = col != null && col.isNotEmpty && _colors.contains(col);
                            anyApplied = validCat || validCol;
                            if (validName) {
                              _nameController.text = name;
                            }
                            setState(() {
                              if (validCat) {
                                _selectedCategory    = cat;
                                _categoryAutoFilled  = true;
                              }
                              if (validCol) {
                                _selectedColor   = col;
                                _colorAutoFilled = true;
                              }
                            });
                          }

                          if (!anyApplied && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("L'IA n'a pas pu identifier ce vêtement."),
                              ),
                            );
                          }

                          setState(() => _isProcessingImage = false);

                        } catch (e) {
                          setState(() => _isProcessingImage = false);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Photo traitée (fond original conservé)"),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        }
                      }
                    Future<Uint8List> _removeBackgroundWithRemoveBg(Uint8List imageBytes) async {
                        if (_removeBgApiKey.isEmpty) {
                          throw Exception('Clé API remove.bg non configurée');
                        }

                        final request = http.MultipartRequest(
                          'POST',
                          Uri.parse('https://api.remove.bg/v1.0/removebg'),
                        );

                        request.headers['X-Api-Key'] = _removeBgApiKey;

                        request.files.add(http.MultipartFile.fromBytes(
                          'image_file',
                          imageBytes,
                          filename: 'image.jpg',
                        ));

                        request.fields['size'] = 'auto';

                        final response = await request.send();
                        final responseData = await response.stream.toBytes();

                        if (response.statusCode == 200) {
                          return responseData;
                        } else {
                          throw Exception('remove.bg error: ${response.statusCode}');
                        }
                      }
}

// ── Tile pour le sélecteur de source ─────────────────────
class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF1A1A2E), size: 22),
            const SizedBox(width: 14),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111111),
              ),
            ),
          ],
        ),
      ),
    );
  }
}