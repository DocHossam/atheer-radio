import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class MediaArtwork extends StatelessWidget {
  final String imageUrl;
  final String fallbackLabel;
  final double size;
  final double borderRadius;
  final IconData fallbackIcon;
  final List<Color>? gradientColors;
  final String? category;
  final bool showBorder;

  const MediaArtwork({
    super.key,
    required this.imageUrl,
    required this.fallbackLabel,
    this.size = 56,
    this.borderRadius = 14,
    this.fallbackIcon = Icons.radio_rounded,
    this.gradientColors,
    this.category,
    this.showBorder = true,
  });

  List<Color> _pickGradient(String seed) {
    if (gradientColors != null && gradientColors!.length >= 2) {
      return gradientColors!;
    }
    if (category != null && category!.isNotEmpty && category != 'all') {
      return AppColors.categoryGradient(category!);
    }
    const palettes = [
      [Color(0xFFFF6B35), Color(0xFFD63E6C)],
      [Color(0xFF00C9A7), Color(0xFF0B7285)],
      [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      [Color(0xFFF59E0B), Color(0xFFEA580C)],
      [Color(0xFF0EA5E9), Color(0xFF2563EB)],
      [Color(0xFFEC4899), Color(0xFF9333EA)],
      [Color(0xFF10B981), Color(0xFF047857)],
    ];
    final idx = seed.codeUnits.fold<int>(0, (a, b) => a + b) % palettes.length;
    return palettes[idx];
  }

  Widget _fallback() {
    final colors = _pickGradient(fallbackLabel);
    final trimmed = fallbackLabel.trim();
    final initial = trimmed.isNotEmpty ? trimmed.characters.first.toUpperCase() : '';
    final iconToShow = (category != null && category!.isNotEmpty && fallbackIcon == Icons.radio_rounded)
        ? AppColors.categoryIcon(category!)
        : fallbackIcon;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder
            ? Border.all(color: Colors.white.withValues(alpha: 0.16), width: 1)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft sheen highlight in top corner
          Positioned(
            top: -size * 0.28,
            right: -size * 0.28,
            child: Container(
              width: size * 0.85,
              height: size * 0.85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          // Decorative subtle wave ring for large artworks
          if (size >= 100)
            Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1.5,
                ),
              ),
            ),
          // Center icon / monogram
          if (initial.isNotEmpty && size >= 64)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  iconToShow,
                  color: Colors.white.withValues(alpha: 0.95),
                  size: size * 0.34,
                ),
                SizedBox(height: size * 0.03),
                Text(
                  initial,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w900,
                    fontSize: size * 0.19,
                    height: 1.0,
                  ),
                ),
              ],
            )
          else
            Icon(
              iconToShow,
              color: Colors.white.withValues(alpha: 0.95),
              size: size * 0.44,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty || !trimmed.startsWith('http')) {
      return _fallback();
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder
            ? Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: CachedNetworkImage(
        imageUrl: trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (_, _) => _fallback(),
        errorWidget: (_, _, _) => _fallback(),
      ),
    );
  }
}
