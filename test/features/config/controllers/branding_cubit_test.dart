import 'package:barbearia_pacheco/features/config/controllers/branding_cubit.dart';
import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('carrega logo e fundo salvos', () async {
    final repository = FakeMediaRepository()
      ..branding = const ShopBranding(
        logoUrl: 'https://cdn.example/logo.png',
        backgroundUrl: 'https://cdn.example/bg.png',
      );
    final cubit = BrandingCubit(repository);

    await cubit.stream.firstWhere((state) => state.hasLogo);
    expect(cubit.state.backgroundUrl, 'https://cdn.example/bg.png');
    await cubit.close();
  });

  test('mantém as imagens locais quando a leitura falha', () async {
    final repository = FakeMediaRepository()
      ..fetchError = Exception('sem rede');
    final cubit = BrandingCubit(repository);

    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.logoUrl, isNull);
    expect(cubit.state.backgroundUrl, isNull);
    await cubit.close();
  });

  test('substitui a marca depois de um upload', () async {
    final cubit = BrandingCubit(FakeMediaRepository());
    await Future<void>.delayed(Duration.zero);

    cubit.replace(
      const ShopBranding(logoUrl: 'https://cdn.example/nova.png'),
    );
    expect(cubit.state.logoUrl, 'https://cdn.example/nova.png');
    await cubit.close();
  });
}
