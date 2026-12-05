import 'dart:typed_data';

import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';

abstract class MediaRepository {
  Future<ShopBranding> fetchBranding();

  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String mimeType,
  });

  Future<ShopBranding> uploadLogo({
    required Uint8List bytes,
    required String mimeType,
  });

  Future<ShopBranding> uploadBackground({
    required Uint8List bytes,
    required String mimeType,
  });
}
