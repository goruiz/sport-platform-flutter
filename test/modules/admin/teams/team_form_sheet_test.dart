import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/modules/admin/teams/data/models/team_category_option.dart';
import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';
import 'package:sport_platform/modules/admin/teams/presentation/widgets/team_form_sheet.dart';
import 'package:sport_platform/modules/teams/data/models/team_model.dart';

import '../../../support/real_translations.dart';

void main() {
  setUpAll(initRealTranslations);

  testWidgets('creating a team sends normalized text and an optional category', (
    tester,
  ) async {
    Map<String, dynamic>? request;
    await pumpWithRealTranslations(
      tester,
      home: (context) => Scaffold(
        body: Center(
          child: IconButton(
            tooltip: LocaleKeys.admin_common_create.tr(),
            onPressed: () => TeamFormSheet.show(
              context,
              categories: const [],
              onSave: (value) async => request = value,
            ),
            icon: const Icon(Icons.add),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip(LocaleKeys.admin_common_create.tr()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '  Ravens  ');
    await tester.ensureVisible(find.byType(FilledButton).last);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();

    expect(request, {
      'name': 'Ravens',
      'logoUrl': null,
      'categoryId': null,
    });
  });

  testWidgets('editing keeps the selected category and sends the chosen status', (
    tester,
  ) async {
    Map<String, dynamic>? request;
    const team = TeamModel(
      id: 'team-1',
      name: 'Ravens',
      categoryId: 'category-1',
      status: 'INACTIVE',
    );
    await pumpWithRealTranslations(
      tester,
      home: (context) => Scaffold(
        body: Center(
          child: IconButton(
            tooltip: LocaleKeys.admin_common_edit.tr(),
            onPressed: () => TeamFormSheet.show(
              context,
              team: team,
              categories: const [
                TeamCategoryOption(id: 'category-1', name: 'Open'),
              ],
              onSave: (value) async => request = value,
            ),
            icon: const Icon(Icons.edit),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip(LocaleKeys.admin_common_edit.tr()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, ' Ravens U ');
    await tester.ensureVisible(find.byType(FilledButton).last);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();

    expect(request, {
      'name': 'Ravens U',
      'logoUrl': '',
      'categoryId': 'category-1',
      'status': TeamStatus.inactive.apiValue,
    });
  });
}
