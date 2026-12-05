import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';
import 'image_rules.dart';
import 'media_repository.dart';

class SupabaseMediaRepository implements MediaRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<ShopBranding> fetchBranding() async {
    final row = await _client
        .from('shop_settings')
        .select('logo_url, background_url')
        .eq('id', 1)
        .maybeSingle();
    if (row == null) return const ShopBranding();
    return ShopBranding(
      logoUrl: row['logo_url'] as String?,
      backgroundUrl: row['background_url'] as String?,
    );
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    validateGalleryImage(
      byteLength: bytes.length,
      mimeType: mimeType,
      maxBytes: avatarMaxBytes,
      label: 'A foto de perfil',
    );
    final url = await _upload(
      bucket: 'avatars',
      path: '$userId/avatar',
      bytes: bytes,
      mimeType: mimeType,
    );
    await _client.from('users').update({'avatar_url': url}).eq('id', userId);
    return url;
  }

  @override
  Future<ShopBranding> uploadLogo({
    required Uint8List bytes,
    required String mimeType,
  }) {
    return _uploadBranding(
      bytes: bytes,
      mimeType: mimeType,
      path: 'logo',
      column: 'logo_url',
      maxBytes: logoMaxBytes,
      label: 'A logo',
    );
  }

  @override
  Future<ShopBranding> uploadBackground({
    required Uint8List bytes,
    required String mimeType,
  }) {
    return _uploadBranding(
      bytes: bytes,
      mimeType: mimeType,
      path: 'background',
      column: 'background_url',
      maxBytes: backgroundMaxBytes,
      label: 'A foto de fundo',
    );
  }

  Future<ShopBranding> _uploadBranding({
    required Uint8List bytes,
    required String mimeType,
    required String path,
    required String column,
    required int maxBytes,
    required String label,
  }) async {
    validateGalleryImage(
      byteLength: bytes.length,
      mimeType: mimeType,
      maxBytes: maxBytes,
      label: label,
    );
    final url = await _upload(
      bucket: 'branding',
      path: path,
      bytes: bytes,
      mimeType: mimeType,
    );
    final row = await _client
        .from('shop_settings')
        .update({
          column: url,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', 1)
        .select('logo_url, background_url')
        .maybeSingle();
    if (row == null) {
      throw const MediaUploadException('Não foi possível salvar a imagem.');
    }
    return ShopBranding(
      logoUrl: row['logo_url'] as String?,
      backgroundUrl: row['background_url'] as String?,
    );
  }

  Future<String> _upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    try {
      await _client.storage
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: mimeType,
              cacheControl: '3600',
            ),
          );
    } on StorageException {
      throw const MediaUploadException('Não foi possível enviar a imagem.');
    }
    final publicUrl = _client.storage.from(bucket).getPublicUrl(path);
    final version = DateTime.now().millisecondsSinceEpoch;
    return '$publicUrl?v=$version';
  }
}
