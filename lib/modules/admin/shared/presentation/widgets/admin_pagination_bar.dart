import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// La barra bajo una lista paginada: «Mostrando 21–40 de 1234» y los botones Anterior y Siguiente. Solo dibuja y avisa
/// ([onPrevious], [onNext]); quien la usa lleva la página. Con [isBusy] se atenúa mientras llega la página pedida.
class AdminPaginationBar extends StatelessWidget {
  final int firstNumber;
  final int lastNumber;
  final int total;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isBusy;

  const AdminPaginationBar({
    super.key,
    required this.firstNumber,
    required this.lastNumber,
    required this.total,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Opacity(
      opacity: isBusy ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm),
        child: Row(
          children: [
            IconButton(
              tooltip: LocaleKeys.admin_common_previous_page.tr(),
              onPressed: hasPrevious && !isBusy ? onPrevious : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                LocaleKeys.admin_common_showing_range.tr(namedArgs: {'from': '$firstNumber', 'to': '$lastNumber', 'total': '$total'}),
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(color: palette.ink2),
              ),
            ),
            IconButton(
              tooltip: LocaleKeys.admin_common_next_page.tr(),
              onPressed: hasNext && !isBusy ? onNext : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}
