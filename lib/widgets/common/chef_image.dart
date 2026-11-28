import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/resolved_image.dart';
import '../../services/image_generation_service.dart';
import '../../theme/chef_theme.dart';

/// Displays an AI-generated culinary image from [ImageGenerationService],
/// showing a styled culinary placeholder while generating or when unavailable
/// (e.g. before Step 5 is wired).
class ChefImage extends StatefulWidget {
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

  @override
  State<ChefImage> createState() => _ChefImageState();
}

class _ChefImageState extends State<ChefImage> {
  static final ValueNotifier<ResolvedImage> _unavailableFallback = ValueNotifier<ResolvedImage>(
    const ResolvedImage.unavailable(''),
  );

  ImageGenerationService? _service;
  ValueListenable<ResolvedImage> _listenable = _unavailableFallback;

  ImageGenerationService? _resolveService() {
    if (widget.imageService != null) return widget.imageService;
    try {
      return context.read<ImageGenerationService>();
    } catch (_) {
      return null;
    }
  }

  void _bindImage() {
    final service = _resolveService();
    _service = service;
    _listenable = service != null
        ? service.watchImage(widget.query, category: widget.category)
        : _unavailableFallback;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = _resolveService();
    if (_service != next || identical(_listenable, _unavailableFallback)) {
      _bindImage();
    }
  }

  @override
  void didUpdateWidget(covariant ChefImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query ||
        oldWidget.category != widget.category ||
        oldWidget.imageService != widget.imageService) {
      _bindImage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        height: widget.height,
        width: widget.width,
        child: ValueListenableBuilder<ResolvedImage>(
          valueListenable: _listenable,
          builder: (context, resolved, _) {
            if (resolved.hasVisual) {
              return Image.memory(
                resolved.bytes!,
                fit: widget.fit,
                width: widget.width,
                height: widget.height,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) =>
                    _Placeholder(category: widget.category, label: widget.query),
              );
            }
            return _Placeholder(category: widget.category, label: widget.query);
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
