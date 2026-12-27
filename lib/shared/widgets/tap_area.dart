import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';

/// Da a un control visualmente pequeño (una ficha de 36 px) una zona táctil de al menos 48 px, centrándolo en ella. Lo que
/// se toca fuera del dibujo pero dentro de la zona también cuenta, y el propio control conserva su efecto de pulsación.
class TapArea extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const TapArea({super.key, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget, minWidth: AppSizes.touchTarget),
        child: Center(child: child),
      ),
    );
  }
}
