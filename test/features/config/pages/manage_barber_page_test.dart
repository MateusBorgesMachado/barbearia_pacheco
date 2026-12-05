import 'dart:typed_data';

import 'package:barbearia_pacheco/features/auth/data/auth_repository.dart';
import 'package:barbearia_pacheco/features/config/controllers/branding_cubit.dart';
import 'package:barbearia_pacheco/features/config/data/gallery_image.dart';
import 'package:barbearia_pacheco/features/config/data/media_repository.dart';
import 'package:barbearia_pacheco/features/config/pages/manage_barber_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/widget_harness.dart';

class _FakeGallery implements GalleryImagePicker {
  GalleryImage? next = GalleryImage(
    bytes: Uint8List.fromList(const [1, 2, 3]),
    mimeType: 'image/png',
  );
  int picks = 0;

  @override
  Future<GalleryImage?> pick() async {
    picks++;
    return next;
  }
}

void main() {
  testWidgets('troca foto, logo e fundo a partir das configurações', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..currentUser = sampleUser(role: 'barber', name: 'Carlos');
    final media = FakeMediaRepository();
    final gallery = _FakeGallery();

    await prepareFrame(tester);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(value: auth),
          RepositoryProvider<MediaRepository>.value(value: media),
        ],
        child: BlocProvider(
          create: (_) => BrandingCubit(media),
          child: MaterialApp(home: ManageBarberScreen(galleryPicker: gallery)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alterar foto de perfil'), findsOneWidget);
    expect(find.text('Alterar logo do app'), findsOneWidget);
    expect(find.text('Alterar foto de fundo'), findsOneWidget);

    await tester.tap(find.text('Alterar logo do app'));
    await tester.pump();
    expect(media.logoUploads, 1);
    expect(find.text('Logo atualizada.'), findsOneWidget);

    await tester.tap(find.text('Alterar foto de fundo'));
    await tester.pump();
    expect(media.backgroundUploads, 1);

    await tester.tap(find.text('Alterar foto de perfil'));
    await tester.pump();
    expect(media.avatarUploads, 1);
    expect(media.lastAvatarUserId, 'user-1');
    expect(media.lastAvatarMime, 'image/png');

    gallery.next = null;
    await tester.tap(find.text('Alterar logo do app'));
    await tester.pump();
    expect(gallery.picks, 4);
    expect(media.logoUploads, 1);
  });

  testWidgets('mostra o erro quando o envio falha', (tester) async {
    final auth = FakeAuthRepository()..currentUser = sampleUser(role: 'barber');
    final media = FakeMediaRepository()
      ..uploadError = Exception('Não foi possível enviar a imagem.');
    final gallery = _FakeGallery();

    await prepareFrame(tester);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(value: auth),
          RepositoryProvider<MediaRepository>.value(value: media),
        ],
        child: BlocProvider(
          create: (_) => BrandingCubit(media),
          child: MaterialApp(home: ManageBarberScreen(galleryPicker: gallery)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alterar foto de perfil'));
    await tester.pump();
    expect(find.text('Não foi possível enviar a imagem.'), findsOneWidget);
  });
}
