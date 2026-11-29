import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sport_platform/core/theme/theme_preference.dart';
import 'package:sport_platform/core/theme/theme_preference_notifier.dart';
import 'package:sport_platform/modules/rankings/data/models/player_stats_model.dart';
import 'package:sport_platform/modules/users/presentation/providers/profile_summary_notifier.dart';
import 'package:sport_platform/modules/users/presentation/widgets/profile_data_notice.dart';
import 'package:sport_platform/modules/users/presentation/widgets/profile_section.dart';
import 'package:sport_platform/modules/users/presentation/widgets/profile_stats_section.dart';
import 'package:sport_platform/modules/users/presentation/widgets/theme_mode_row.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

import '../../support/real_translations.dart';

Widget _statsSection(SummaryStatus status, PlayerStatsModel? stats, {VoidCallback? onRetry}) =>
    Scaffold(body: SingleChildScrollView(child: ProfileStatsSection(status: status, stats: stats, onRetry: onRetry ?? () {})));

void main() {
  setUpAll(initRealTranslations);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ProfileStatsSection', () {
    const totals = PlayerStatsModel(
      playerId: 'ana',
      teamId: 't1',
      goals: 7,
      assists: 4,
      yellowCards: 2,
      redCards: 1,
      fouls: 9,
      matchesPlayed: 13,
    );

    testWidgets('muestra «Tus números»: partidos, goles, asistencias y amarillas', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => _statsSection(SummaryStatus.ready, totals));

      expect(find.text('TUS NÚMEROS'), findsOneWidget);
      for (final entry in {'13': 'Partidos', '7': 'Goles', '4': 'Asist.', '2': 'Amarillas'}.entries) {
        expect(find.text(entry.key), findsOneWidget, reason: 'falta el número ${entry.key}');
        expect(find.text(entry.value), findsOneWidget, reason: 'falta el rótulo ${entry.value}');
      }
    });

    testWidgets('sin nada registrado lo explica', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => _statsSection(SummaryStatus.ready, null));

      expect(find.text('Aún no tienes goles, asistencias, tarjetas ni faltas registrados.'), findsOneWidget);
    });

    testWidgets('si falla ofrece reintentar', (tester) async {
      var retries = 0;
      await pumpWithRealTranslations(
        tester,
        home: (_) => _statsSection(SummaryStatus.failed, null, onRetry: () => retries++),
      );

      expect(find.text('No se pudieron cargar tus estadísticas.'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));

      expect(retries, 1);
    });

    testWidgets('mientras carga muestra un esqueleto', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => _statsSection(SummaryStatus.loading, null));

      expect(find.byType(SkeletonBox), findsOneWidget);
    });
  });

  group('ProfileInfoRow', () {
    Widget row({String? value, bool isRequired = false}) =>
        Scaffold(body: ProfileInfoRow(icon: Icons.cake_outlined, label: 'Fecha de nacimiento', value: value, isRequired: isRequired));

    testWidgets('muestra el dato cuando lo hay', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => row(value: '12/03/1998', isRequired: true));

      expect(find.text('12/03/1998'), findsOneWidget);
      expect(find.text('Falta'), findsNothing);
    });

    testWidgets('un dato que hace falta para jugar y no está dice «Falta», no solo un guion', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => row(isRequired: true));

      expect(find.text('Falta'), findsOneWidget);
      expect(find.text('—'), findsNothing);
    });

    testWidgets('un dato opcional que no está se ve con un guion', (tester) async {
      await pumpWithRealTranslations(tester, home: (_) => row());

      expect(find.text('—'), findsOneWidget);
      expect(find.text('Falta'), findsNothing);
    });
  });

  group('ProfileDataNotice', () {
    testWidgets('dice qué falta y por qué, y deja completarlo desde el aviso', (tester) async {
      var completed = 0;
      await pumpWithRealTranslations(tester, home: (_) => Scaffold(body: ProfileDataNotice(onComplete: () => completed++)));

      expect(find.text('Completa tu fecha de nacimiento'), findsOneWidget);
      expect(find.textContaining('Algunas categorías piden una edad mínima'), findsOneWidget);

      await tester.tap(find.text('Completar ahora'));

      expect(completed, 1);
    });
  });

  group('ThemeModeRow', () {
    testWidgets('ofrece Claro, Oscuro y Automático y marca el que está en uso', (tester) async {
      final notifier = ThemePreferenceNotifier();
      await pumpWithRealTranslations(tester, home: (_) => Scaffold(body: ThemeModeRow(notifier: notifier)));

      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Oscuro'), findsOneWidget);
      expect(find.text('Automático'), findsOneWidget);
      expect(notifier.preference, ThemePreference.system);
    });

    testWidgets('elegir otro aspecto lo cambia al instante', (tester) async {
      final notifier = ThemePreferenceNotifier();
      await pumpWithRealTranslations(tester, home: (_) => Scaffold(body: ThemeModeRow(notifier: notifier)));

      await tester.tap(find.text('Oscuro'));
      await tester.pump();

      expect(notifier.preference, ThemePreference.dark);
    });
  });
}
