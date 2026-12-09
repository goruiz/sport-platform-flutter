import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';

/// Abre un formulario de gestión en una hoja inferior que sube con el teclado y se desplaza si no cabe. Devuelve lo que la
/// hoja entregue al cerrarse (normalmente el registro guardado) o null si se cerró sin guardar.
Future<T?> showAdminFormSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: builder(sheetContext),
    ),
  );
}

/// El esqueleto de la hoja de un formulario: asa, título, los campos, el aviso de error del backend y los botones
/// «Cancelar» y «Guardar» (que se deshabilita y avisa mientras guarda).
class AdminFormSheetFrame extends StatelessWidget {
  final String title;
  final List<Widget> fields;
  final VoidCallback onSave;
  final bool isSaving;

  /// El motivo ya traducido de un rechazo que no es de un campo concreto (un 403, un nombre repetido sin campo…).
  final String? errorMessage;
  final String? saveLabel;

  const AdminFormSheetFrame({
    super.key,
    required this.title,
    required this.fields,
    required this.onSave,
    required this.isSaving,
    this.errorMessage,
    this.saveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.snug, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: palette.ink)),
          ),
          for (final field in fields) ...[field, const SizedBox(height: AppSpacing.md)],
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(errorMessage!, style: AppTextStyles.secondary.copyWith(color: palette.liveInk)),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: Text(LocaleKeys.admin_common_cancel.tr()),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  onPressed: isSaving ? null : onSave,
                  child: Text(isSaving ? LocaleKeys.admin_common_saving.tr() : (saveLabel ?? LocaleKeys.admin_common_save.tr())),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
