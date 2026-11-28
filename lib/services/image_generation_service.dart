import 'dart:async';
import 'dart:developer' as dev;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/resolved_image.dart';

/// Generates and caches culinary images using Firebase AI Logic
/// (`gemini-3.1-flash-lite-image`).
class ImageGenerationService {
  ImageGenerationService({this.imageModelName = 'gemini-3.1-flash-lite-image'});

  final String imageModelName;

  final Map<String, ValueNotifier<ResolvedImage>> _cache = {};
  final Map<String, Future<ResolvedImage>> _inflight = {};
  GenerativeModel? _imageModel;
  bool _quotaExhausted = false;

  bool get isQuotaExhausted => _quotaExhausted;

  String _cacheKey(String query, String category) =>
      '${category.toLowerCase()}::${query.trim().toLowerCase()}';

  /// Returns a cached [ValueListenable] for [query] and starts AI image
  /// generation asynchronously if not yet resolved.
  ValueListenable<ResolvedImage> watchImage(String query, {String category = 'food'}) {
    final trimmed = query.trim();
    final key = _cacheKey(trimmed, category);
    final notifier = _cache.putIfAbsent(
      key,
      () => ValueNotifier<ResolvedImage>(ResolvedImage.loading(trimmed)),
    );
    if (notifier.value.source == ResolvedImageSource.loading && trimmed.isNotEmpty) {
      unawaited(generateImage(trimmed, category: category));
    }
    return notifier;
  }

  /// Triggers background generation/caching for a culinary [query].
  void preloadImage(String query, {required String category}) {
    watchImage(query, category: category);
  }

  /// Generates a culinary image for [query] using `gemini-3.1-flash-lite-image`.
  Future<ResolvedImage> generateImage(String query, {String category = 'food'}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future.value(const ResolvedImage.unavailable(''));
    }

    final key = _cacheKey(trimmed, category);
    final notifier = _cache.putIfAbsent(
      key,
      () => ValueNotifier<ResolvedImage>(ResolvedImage.loading(trimmed)),
    );

    if (notifier.value.source != ResolvedImageSource.loading &&
        notifier.value.source != ResolvedImageSource.unavailable) {
      return Future.value(notifier.value);
    }

    return _inflight.putIfAbsent(key, () async {
      try {
        final generated = await _callImageModel(trimmed, category: category);
        final result = generated ?? ResolvedImage.unavailable(trimmed);
        notifier.value = result;
        return result;
      } finally {
        _inflight.remove(key);
      }
    });
  }

  GenerativeModel? _getImageModel() {
    if (_imageModel != null) return _imageModel;
    if (Firebase.apps.isEmpty) return null;
    _imageModel = FirebaseAI.googleAI(useLimitedUseAppCheckTokens: true).generativeModel(
      model: imageModelName,
      generationConfig: GenerationConfig(
        responseModalities: [ResponseModalities.image, ResponseModalities.text],
      ),
    );
    return _imageModel;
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

  Future<ResolvedImage?> _callImageModel(String query, {required String category}) async {
    if (_quotaExhausted) return null;
    final model = _getImageModel();
    if (model == null) return null;

    try {
      final prompt = buildImagePrompt(query, category: category);
      final response = await model.generateContent([Content.text(prompt)]);
      final inlinePart = response.inlineDataParts
          .where((part) => part.mimeType.startsWith('image/'))
          .firstOrNull;
      if (inlinePart != null && inlinePart.bytes.isNotEmpty) {
        return ResolvedImage(
          query: query,
          source: ResolvedImageSource.aiGenerated,
          bytes: inlinePart.bytes,
        );
      }
    } catch (e, st) {
      final msg = e.toString();
      if (msg.contains('limit: 0') ||
          msg.contains('RESOURCE_EXHAUSTED') ||
          msg.contains('quota') ||
          msg.contains('no longer available')) {
        _quotaExhausted = true;
      }
      dev.log('AI image generation failed for "$query"', error: e, stackTrace: st);
    }
    return null;
  }

  void dispose() {
    for (final notifier in _cache.values) {
      notifier.dispose();
    }
    _cache.clear();
    _inflight.clear();
  }
}
