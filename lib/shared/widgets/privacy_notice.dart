import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/routes/app_pages.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';

/// La frase que avisa de que se está aceptando la política de privacidad, con el enlace para leerla.
class PrivacyNotice extends StatelessWidget {
  /// La frase que precede al enlace (al registrarse o al usar la app).
  final String messageKey;

  const PrivacyNotice({super.key, required this.messageKey});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(messageKey.tr(), textAlign: TextAlign.center, style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AppPages.privacyPolicy())),
          style: TextButton.styleFrom(minimumSize: const Size(0, AppSizes.touchTarget)),
          child: Text(
            LocaleKeys.privacy_link.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: palette.actionInk, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
