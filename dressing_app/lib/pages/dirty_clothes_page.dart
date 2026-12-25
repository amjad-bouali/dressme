import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/dressing_provider.dart';
import 'clothing_detail_page.dart';

class DirtyClothesPage extends StatelessWidget {
  const DirtyClothesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DressingProvider>();
    final dirtyItems = provider.dirtyItems;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Text(
          'Panier à linge',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF111111),
          ),
        ),
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
      ),
      body: dirtyItems.isEmpty
          ? _EmptyLaundryState(onBackToDressing: () => Navigator.pop(context))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: dirtyItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = dirtyItems[index];
                return _DirtyItemTile(itemId: item.id);
              },
            ),
    );
  }
}

class _DirtyItemTile extends StatelessWidget {
  final String itemId;

  const _DirtyItemTile({required this.itemId});

  Widget _buildImage(String? imagePath) {
    if (imagePath == null) {
      return const Icon(
        Icons.checkroom_rounded,
        size: 32,
        color: Color(0xFFBBBBCC),
      );
    }

    // Demo dressing uses assets paths
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.broken_image_rounded,
          size: 32,
          color: Colors.grey,
        ),
      );
    }

    // Normal photos are files
    return Image.file(
      File(imagePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(
        Icons.broken_image_rounded,
        size: 32,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DressingProvider>();

    final matches = provider.items.where((e) => e.id == itemId).toList();
    if (matches.isEmpty) return const SizedBox.shrink();

    final clothing = matches.first;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClothingDetailPage(item: clothing),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 64,
                  height: 64,
                  color: const Color(0xFFF0F0F5),
                  child: _buildImage(clothing.imagePath),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clothing.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111111),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${clothing.category} · ${clothing.color}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Marquer comme propre',
                onPressed: () {
                  context.read<DressingProvider>().setDirty(clothing.id, false);
                },
                icon: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLaundryState extends StatelessWidget {
  final VoidCallback onBackToDressing;

  const _EmptyLaundryState({required this.onBackToDressing});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_laundry_service_rounded,
                size: 90, color: Colors.grey[200]),
            const SizedBox(height: 18),
            Text(
              'Rien à laver',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111111),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Marque un vêtement comme sale\npour qu\'il apparaisse ici.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: onBackToDressing,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A2E),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: const Text('Retour au dressing'),
            ),
          ],
        ),
      ),
    );
  }
}