import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/features/giveaways/domain/entities/participant.dart';
import 'package:raffle/features/giveaways/domain/repositories/participant_repository.dart';
import 'package:raffle/features/giveaways/domain/use_cases/participant_usecases.dart';
import 'package:raffle/features/giveaways/presentation/bloc/participant_bloc.dart';
import 'package:raffle/features/giveaways/presentation/pages/giveaway_details_page.dart';
import 'package:raffle/features/giveaways/presentation/widgets/giveaway_stats_widget.dart';
import 'package:raffle/features/giveaways/presentation/widgets/participant_list_widget.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_list_page.dart';

import '../helpers/l10n.dart';
import 'castevo_lists_test.dart' show giveaways, overdueData, pumpApp;

class FakeParticipantRepository implements ParticipantRepository {
  FakeParticipantRepository(int count)
      : participants = [
          for (var i = 1; i <= count; i++)
            Participant(
              id: i,
              giveawayId: 1,
              name: 'Persona $i',
              contact: '300000000$i',
              createdAt: DateTime(2026, 12, 1),
              updatedAt: DateTime(2026, 12, 1),
            ),
        ];

  final List<Participant> participants;

  @override
  Future<List<Participant>> getParticipants(int giveawayId) async =>
      participants;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Un desborde llega como excepción de Flutter y hace fallar la prueba solo:
/// por eso casi ninguna necesita comprobar nada más que haber llegado.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void usePhone(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<void> openKeyboard(WidgetTester tester, [double height = 300]) async {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    await tester.pumpAndSettle();
  }

  Future<void> pumpDetails(WidgetTester tester, {int participants = 0}) =>
      pumpApp(
        tester,
        BlocProvider(
          create: (_) => ParticipantBloc(
            ParticipantUseCases(FakeParticipantRepository(participants)),
          ),
          child: GiveawayDetailsPage(giveaway: giveaways(1).single),
        ),
      );

  for (final size in const [Size(411, 891), Size(360, 640), Size(320, 568)]) {
    final name = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('agregar participante con el teclado abierto cabe en $name',
        (tester) async {
      usePhone(tester, size);
      await pumpDetails(tester);

      await tester.tap(find.byIcon(Icons.person_add));
      await tester.pumpAndSettle();
      await openKeyboard(tester);

      expect(find.text(l10nEs.participantAddTitle), findsOneWidget);
    });

    testWidgets('preseleccionar con el teclado abierto cabe en $name',
        (tester) async {
      usePhone(tester, size);
      await pumpDetails(tester, participants: 3);

      await tester.tap(find.byIcon(Icons.how_to_reg));
      await tester.pumpAndSettle();
      await openKeyboard(tester);

      expect(find.text(l10nEs.giveawayPreselectTitle), findsOneWidget);
    });

    testWidgets('buscar sin resultados con el teclado abierto cabe en $name',
        (tester) async {
      usePhone(tester, size);
      await pumpApp(tester, const RaffleListPage(), alertData: overdueData);

      await openKeyboard(tester);
    });
  }

  testWidgets('en pantalla chica se llega al último participante',
      (tester) async {
    usePhone(tester, const Size(320, 568));
    await pumpDetails(tester, participants: 8);

    // Primero sube la pantalla desde el encabezado y luego la lista.
    await tester.drag(
      find.byType(GiveawayStatsWidget),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ParticipantListWidget),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();

    expect(find.text('Persona 8').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.casino).hitTestable(), findsOneWidget);
  });
}
