import 'dart:typed_data';

class GalleryImage {
  final Uint8List bytes;
  final String mimeType;

  const GalleryImage({required this.bytes, required this.mimeType});
}

abstract class GalleryImagePicker {
  Future<GalleryImage?> pick();
}
