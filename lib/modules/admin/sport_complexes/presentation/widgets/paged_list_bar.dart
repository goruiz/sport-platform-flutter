import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/modules/admin/shared/presentation/widgets/admin_pagination_bar.dart';

/// La barra bajo una lista que se corta en el teléfono: «Mostrando 11–20 de 34» con Anterior y Siguiente. No se dibuja
/// mientras todo cabe en una página.
class PagedListBar extends StatelessWidget {
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final ValueChanged<int> onPageChanged;

  const PagedListBar({super.key, required this.totalItems, required this.pageIndex, required this.pageSize, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    if (totalItems <= pageSize) return const SizedBox.shrink();
    final first = pageIndex * pageSize + 1;
    final last = (first + pageSize - 1).clamp(first, totalItems);
    return AdminPaginationBar(
      firstNumber: first,
      lastNumber: last,
      total: totalItems,
      hasPrevious: pageIndex > 0,
      hasNext: last < totalItems,
      onPrevious: () => onPageChanged(pageIndex - 1),
      onNext: () => onPageChanged(pageIndex + 1),
    );
  }
}
