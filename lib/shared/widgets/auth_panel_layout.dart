import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/shared/widgets/brand_header.dart';
import 'package:sport_platform/shared/widgets/hero_icon_button.dart';
import 'package:sport_platform/shared/widgets/language_selector.dart';

/// El diseño de las pantallas de acceso (inicio de sesión, registro, recuperación): arriba la cabecera verde con la marca y el
/// selector de idioma y, solapando su borde, un panel con el formulario sobre la superficie de la app (claro u oscuro, el que
/// tenga la persona). Si se llega desde otra pantalla, la cabecera ofrece volver. Se desplaza entera cuando el formulario
/// no cabe (teclado abierto, texto grande).
class AuthPanelLayout extends StatelessWidget {
  /// La marca que va en la cabecera (el logo con el nombre de la app).
  final Widget header;

  /// El contenido del panel: el título, los campos y las acciones.
  final Widget child;

  const AuthPanelLayout({super.key, required this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(context),
          HeroOverlap(
            overlap: AppSizes.heroOverlapPanel,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: _AuthPanel(child: child),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BrandHeader(
      variant: BrandHeaderVariant.panel,
      child: Column(
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop())
                HeroIconButton(
                  icon: Icons.chevron_left,
                  semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              const Spacer(),
              const LanguageSelector(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          header,
        ],
      ),
    );
  }
}

/// La tarjeta del formulario: superficie, esquinas grandes y una sombra que la separa de la cabecera.
class _AuthPanel extends StatelessWidget {
  final Widget child;

  const _AuthPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: palette.line),
        boxShadow: palette.shadowLarge,
      ),
      child: child,
    );
  }
}
