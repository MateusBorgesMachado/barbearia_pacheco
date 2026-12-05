const int avatarMaxBytes = 2 * 1024 * 1024;
const int logoMaxBytes = 2 * 1024 * 1024;
const int backgroundMaxBytes = 5 * 1024 * 1024;

const allowedImageMimeTypes = {'image/jpeg', 'image/png', 'image/webp'};

class MediaUploadException implements Exception {
  final String message;

  const MediaUploadException(this.message);

  @override
  String toString() => message;
}

void validateGalleryImage({
  required int byteLength,
  required String mimeType,
  required int maxBytes,
  required String label,
}) {
  if (!allowedImageMimeTypes.contains(mimeType)) {
    throw const MediaUploadException('Use uma imagem JPG, PNG ou WEBP.');
  }
  if (byteLength <= 0) {
    throw const MediaUploadException('A imagem selecionada está vazia.');
  }
  if (byteLength > maxBytes) {
    final megabytes = maxBytes / (1024 * 1024);
    final shown = megabytes == megabytes.roundToDouble()
        ? megabytes.toStringAsFixed(0)
        : megabytes.toStringAsFixed(1);
    throw MediaUploadException('$label deve ter no máximo $shown MB.');
  }
}
