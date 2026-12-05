class ShopBranding {
  final String? logoUrl;
  final String? backgroundUrl;

  const ShopBranding({this.logoUrl, this.backgroundUrl});

  bool get hasLogo => logoUrl != null && logoUrl!.isNotEmpty;
  bool get hasBackground => backgroundUrl != null && backgroundUrl!.isNotEmpty;

  ShopBranding copyWith({String? logoUrl, String? backgroundUrl}) {
    return ShopBranding(
      logoUrl: logoUrl ?? this.logoUrl,
      backgroundUrl: backgroundUrl ?? this.backgroundUrl,
    );
  }
}
