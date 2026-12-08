import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';

/// Lo que ve quien entra con una cuenta a la que el backend no le da ninguna opción de menú (por ejemplo, una cuenta que el
/// organizador creó y aún no tiene rol). Sin menú no hay pestañas, y el cierre de sesión vive en el Perfil: sin esta pantalla
/// la persona se quedaba ante un fondo en blanco, sin saber por qué ni cómo salir.
class HomeNoAccessState extends StatelessWidget {
  final VoidCallback onLogOut;

  const HomeNoAccessState({super.key, required this.onLogOut});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return EmptyState(
      icon: Icons.lock_outline,
      title: LocaleKeys.home_no_access_title.tr(),
      subtitle: LocaleKeys.home_no_access_subtitle.tr(),
      onAdd: onLogOut,
      actionLabel: LocaleKeys.logout_button.tr(),
      actionIcon: Icons.logout,
    );
  }
}
