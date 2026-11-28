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

    test('returns null when query is empty or Firebase is uninitialized', () async {
      final service = ImageGenerationService();
      expect(await service.getImage('   '), isNull);
      expect(await service.getImage('Bacalhau no Forno'), isNull);
      service.dispose();
    });
  });
}
