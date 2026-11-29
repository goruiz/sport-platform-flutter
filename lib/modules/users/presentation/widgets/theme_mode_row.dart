import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/di/service_locator.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/theme_preference.dart';
import 'package:sport_platform/core/theme/theme_preference_notifier.dart';
import 'package:sport_platform/shared/widgets/scope_segmented.dart';

/// El aspecto de la app: Claro, Oscuro o Automático (el del sistema). Cambia al instante y se recuerda en el dispositivo.
class ThemeModeRow extends StatelessWidget {
  /// Para las pruebas; la app usa el de [getIt].
  final ThemePreferenceNotifier? notifier;

  const ThemeModeRow({super.key, this.notifier});

  static String _labelKey(ThemePreference preference) => switch (preference) {
        ThemePreference.light => LocaleKeys.mobile_profile_theme_light,
        ThemePreference.dark => LocaleKeys.mobile_profile_theme_dark,
        ThemePreference.system => LocaleKeys.mobile_profile_theme_system,
      };

  @override
  Widget build(BuildContext context) {
    context.locale;
    final source = notifier ?? getIt<ThemePreferenceNotifier>();
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.brightness_6_outlined, color: palette.ink2),
              const SizedBox(width: AppSpacing.md),
              Text(LocaleKeys.mobile_profile_theme.tr(), style: AppTextStyles.body.copyWith(color: palette.ink)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ListenableBuilder(
            listenable: source,
            builder: (context, _) => ScopeSegmented<ThemePreference>(
              options: [for (final preference in ThemePreference.values) ScopeOption(value: preference, label: _labelKey(preference).tr())],
              selected: source.preference,
              onChanged: source.select,
            ),
          ),
        ],
      ),
    );
  }
}
