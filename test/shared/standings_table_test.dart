import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:de_rebote/shared/widgets/standings_table.dart';

import '../support/real_translations.dart';

StandingsTableRow _row(int position, String team, {bool isMine = false}) => StandingsTableRow(
      position: position,
      teamName: team,
      played: 8,
      won: 5,
      drawn: 1,
      lost: 2,
      goalDifference: position == 1 ? 7 : -3,
      points: 16 - position,
      isMine: isMine,
    );

Future<void> _pumpTable(WidgetTester tester, StandingsTable table) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await pumpWithRealTranslations(tester, home: (_) => Scaffold(body: SingleChildScrollView(child: table)));
}

void main() {
  setUpAll(initRealTranslations);

  testWidgets('el equipo de quien mira dice «Tu equipo» y los demás no', (tester) async {
    await _pumpTable(tester, StandingsTable(rows: [_row(1, 'Halcones', isMine: true), _row(2, 'Leones')], showGoalDifference: true));

    expect(find.text('Tu equipo'), findsOneWidget);
    expect(find.text('Halcones'), findsOneWidget);
    expect(find.text('Leones'), findsOneWidget);
  });

  testWidgets('la zona de clasificación se explica con una leyenda, sin depender del color', (tester) async {
    await _pumpTable(tester, StandingsTable(rows: [_row(1, 'Halcones'), _row(2, 'Leones'), _row(3, 'Tigres')], advancingRows: 2));

    expect(find.text('Los 2 primeros clasifican a la siguiente fase'), findsOneWidget);
  });

  testWidgets('sin zona de clasificación no hay leyenda', (tester) async {
    await _pumpTable(tester, StandingsTable(rows: [_row(1, 'Halcones')]));

    expect(find.textContaining('clasifican'), findsNothing);
  });

  testWidgets('la diferencia de goles lleva su signo y solo se muestra si se pide', (tester) async {
    await _pumpTable(tester, StandingsTable(rows: [_row(1, 'Halcones'), _row(2, 'Leones')], showGoalDifference: true));
    expect(find.text('+7'), findsOneWidget);
    expect(find.text('-3'), findsOneWidget);

    await _pumpTable(tester, StandingsTable(rows: [_row(1, 'Halcones'), _row(2, 'Leones')]));
    expect(find.text('+7'), findsNothing);
  });
}
