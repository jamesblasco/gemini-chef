import 'dart:typed_data';

/// Status of an AI-generated culinary image.
enum ResolvedImageSource { loading, aiGenerated, unavailable }

/// Result of generating a culinary image with Firebase AI Logic.
class ResolvedImage {
  const ResolvedImage({
    required this.query,
    required this.source,
    this.bytes,
  });

  const ResolvedImage.loading(String query)
    : this(query: query, source: ResolvedImageSource.loading);

  const ResolvedImage.unavailable(String query)
    : this(query: query, source: ResolvedImageSource.unavailable);

  final String query;
  final ResolvedImageSource source;
  final Uint8List? bytes;

  bool get hasVisual => bytes != null && bytes!.isNotEmpty;
}
