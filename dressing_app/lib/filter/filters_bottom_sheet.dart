import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/dressing_provider.dart';
import '../filter/clothing_filters.dart';
import '../filter/clothing_constants.dart';

class FiltersBottomSheet extends StatefulWidget {
  final bool isForGenerator;

  const FiltersBottomSheet({
    super.key,
    this.isForGenerator = false,
  });

  @override
  State<FiltersBottomSheet> createState() => _FiltersBottomSheetState();
}

class _FiltersBottomSheetState extends State<FiltersBottomSheet> {
  late Set<String> _tempCategories;
  late Set<String> _tempColors;
  late Set<String> _tempMeteo;

  @override
  void initState() {
    super.initState();
    final provider = context.read<DressingProvider>();
    final current = widget.isForGenerator ? provider.generatorFilters : provider.filters;
    _tempCategories = {...current.selectedCategories};
    _tempColors = {...current.selectedColors};
    _tempMeteo = {...current.selectedMeteo};
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Filtres",
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111111),
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _tempCategories.clear();
                        _tempColors.clear();
                        _tempMeteo.clear();
                      }),
                      child: Text(
                        "Réinitialiser",
                        style: GoogleFonts.outfit(color: Colors.grey[700]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () {
                        final newFilters = ClothingFilters()
                          ..selectedCategories.addAll(_tempCategories)
                          ..selectedColors.addAll(_tempColors)
                          ..selectedMeteo.addAll(_tempMeteo);
                        final provider = context.read<DressingProvider>();
                        if (widget.isForGenerator) {
                          provider.updateGeneratorFilters(newFilters);
                        } else {
                          provider.updateFilters(newFilters);
                        }
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A2E),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: const Text("Appliquer"),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.isForGenerator) ...[
                    _buildSectionTitle("Catégorie"),
                    Wrap(
                      spacing: 8,
                      runSpacing: 12,
                      children: clothingCategories.map((cat) {
                        final selected = _tempCategories.contains(cat);
                        return FilterChip(
                          label: Text(cat),
                          selected: selected,
                          selectedColor: const Color(0xFF1A1A2E),
                          checkmarkColor: Colors.white,
                          backgroundColor: const Color(0xFFE8E8F0),
                          // ────────────────────────────────────────────────
                          // Ajoute ces deux lignes pour enlever le petit v
                          showCheckmark: false,
                          // checkmarkColor: Colors.transparent,  // optionnel : sécurité supplémentaire
                          // ────────────────────────────────────────────────
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : const Color(0xFF1A1A2E),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (sel) => setState(() {
                            if (sel) {
                              _tempCategories.add(cat);
                            } else {
                              _tempCategories.remove(cat);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 36),
                  ],

                  _buildSectionTitle("Couleur"),
                    Wrap(
                      spacing: 12,
                      runSpacing: 16,
                      children: clothingColors.map((colorName) {
                        final selected = _tempColors.contains(colorName);
                        final baseColor = _getColorFromName(colorName);

                        // Couleur du contour quand sélectionné
                        Color? borderColor;
                        if (colorName == 'Blanc') {
                          borderColor = Colors.black;
                        } else if (colorName != 'Multicolore') {
                          borderColor = baseColor;
                        }
                        // Multicolore → borderColor reste null → on gère avec gradient

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selected
                                  ? _tempColors.remove(colorName)
                                  : _tempColors.add(colorName);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                            decoration: BoxDecoration(
                              color: selected ? baseColor.withOpacity(0.12) : null,
                              borderRadius: BorderRadius.circular(24),
                              border: selected
                                  ? Border.all(
                                      color: borderColor ?? Colors.transparent,
                                      width: 2.5,
                                    )
                                  : null,
                              gradient: selected && colorName == 'Multicolore'
                                  ? const SweepGradient(
                                      colors: [
                                        Colors.red,
                                        Colors.orange,
                                        Colors.yellow,
                                        Colors.green,
                                        Colors.cyan,
                                        Colors.blue,
                                        Colors.purple,
                                        Colors.red,
                                      ],
                                    )
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Le rond multicolore / coloré
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: colorName == 'Multicolore'
                                        ? const SweepGradient(
                                            colors: [
                                              Colors.red,
                                              Colors.orange,
                                              Colors.yellow,
                                              Colors.green,
                                              Colors.cyan,
                                              Colors.blue,
                                              Colors.purple,
                                              Colors.red,
                                            ],
                                          )
                                        : null,
                                    color: colorName != 'Multicolore' ? baseColor : null,
                                    border: colorName == 'Blanc' && selected
                                        ? Border.all(color: Colors.black, width: 1.5)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  colorName,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: selected ? const Color(0xFF111827) : const Color(0xFF4B5563),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 36),

                  _buildSectionTitle("Météo"),
                    Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: clothingMeteo.map((meteo) {
                        final selected = _tempMeteo.contains(meteo);
                        return FilterChip(
                          avatar: Icon(
                            _getMeteoIcon(meteo),
                            size: 18,
                            color: selected ? Colors.white : const Color(0xFF4B5563),
                          ),
                          label: Text(meteo),
                          selected: selected,
                          selectedColor: const Color(0xFF1A1A2E),
                          // ────────────────────────────────────────────────
                          // Lignes importantes : on désactive le checkmark
                          showCheckmark: false,
                          // ────────────────────────────────────────────────
                          backgroundColor: const Color(0xFFE8E8F0),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : const Color(0xFF1A1A2E),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (sel) => setState(() {
                            if (sel) {
                              _tempMeteo.add(meteo);
                            } else {
                              _tempMeteo.remove(meteo);
                            }
                          }),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: const Color(0xFF6B7280),
        ),
      ),
    );
  }

  Color _getColorFromName(String name) {
    const colorMap = {
      'Noir': Color(0xFF000000),
      'Blanc': Color(0xFFFFFFFF),
      'Gris': Color(0xFF9CA3AF),
      'Bleu': Color(0xFF3B82F6),
      'Rouge': Color(0xFFEF4444),
      'Vert': Color(0xFF10B981),
      'Jaune': Color(0xFFFBBF24),
      'Rose': Color(0xFFEC4899),
      'Beige': Color(0xFFD2B48C),
      'Marron': Color(0xFF8B4513),
      'Multicolore': Colors.transparent, // on peut laisser transparent ou gérer différemment
    };
    return colorMap[name] ?? Colors.grey;
  }

  IconData _getMeteoIcon(String condition) {
    switch (condition) {
      case 'Soleil':
        return Icons.wb_sunny_rounded;
      case 'Chaud':
        return Icons.thermostat_rounded; // ou Icons.local_fire_department si tu préfères
      case 'Pluie':
        return Icons.water_drop; // ou Icons.water_drop pour plus classique
      case 'Froid':
        return Icons.ac_unit_rounded;
      case 'Neige':
        return Icons.snowing;
      default:
        return Icons.cloud;
    }
  }
}