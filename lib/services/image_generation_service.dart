import 'dart:async';
import 'dart:developer' as dev;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Generates and caches culinary images using Firebase AI Logic
/// (`gemini-3.1-flash-lite-image`).
class ImageGenerationService {
  ImageGenerationService({this.imageModelName = 'gemini-3.1-flash-lite-image'});

  final String imageModelName;
  final Map<String, Future<Uint8List?>> _cache = {};
  GenerativeModel? _model;
  bool _quotaExhausted = false;

  /// Returns a cached [Future] of PNG/JPEG bytes for [query], starting
  /// generation once per `(category, query)` pair.
  Future<Uint8List?> getImage(String query, {String category = 'food'}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value(null);
    final key = '${category.toLowerCase()}::${trimmed.toLowerCase()}';
    return _cache.putIfAbsent(key, () => _generate(trimmed, category: category));
  }

  /// Warms the cache in the background for a culinary [query].
  void preloadImage(String query, {required String category}) {
    unawaited(getImage(query, category: category));
  }

  @visibleForTesting
  static String buildImagePrompt(String query, {required String category}) {
    return switch (category) {
      'technique' =>
        'Clean, bright editorial culinary instructional photograph accurately '
            'demonstrating: $query. Wooden cutting board or kitchen counter, '
            'overhead natural lighting, realistic detail, no text overlays.',
      'ingredient' =>
        'Studio food photography of $query isolated on a warm matte slate '
            'kitchen surface. Crisp realistic detail, soft natural lighting, '
            'no text or packaging.',
      'recipe' || 'dish' =>
        'Authentic, realistic editorial food photography of: $query. '
            'Follow every culinary detail and exclusion strictly. Natural '
            'daylight in a warm modern kitchen, shallow depth of field, '
            'no text or watermarks.',
      _ =>
        'Authentic, realistic editorial in-progress cooking photograph of: '
            '$query. Depict the exact cooking stage and cookware described, '
            'natural kitchen lighting, no text or watermarks.',
    };
  }

  Future<Uint8List?> _generate(String query, {required String category}) async {
    if (_quotaExhausted || Firebase.apps.isEmpty) return null;

    _model ??= FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(
      model: imageModelName,
      generationConfig: GenerationConfig(
        responseModalities: [ResponseModalities.image, ResponseModalities.text],
      ),
    );

    try {
      final prompt = buildImagePrompt(query, category: category);
      final response = await _model!.generateContent([Content.text(prompt)]);
      final part = response.inlineDataParts
          .where((p) => p.mimeType.startsWith('image/'))
          .firstOrNull;
      return (part != null && part.bytes.isNotEmpty) ? part.bytes : null;
    } catch (e, st) {
      final msg = e.toString();
      if (msg.contains('limit: 0') ||
          msg.contains('RESOURCE_EXHAUSTED') ||
          msg.contains('quota') ||
          msg.contains('no longer available')) {
        _quotaExhausted = true;
      }
      dev.log('AI image generation failed for "$query"', error: e, stackTrace: st);
      return null;
    }
  }

  void dispose() => _cache.clear();
}
