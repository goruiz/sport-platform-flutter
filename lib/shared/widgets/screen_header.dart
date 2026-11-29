import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/header_icon_button.dart';

/// El encabezado de una pantalla sin cabecera verde (Partidos, Torneos, Equipo): su título grande y, a la derecha, lo que se
/// pida (el chip del equipo activo, un botón de búsqueda). Una pantalla a la que se llega desde otra (no está en la barra
/// inferior) pide [onBack] y suma el botón de volver a la izquierda. Deja sitio a la barra de estado del sistema.
class ScreenHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  const ScreenHeader({super.key, required this.title, this.trailing, this.onBack});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.xl, topInset + AppSpacing.md, AppSpacing.xl, AppSpacing.md),
      child: Row(
        children: [
          if (onBack != null) ...[
            HeaderIconButton(icon: Icons.chevron_left, semanticLabel: MaterialLocalizations.of(context).backButtonTooltip, onTap: onBack!),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.pageTitle.copyWith(color: context.palette.ink),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: AppSpacing.md), trailing!],
        ],
      ),
    );
  }
}
