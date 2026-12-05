import 'package:image_picker/image_picker.dart';

import 'gallery_image.dart';

class DeviceGalleryImagePicker implements GalleryImagePicker {
  final ImagePicker _picker;

  DeviceGalleryImagePicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  @override
  Future<GalleryImage?> pick() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    return GalleryImage(bytes: bytes, mimeType: mimeTypeForImage(file));
  }
}

String mimeTypeForImage(XFile file) {
  final declared = file.mimeType?.toLowerCase();
  if (declared == 'image/jpg' || declared == 'image/jpeg') return 'image/jpeg';
  if (declared == 'image/png' || declared == 'image/webp') return declared!;

  final name = file.name.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}
