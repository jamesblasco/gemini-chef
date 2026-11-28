import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/image_generation_service.dart';
import '../../theme/chef_theme.dart';

/// Displays an AI-generated culinary image from [ImageGenerationService],
/// falling back to a styled culinary placeholder while loading or unavailable.
class ChefImage extends StatelessWidget {
  const ChefImage({
    super.key,
    required this.query,
    this.category = 'food',
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.imageService,
  });

  final String query;
  final String category;
  final BorderRadius borderRadius;
  final double? height;
  final double? width;
  final BoxFit fit;
  final ImageGenerationService? imageService;

  ImageGenerationService? _resolveService(BuildContext context) {
    if (imageService != null) return imageService;
    try {
      return context.read<ImageGenerationService>();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = _resolveService(context);
    final placeholder = _Placeholder(category: category, label: query);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: width,
        child: service == null
            ? placeholder
            : FutureBuilder<Uint8List?>(
                future: service.getImage(query, category: category),
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes == null || bytes.isEmpty) return placeholder;
                  return Image.memory(
                    bytes,
                    fit: fit,
                    width: width,
                    height: height,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => placeholder,
                  );
                },
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.category, required this.label});

  final String category;
  final String label;

  IconData get _icon => switch (category) {
    'ingredient' => Icons.eco_rounded,
    'technique' => Icons.content_cut_rounded,
    _ => Icons.restaurant_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 88 || constraints.maxWidth < 96;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.surfaceContainerHighest, colors.surfaceContainer],
            ),
          ),
          alignment: Alignment.center,
          padding: EdgeInsets.all(compact ? 6 : 12),
          child: compact
              ? Icon(_icon, size: 22, color: colors.primary)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Icon(_icon, size: 28, color: colors.primary),
                    if (label.isNotEmpty)
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodySmall,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
