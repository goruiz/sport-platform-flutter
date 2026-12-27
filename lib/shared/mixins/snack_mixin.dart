import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

mixin SnackMixin<T extends StatefulWidget> on State<T> {
  void showSnack(
    String message, {
    bool isError = false,
    bool isWarning = false,
  }) {
    if (!mounted) return;
    final palette = context.palette;
    var bg = palette.ok;
    var textColor = palette.onFill;
    if (isError) bg = palette.live;
    if (isWarning) {
      bg = palette.warn;
      textColor = palette.onMedal;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        duration:
            isWarning ? const Duration(seconds: 6) : const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
