import 'package:barbearia_pacheco/features/auth/data/auth_repository.dart';
import 'package:barbearia_pacheco/features/config/pages/clients_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/widget_harness.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository()
      ..clients = [
        sampleUser(id: 'c1', name: 'Bruno Lima', email: 'bruno@example.com'),
        sampleUser(id: 'c2', name: 'Carla Souza', email: 'carla@example.com'),
      ];
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await prepareFrame(tester);
    await tester.pumpWidget(
      RepositoryProvider<AuthRepository>.value(
        value: repository,
        child: const MaterialApp(home: ClientsPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lista os clientes e filtra pela busca', (tester) async {
    await pumpPage(tester);

    expect(find.text('Bruno Lima'), findsOneWidget);
    expect(find.text('Carla Souza'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'carla');
    await tester.pump();

    expect(find.text('Bruno Lima'), findsNothing);
    expect(find.text('Carla Souza'), findsOneWidget);
  });

  testWidgets('confirma e promove o cliente a barbeiro', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Tornar barbeiro').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRMAR'));
    await tester.pump();
    await tester.pump();

    expect(repository.promotedUserId, 'c1');
    expect(find.text('Bruno Lima'), findsNothing);
    expect(find.text('Carla Souza'), findsOneWidget);
    expect(find.text('Bruno Lima agora é barbeiro.'), findsOneWidget);
    await settleSnackBars(tester);
  });
}
