import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/core/theme/theme_preference_notifier.dart';
import 'package:de_rebote/shared/widgets/hero_icon_button.dart';

/// El botón de la cabecera que cambia de un toque entre el aspecto claro y el oscuro. Muestra la luna cuando se ve el
/// claro (lleva al oscuro) y el sol cuando se ve el oscuro. La elección se guarda como la del Perfil.
class ThemeToggleButton extends StatelessWidget {
  /// Para las pruebas; la app usa el de [getIt].
  final ThemePreferenceNotifier? notifier;

  const ThemeToggleButton({super.key, this.notifier});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final source = notifier ?? getIt<ThemePreferenceNotifier>();
    final shown = Theme.of(context).brightness;
    final isDark = shown == Brightness.dark;
    return HeroIconButton(
      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      semanticLabel: isDark ? LocaleKeys.home_switch_to_light_theme.tr() : LocaleKeys.home_switch_to_dark_theme.tr(),
      onTap: () => source.toggleFrom(shown),
    );
  }
}
