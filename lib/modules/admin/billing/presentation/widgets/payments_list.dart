import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/modules/admin/billing/data/models/payment_model.dart';
import 'package:de_rebote/modules/admin/billing/presentation/widgets/payment_tile.dart';
import 'package:de_rebote/modules/admin/shared/data/page_result.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';
import 'package:de_rebote/shared/widgets/error_retry.dart';
import 'package:de_rebote/shared/widgets/skeleton_box.dart';

/// Una página de pagos paginada por el servidor, con sus estados: cargando, fallo con reintento, vacía y la barra «Anterior /
/// Siguiente». La usan «Mi plan» y «Pagos y planes», cada una con su notifier.
class PaymentsList extends StatelessWidget {
  static const double _skeletonHeight = 72;
  static const int _skeletonRows = 3;

  final PageResult<PaymentModel>? page;
  final bool isLoading;
  final bool failed;
  final String failureMessage;
  final String emptyMessage;
  final String locale;
  final bool showOrganization;
  final bool showsHowItWasPaid;
  final VoidCallback onRetry;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const PaymentsList({
    super.key,
    required this.page,
    required this.isLoading,
    required this.failed,
    required this.failureMessage,
    required this.emptyMessage,
    required this.locale,
    this.showOrganization = false,
    this.showsHowItWasPaid = true,
    required this.onRetry,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final current = page;
    if (failed) return ErrorRetry(message: failureMessage, onRetry: onRetry);
    if (current == null) return _skeletons();
    if (current.content.isEmpty) {
      return Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: Center(child: Text(emptyMessage, textAlign: TextAlign.center)));
    }
    return Column(
      children: [
        for (final payment in current.content)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PaymentTile(
              payment: payment,
              locale: locale,
              showOrganization: showOrganization,
              showsHowItWasPaid: showsHowItWasPaid,
            ),
          ),
        AdminPaginationBar(
          firstNumber: current.firstNumber,
          lastNumber: current.lastNumber,
          total: current.totalElements,
          hasPrevious: current.hasPrevious,
          hasNext: current.hasNext,
          onPrevious: onPrevious,
          onNext: onNext,
          isBusy: isLoading,
        ),
      ],
    );
  }

  Widget _skeletons() => Column(
    children: [
      for (var i = 0; i < _skeletonRows; i++) ...[const SkeletonBox(height: _skeletonHeight), const SizedBox(height: AppSpacing.sm)],
    ],
  );
}
