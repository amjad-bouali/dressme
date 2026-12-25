import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../providers/dressing_provider.dart';

class ClothingDetailPage extends StatefulWidget {
  final ClothingItem item;

  const ClothingDetailPage({super.key, required this.item});

  @override
  State<ClothingDetailPage> createState() => _ClothingDetailPageState();
}

class _ClothingDetailPageState extends State<ClothingDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _infoController;
  late Animation<double> _infoFade;
  late Animation<double> _infoSlide;

  @override
  void initState() {
    super.initState();
    _infoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _infoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _infoController, curve: Curves.easeIn),
    );
    _infoSlide = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(parent: _infoController, curve: Curves.easeOutCubic),
    );
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) _infoController.forward();
    });
  }

  @override
  void dispose() {
    _infoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On récupère la version la plus à jour depuis le provider (pour que l’UI
    // se mette à jour quand on bascule propre/sale)
    final providerItem =
        context.select<DressingProvider, ClothingItem?>((p) {
      try {
        return p.items.firstWhere((e) => e.id == widget.item.id);
      } catch (_) {
        return null;
      }
    });

    final item = providerItem ?? widget.item;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
              child: CircleAvatar(
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Color(0xFF1A1A2E)),
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Retour',
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Supprimer ce vêtement ?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                          content: Text('Cette action est irréversible.', style: GoogleFonts.outfit()),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text('Annuler', style: GoogleFonts.outfit(color: Colors.grey)),
                            ),
                            FilledButton(
                              onPressed: () {
                                context.read<DressingProvider>().removeClothing(item.id);
                                Navigator.pop(ctx);
                                Navigator.pop(context);
                              },
                              style: FilledButton.styleFrom(backgroundColor: Colors.red),
                              child: Text('Supprimer', style: GoogleFonts.outfit(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                    tooltip: 'Supprimer',
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Hero(
                tag: 'clothing_image_${item.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: const Color(0xFFF0F0F5),
                      child: item.imagePath != null
                          ? (item.imagePath!.startsWith('assets/')
                              // Image venant du dressing démo (asset)
                              ? Image.asset(
                                  item.imagePath!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.broken_image_rounded,
                                        size: 80, color: Colors.grey),
                                  ),
                                )
                              // Image normale (prise avec l'appareil)
                              : Image.file(
                                  File(item.imagePath!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.broken_image_rounded,
                                        size: 80, color: Colors.grey),
                                  ),
                                ))
                          : const Center(
                              child: Icon(
                                Icons.checkroom_rounded,
                                size: 100,
                                color: Color(0xFFBBBBCC),
                              ),
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 140,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.45),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: AnimatedBuilder(
              animation: _infoController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _infoSlide.value),
                  child: Opacity(opacity: _infoFade.value, child: child),
                );
              },
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.outfit(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF111111),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _InfoTag(
                            icon: Icons.category_outlined, text: item.category),
                        _InfoTag(icon: Icons.palette_outlined, text: item.color),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFE5E7EB),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Détails du vêtement',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9CA3AF),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(label: 'Catégorie', value: item.category),
                    const SizedBox(height: 8),
                    _DetailRow(label: 'Couleur', value: item.color),

                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: SwitchListTile.adaptive(
                        value: item.isDirty,
                        onChanged: (value) {
                          context
                              .read<DressingProvider>()
                              .setDirty(item.id, value);
                        },
                        title: Text(
                          'Vêtement sale',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                        subtitle: Text(
                          item.isDirty
                              ? 'Ce vêtement est dans le panier à linge.'
                              : 'Ce vêtement est propre.',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        activeColor: const Color(0xFF1A1A2E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1A1A2E)),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A2E),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111111),
          ),
        ),
      ],
    );
  }
}