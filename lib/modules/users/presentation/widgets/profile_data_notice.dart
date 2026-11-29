import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/status_tone.dart';

/// El aviso de que falta la fecha de nacimiento: algunas categorías piden una edad mínima y sin ese dato la persona no
/// podría jugar en ellas. Dice qué falta, por qué importa y ofrece completarlo ahora.
class ProfileDataNotice extends StatelessWidget {
  final VoidCallback onComplete;

  const ProfileDataNotice({super.key, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final ink = palette.inkOf(StatusTone.warn);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.softOf(StatusTone.warn),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.fillOf(StatusTone.warn)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: ink),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(LocaleKeys.mobile_profile_birth_notice_title.tr(), style: AppTextStyles.cardTitle.copyWith(color: palette.ink)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(LocaleKeys.mobile_profile_birth_notice_text.tr(), style: AppTextStyles.secondary.copyWith(color: palette.ink2)),
                  TextButton(
                    onPressed: onComplete,
                    style: TextButton.styleFrom(foregroundColor: ink, minimumSize: const Size(0, AppSizes.touchTarget), padding: EdgeInsets.zero),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Text(LocaleKeys.mobile_profile_birth_notice_action.tr(), style: AppTextStyles.secondary.copyWith(fontWeight: FontWeight.w700)), const Icon(Icons.chevron_right, size: 16)],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
