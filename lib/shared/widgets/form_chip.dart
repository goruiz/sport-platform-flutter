import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/shared/enums/match_result.dart';

/// Una letra en un cuadrito: G (ganó), E (empató) o P (perdió). Se lee por su letra y por su nombre, no solo por el color.
class FormChip extends StatelessWidget {
  static const double _cornerRadius = 9;

  final MatchResult result;

  const FormChip({super.key, required this.result});

  static StatusTone toneOf(MatchResult result) => switch (result) {
        MatchResult.win => StatusTone.ok,
        MatchResult.draw => StatusTone.mute,
        MatchResult.loss => StatusTone.live,
      };

  static String _letterKey(MatchResult result) => switch (result) {
        MatchResult.win => LocaleKeys.reports_form_win,
        MatchResult.draw => LocaleKeys.reports_form_draw,
        MatchResult.loss => LocaleKeys.reports_form_loss,
      };

  static String _nameKey(MatchResult result) => switch (result) {
        MatchResult.win => LocaleKeys.form_chip_win,
        MatchResult.draw => LocaleKeys.form_chip_draw,
        MatchResult.loss => LocaleKeys.form_chip_loss,
      };

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final tone = toneOf(result);
    return Semantics(
      label: _nameKey(result).tr(),
      child: ExcludeSemantics(
        child: Container(
          width: AppSizes.formChip,
          height: AppSizes.formChip,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: palette.softOf(tone), borderRadius: BorderRadius.circular(_cornerRadius)),
          child: Text(_letterKey(result).tr(), style: AppTextStyles.footnote.copyWith(color: palette.inkOf(tone), fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

/// «Últimos 5» y, al lado, un cuadrito por partido (del más viejo al más reciente).
class FormChipsRow extends StatelessWidget {
  final List<MatchResult> results;

  const FormChipsRow({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    context.locale;
    if (results.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(LocaleKeys.form_chip_last_five.tr(), style: AppTextStyles.footnote.copyWith(color: context.palette.ink3, fontWeight: FontWeight.w600)),
        const SizedBox(width: AppSpacing.sm),
        for (var index = 0; index < results.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.tight),
          FormChip(result: results[index]),
        ],
      ],
    );
  }
}
