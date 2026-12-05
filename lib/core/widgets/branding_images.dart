import 'package:barbearia_pacheco/features/config/controllers/branding_cubit.dart';
import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

ShopBranding? watchedBranding(BuildContext context) {
  try {
    return context.watch<BrandingCubit>().state;
  } on ProviderNotFoundException {
    return null;
  }
}

class BrandingBackdrop extends StatelessWidget {
  const BrandingBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final url = watchedBranding(context)?.backgroundUrl;
    return SizedBox.expand(
      child: _NetworkOrAsset(
        url: url,
        asset: 'assets/images/barbearia_bg.png',
        fit: BoxFit.cover,
      ),
    );
  }
}

class BrandingLogo extends StatelessWidget {
  final double height;

  const BrandingLogo({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    final url = watchedBranding(context)?.logoUrl;
    return _NetworkOrAsset(
      url: url,
      asset: 'assets/images/barbearia_logo.png',
      fit: BoxFit.contain,
      height: height,
    );
  }
}

class AvatarPhoto extends StatelessWidget {
  final String? url;
  final double radius;
  final Color backgroundColor;
  final Color iconColor;

  const AvatarPhoto({
    super.key,
    required this.url,
    this.radius = 48,
    this.backgroundColor = const Color(0xFF141414),
    this.iconColor = Colors.white54,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final fallback = ColoredBox(
      color: backgroundColor,
      child: Icon(Icons.person, size: radius, color: iconColor),
    );
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url == null || url!.isEmpty
            ? fallback
            : Image.network(
                url!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class _NetworkOrAsset extends StatelessWidget {
  final String? url;
  final String asset;
  final BoxFit fit;
  final double? height;

  const _NetworkOrAsset({
    required this.url,
    required this.asset,
    required this.fit,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Image.asset(asset, height: height, fit: fit);
    }
    return Image.network(
      url!,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => Image.asset(asset, height: height, fit: fit),
    );
  }
}
