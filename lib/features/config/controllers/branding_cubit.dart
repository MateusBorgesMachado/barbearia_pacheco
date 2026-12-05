import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:barbearia_pacheco/features/config/data/media_repository.dart';
import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';

class BrandingCubit extends Cubit<ShopBranding> {
  final MediaRepository _repository;

  BrandingCubit(this._repository) : super(const ShopBranding()) {
    load();
  }

  Future<void> load() async {
    try {
      final branding = await _repository.fetchBranding();
      if (!isClosed) emit(branding);
    } catch (_) {}
  }

  void replace(ShopBranding branding) => emit(branding);
}
