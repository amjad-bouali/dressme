import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/clothing_item.dart';
import '../providers/dressing_provider.dart';
import '../services/outfit_generator.dart';
import '../filter/filters_bottom_sheet.dart';
import '../filter/clothing_filters.dart';

class GeneratePage extends StatefulWidget {
  const GeneratePage({super.key});

  @override
  State<GeneratePage> createState() => _GeneratePageState();
}

class _GeneratePageState extends State<GeneratePage>
    with TickerProviderStateMixin {
  bool _isGenerating = false;
  List<ClothingItem> _generatedOutfit = [];

  // Pulsation du bouton (idle)
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;

  // Shimmer sur le bouton
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  // Controllers des 3 cartes flip
  final List<AnimationController> _flipControllers = [];
  final List<Animation<double>> _flipAnims = [];

  @override
  void initState() {
    super.initState();

    // Pulsation idle
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Shimmer
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    for (final c in _flipControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // Crée / recrée les flip controllers selon le nombre d'items générés
  void _initFlipControllers(int count) {
    for (final c in _flipControllers) {
      c.dispose();
    }
    _flipControllers.clear();
    _flipAnims.clear();

    for (int i = 0; i < count; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      );
      final anim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOutBack),
      );
      _flipControllers.add(ctrl);
      _flipAnims.add(anim);
    }
  }

  Future<void> _generateOutfit() async {
    final provider = context.read<DressingProvider>();
    final items = provider.items;

    setState(() {
      _isGenerating = true;
      _generatedOutfit.clear();
    });

    _pulseController.stop();

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    // ── Délégation à l'algorithme IA / déterministe ───────────
    final List<ClothingItem>? newOutfit = await OutfitGenerator.generateOutfit(
      items, 
      filters: provider.generatorFilters,
    );
    if (!mounted) return;

    if (newOutfit == null) {
      // Pas assez de vêtements propres : on remet l'état initial et on alerte.
      setState(() {
        _isGenerating = false;
      });


      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Pas assez de vêtements propres pour créer un outfit !',
          ),
          backgroundColor: const Color(0xFF1A1A2E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    _initFlipControllers(newOutfit.length);

    setState(() {
      _isGenerating = false;
      _generatedOutfit = newOutfit;
    });

    _pulseController.repeat(reverse: true);

    // Flip en cascade avec stagger 200ms
    for (int i = 0; i < _flipControllers.length; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
      _flipControllers[i].forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F8FF), Color(0xFFEEEEF9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header ───────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Votre tenue\ndu jour',
                          style: GoogleFonts.outfit(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF111111),
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Générée pour vous',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                    Consumer<DressingProvider>(
                      builder: (context, provider, child) {
                        final hasFilters = provider.generatorFilters.hasActiveFilters;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.tune_rounded),
                                color: const Color(0xFF1A1A2E),
                                onPressed: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (ctx) => const FiltersBottomSheet(isForGenerator: true),
                                  );
                                },
                              ),
                            ),
                            if (hasFilters)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE63946),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ─── Bouton Générer ───────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ScaleTransition(
                  scale: _pulseScale,
                  child: GestureDetector(
                    onTap: _isGenerating ? null : _generateOutfit,
                    child: AnimatedBuilder(
                      animation: _shimmerAnim,
                      builder: (context, child) {
                        return Container(
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: LinearGradient(
                              begin: Alignment(-1.0 + _shimmerAnim.value * 2,
                                  -0.5),
                              end: Alignment(
                                  1.0 + _shimmerAnim.value * 2, 0.5),
                              colors: const [
                                Color(0xFF1A1A2E),
                                Color(0xFF2D2D5E),
                                Color(0xFF3D3D7A),
                                Color(0xFF2D2D5E),
                                Color(0xFF1A1A2E),
                              ],
                              stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1A1A2E).withValues(alpha: 0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _isGenerating
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome_rounded,
                                  color: Colors.white, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            _isGenerating
                                ? 'Création en cours...'
                                : 'Générer mon outfit',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Séparateur doré ──────────────────────
              if (_generatedOutfit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(1),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFD4AF37), Color(0xFFF7E98E)],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Ta sélection',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD4AF37),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // ─── Liste / État vide ────────────────────
              Expanded(
                child: _generatedOutfit.isEmpty && !_isGenerating
                    ? _buildEmptyState()
                    : _buildOutfitCards(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style_outlined,
              size: 96, color: const Color(0xFFDDDDE8)),
          const SizedBox(height: 20),
          Text(
            'Appuie sur le bouton\npour découvrir ta tenue',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 18,
              color: const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutfitCards() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      itemCount: _generatedOutfit.length,
      itemBuilder: (context, index) {
        if (index >= _flipAnims.length) return const SizedBox.shrink();
        final item = _generatedOutfit[index];
        final anim = _flipAnims[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AnimatedBuilder(
            animation: anim,
            builder: (context, child) {
              final value = anim.value;
              // Simulation d'un flip : 0→0.5 montre le "dos", 0.5→1 montre le "face"
              final isFront = value >= 0.5;
              final angle = isFront
                  ? (value - 0.5) * pi  // 0 → pi/2 (face)
                  : (0.5 - value) * pi; // pi/2 → 0 (dos)

              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // perspective
                  ..rotateX(isFront ? 0 : angle),
                alignment: Alignment.center,
                child: isFront
                    ? _buildCard(item)
                    : _buildCardBack(),
              );
            },
          ),
        );
      },
    );
  }

  // ─── Face de la carte (vêtement) ──────────────────────
  Widget _buildCard(ClothingItem item) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              bottomLeft: Radius.circular(24),
            ),
            child: Container(
              width: 110,
              height: 120,
              color: const Color(0xFFF0F0F5),
              child: item.imagePath != null
                  ? (item.imagePath!.startsWith('assets/')
                      // ← Image venant du dressing démo (asset)
                      ? Image.asset(
                          item.imagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Center(
                            child: Icon(Icons.broken_image_rounded,
                                size: 42, color: Colors.grey),
                          ),
                        )
                      // ← Image normale prise avec l'appareil
                      : Image.file(
                          File(item.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Center(
                            child: Icon(Icons.broken_image_rounded,
                                size: 42, color: Colors.grey),
                          ),
                        ))
                  : const Center(
                      child: Icon(Icons.checkroom_rounded,
                          size: 42, color: Color(0xFFBBBBCC)),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Label catégorie
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.category,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A2E),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111111),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item.color,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  // ─── Dos de la carte (placeholder shimmer) ─────────────
  Widget _buildCardBack() {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (context, _) {
        return Container(
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin:
                  Alignment(-1.5 + _shimmerAnim.value * 3, 0),
              end:
                  Alignment(1.5 + _shimmerAnim.value * 3, 0),
              colors: const [
                Color(0xFFE8E8F0),
                Color(0xFFF3F3FA),
                Color(0xFFE8E8F0),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}