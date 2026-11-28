import 'package:chef_gemini/models/resolved_image.dart';
import 'package:chef_gemini/services/image_generation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ImageGenerationService', () {
    test('buildImagePrompt tailors prompt by category', () {
      expect(
        ImageGenerationService.buildImagePrompt('Julienne cut', category: 'technique'),
        contains('cutting board'),
      );
      expect(
        ImageGenerationService.buildImagePrompt('desalted cod', category: 'ingredient'),
        contains('matte slate'),
      );
      expect(
        ImageGenerationService.buildImagePrompt('Bacalhau no Forno', category: 'recipe'),
        contains('editorial food photography'),
      );
    });

    test('returns unavailable when query is empty or Firebase is uninitialized', () async {
      final service = ImageGenerationService();
      final empty = await service.generateImage('   ');
      expect(empty.source, ResolvedImageSource.unavailable);

      final uninitialized = await service.generateImage('Bacalhau no Forno');
      expect(uninitialized.source, ResolvedImageSource.unavailable);
      service.dispose();
    });
  });
}
