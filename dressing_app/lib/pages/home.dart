import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/dressing_provider.dart';
import '../widgets/add_clothing_bottom_sheet.dart';
import 'clothing_detail_page.dart';
import 'generate.dart';
import '../filter/clothing_constants.dart';
import '../filter/clothing_filters.dart';
import '../filter/filters_bottom_sheet.dart';
import 'dirty_clothes_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const AddClothingBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          DressingContent(),
          GeneratePage(),
        ],
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

    Widget _buildNavBar() {
      return BottomAppBar(
        color: Colors.white,
        elevation: 10,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Onglet Dressing
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _selectedIndex == 0 ? Icons.checkroom_rounded : Icons.checkroom_outlined,
                      color: _selectedIndex == 0 ? const Color(0xFF1A1A2E) : Colors.grey[600],
                      size: 28,
                    ),
                    Text(
                      'Dressing',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedIndex == 0 ? const Color(0xFF1A1A2E) : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              // Bouton + central (rond)
              // Bouton + central légèrement décalé à droite
              Padding(
                padding: const EdgeInsets.only(left: 18), // décale légèrement vers la droite
                child: GestureDetector(
                  onTap: _openAddSheet,
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A1A2E).withOpacity(0.35),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
              ),

              // Onglet Générateur
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _selectedIndex == 1 ? Icons.style_rounded : Icons.style_outlined,
                      color: _selectedIndex == 1 ? const Color(0xFF1A1A2E) : Colors.grey[600],
                      size: 28,
                    ),
                    Text(
                      'Générateur',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedIndex == 1 ? const Color(0xFF1A1A2E) : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
}

// ───────────────────────────────────────────────────────
//  DRESSING CONTENT
// ───────────────────────────────────────────────────────
class DressingContent extends StatefulWidget {
  const DressingContent({super.key});

  @override
  State<DressingContent> createState() => _DressingContentState();
}

class _DressingContentState extends State<DressingContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _listController;
  // Garde la longueur précédente pour ne lancer l'anim que sur de nouveaux items
  int _prevItemCount = 0;

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DressingProvider>();
    final items = provider.filteredItems;
    final dirtyCount = provider.dirtyItems.length;
    // Relancer la cascade si de nouveaux items ont été ajoutés
    if (items.length != _prevItemCount) {
      _prevItemCount = items.length;
      _listController
        ..reset()
        ..forward();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        toolbarHeight: 100,                    // ← On augmente la hauteur de l'en-tête
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        title: Padding(
          padding: const EdgeInsets.only(top: 25),   // ← Descend un peu le texte
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mon Dressing',
                style: GoogleFonts.outfit(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E8F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.length} pièce${items.length > 1 ? 's' : ''}',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Badge count
          Padding(
  padding: const EdgeInsets.only(right: 6),
  child: GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DirtyClothesPage(),
        ),
      );
    },
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E8F0),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Icon(
            Icons.local_laundry_service_rounded,
            size: 20,
            color: Color(0xFF1A1A2E),
          ),
        ),
        if (dirtyCount > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                dirtyCount.toString(),
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    ),
  ),
),


          IconButton(
              icon: const Icon(Icons.auto_awesome_rounded),
              tooltip: 'Charger dressing démo',
              onPressed: _loadDemoDressing,
          ),
          Padding(
              padding: const EdgeInsets.only(right: 12),
              child: OutlinedButton.icon(   // ou FilledButton.icon si tu veux rempli
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const FiltersBottomSheet(),
                  );
                },
                icon: const Icon(Icons.filter_list_rounded, size: 18),
                label: Text(
                  'Filtres',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1A1A2E),
                  side: const BorderSide(color: Color(0xFF1A1A2E), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: const Size(0, 36),
                ),
              ),
            ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: items.isEmpty ? _buildEmptyState() : _buildGrid(items),
      ),
    );
  }

    // ─── État vide ────────────────────────────────────────
    Widget _buildEmptyState() {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checkroom_rounded, size: 96, color: Colors.grey[200]),
            const SizedBox(height: 20),
            Text(
              'Ton dressing est vide',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111111),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoute ton premier vêtement\npour commencer',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  builder: (_) => const AddClothingBottomSheet(),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter un vêtement'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A2E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
          ],
        ),
      );
    }

  // ─── Grille d'items ───────────────────────────────────
  Widget _buildGrid(List<dynamic> items) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        // Animation stagger
        final double start = (index * 0.08).clamp(0.0, 0.7);
        final double end = (start + 0.4).clamp(0.0, 1.0);

        final slideAnim = Tween<double>(begin: 30.0, end: 0.0).animate(
          CurvedAnimation(
            parent: _listController,
            curve: Interval(start, end, curve: Curves.easeOutCubic),
          ),
        );
        final fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _listController,
            curve: Interval(start, end, curve: Curves.easeIn),
          ),
        );

        return AnimatedBuilder(
          animation: _listController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, slideAnim.value),
              child: Opacity(opacity: fadeAnim.value, child: child),
            );
          },
          child: _ClothingCard(item: item),
        );
      },
    );
  }
  void _loadDemoDressing() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Charger le dressing démo ?'),
        content: const Text(
          'Attention : cela va supprimer TOUT ton dressing actuel et le remplacer par un exemple complet.\n\nEs-tu sûr ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui, remplacer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<DressingProvider>().loadDemoDressing();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Dressing démo chargé !')),
      );
    }
  }
}

// ───────────────────────────────────────────────────────
//  CARTE VÊTEMENT
// ───────────────────────────────────────────────────────
class _ClothingCard extends StatelessWidget {
  final dynamic item;
  const _ClothingCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => ClothingDetailPage(item: item),
            transitionsBuilder: (context, anim, secondaryAnimation, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 350),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Hero
              Expanded(
                child: Hero(
                  tag: 'clothing_image_${item.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFF0F0F5),
                      child: item.imagePath != null
                          ? (item.imagePath!.startsWith('assets/')
                              ? Image.asset(
                                  item.imagePath!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.broken_image_rounded,
                                        size: 48, color: Colors.grey),
                                  ),
                                )
                              : Image.file(
                                  File(item.imagePath!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.broken_image_rounded,
                                        size: 48, color: Colors.grey),
                                  ),
                                ))
                          : const Center(
                              child: Icon(
                                Icons.checkroom_rounded,
                                size: 56,
                                color: Color(0xFFBBBBCC),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              

              // Infos
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111111),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.category} · ${item.color}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Category chip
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
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}