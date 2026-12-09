import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/shared/widgets/empty_state.dart';
import 'package:sport_platform/shared/widgets/error_retry.dart';
import 'package:sport_platform/shared/widgets/skeleton_box.dart';

/// Los cuatro estados de una lista de gestión: cargando (bloques grises), falló (con «Reintentar»), vacía (qué pasa y qué
/// hacer) y con datos ([child]). Una pantalla vacía siempre dice por qué y qué hacer.
class AdminAsyncBody extends StatelessWidget {
  static const int _skeletonRows = 5;
  static const double _skeletonHeight = 76;

  final bool isLoading;

  /// El texto ya traducido de por qué falló la lectura; null si no falló.
  final String? errorMessage;
  final VoidCallback onRetry;
  final bool isEmpty;
  final Widget emptyState;
  final Widget child;

  const AdminAsyncBody({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.isEmpty,
    required this.emptyState,
    required this.child,
  });

  /// El estado vacío más común: la lista no tiene nada y quien puede crear ofrece hacerlo ([onCreate]).
  static Widget empty({required IconData icon, required String title, required String subtitle, VoidCallback? onCreate, String? createLabel}) =>
      EmptyState(icon: icon, title: title, subtitle: subtitle, onAdd: onCreate, actionLabel: createLabel);

  @override
  Widget build(BuildContext context) {
    final message = errorMessage;
    if (message != null) return ErrorRetry(message: message, onRetry: onRetry);
    if (isLoading) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          for (var i = 0; i < _skeletonRows; i++) ...[
            const SkeletonBox(height: _skeletonHeight),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      );
    }
    if (isEmpty) return emptyState;
    return child;
  }
}
