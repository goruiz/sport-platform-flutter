import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/events/data/models/event_format_option.dart';
import 'package:sport_platform/modules/admin/events/presentation/widgets/event_form_sheet.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_format_structure.dart';

import '../../../support/real_translations.dart';

void main() {
  setUpAll(initRealTranslations);

  testWidgets('creates an event using the existing request contract', (
    tester,
  ) async {
    Map<String, dynamic>? request;
    await pumpWithRealTranslations(
      tester,
      home: (context) => Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => FilledButton(
              onPressed: () => EventFormSheet.show(
                context,
                formats: const [
                  EventFormatOption(
                    id: 'format-1',
                    name: 'League',
                    structure: EventFormatStructure.roundRobin,
                  ),
                ],
                venues: const [],
                today: DateTime(2026, 1, 2),
                onSave: (value) async => request = value,
              ),
              child: Text(LocaleKeys.admin_common_create.tr()),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(LocaleKeys.admin_common_create.tr()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Community Cup');
    await tester.ensureVisible(find.text(LocaleKeys.admin_common_save.tr()));
    await tester.tap(find.text(LocaleKeys.admin_common_save.tr()));
    await tester.pumpAndSettle();

    expect(request, isNotNull);
    expect(request!['name'], 'Community Cup');
    expect(request!['idEventFormat'], 'format-1');
    expect(request!['status'], 'UPCOMING');
    expect(request!['startDate'], '2026-01-02');
    expect(request!['endDate'], '2026-01-02');
    expect(request!['sportComplexIds'], isEmpty);
    expect(request!['isPublic'], isFalse);
    expect(request!['description'], isNull);
  });
}
