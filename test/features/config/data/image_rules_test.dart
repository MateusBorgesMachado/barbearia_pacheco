import 'package:barbearia_pacheco/features/config/data/image_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aceita jpg, png e webp dentro do limite', () {
    expect(
      () => validateGalleryImage(
        byteLength: 100,
        mimeType: 'image/jpeg',
        maxBytes: avatarMaxBytes,
        label: 'A foto de perfil',
      ),
      returnsNormally,
    );
    expect(
      () => validateGalleryImage(
        byteLength: logoMaxBytes,
        mimeType: 'image/png',
        maxBytes: logoMaxBytes,
        label: 'A logo',
      ),
      returnsNormally,
    );
  });

  test('recusa formato, arquivo vazio e imagem grande demais', () {
    expect(
      () => validateGalleryImage(
        byteLength: 10,
        mimeType: 'image/gif',
        maxBytes: avatarMaxBytes,
        label: 'A foto de perfil',
      ),
      throwsA(
        isA<MediaUploadException>().having(
          (error) => error.message,
          'message',
          'Use uma imagem JPG, PNG ou WEBP.',
        ),
      ),
    );
    expect(
      () => validateGalleryImage(
        byteLength: 0,
        mimeType: 'image/png',
        maxBytes: avatarMaxBytes,
        label: 'A foto de perfil',
      ),
      throwsA(isA<MediaUploadException>()),
    );
    expect(
      () => validateGalleryImage(
        byteLength: backgroundMaxBytes + 1,
        mimeType: 'image/webp',
        maxBytes: backgroundMaxBytes,
        label: 'A foto de fundo',
      ),
      throwsA(
        isA<MediaUploadException>().having(
          (error) => error.message,
          'message',
          'A foto de fundo deve ter no máximo 5 MB.',
        ),
      ),
    );
  });
}
