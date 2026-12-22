import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class MediaArtwork extends StatelessWidget {
  final String imageUrl;
  final String fallbackLabel;
  final double size;
  final double borderRadius;
  final IconData fallbackIcon;
  final List<Color>? gradientColors;

  const MediaArtwork({
    super.key,
    required this.imageUrl,
    required this.fallbackLabel,
    this.size = 56,
    this.borderRadius = 14,
    this.fallbackIcon = Icons.radio_rounded,
    this.gradientColors,
  });

  List<Color> _pickGradient(String seed) {
    if (gradientColors != null && gradientColors!.length >= 2) {
      return gradientColors!;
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
      ),
      alignment: Alignment.center,
      child: initial.isNotEmpty && size >= 44
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(fallbackIcon, color: Colors.white.withValues(alpha: 0.92), size: size * 0.36),
                if (size >= 64) ...[
                  const SizedBox(height: 2),
                  Text(
                    initial,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.2,
                      height: 1.0,
                    ),
                  ),
                ],
              ],
            )
          : Icon(fallbackIcon, color: Colors.white, size: size * 0.45),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty || !trimmed.startsWith('http')) {
      return _fallback();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CachedNetworkImage(
        imageUrl: trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => _fallback(),
        errorWidget: (_, _, _) => _fallback(),
      ),
    );
  }
}
