import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/config/app_config.dart';
import 'package:de_rebote/core/constants/locale_keys.g.dart';
import 'package:de_rebote/core/services/external_launcher.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_palette.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/shared/enums/privacy_section.dart';
import 'package:de_rebote/shared/widgets/language_selector.dart';
import 'package:de_rebote/shared/widgets/screen_header.dart';

/// La política de privacidad y las condiciones de uso. Se lee sin haber iniciado sesión.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final updatedOn = DateFormat.yMMMMd(context.locale.languageCode).format(DateTime.parse(AppConfig.privacyUpdatedOn));
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: LocaleKeys.privacy_title.tr(), onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.listBottom),
                children: [
                  const Align(alignment: Alignment.centerRight, child: LanguageSelector()),
                  Text(
                    LocaleKeys.privacy_updated.tr(namedArgs: {'date': updatedOn}),
                    style: AppTextStyles.caption.copyWith(color: palette.ink3),
                  ),
                  for (final section in PrivacySection.values) ..._section(section, palette),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(PrivacySection section, AppPalette palette) => [
    const SizedBox(height: AppSpacing.xl),
    Semantics(header: true, child: Text(section.titleKey.tr(), style: AppTextStyles.sectionTitle.copyWith(color: palette.ink))),
    const SizedBox(height: AppSpacing.sm),
    Text(
      section.bodyKey.tr(namedArgs: {'owner': AppConfig.legalOwnerName, 'email': AppConfig.legalContactEmail}),
      style: AppTextStyles.secondary.copyWith(color: palette.ink2),
    ),
    if (section == PrivacySection.deletion)
      _webLink(palette, LocaleKeys.privacy_delete_account_link.tr(), AppConfig.accountDeletionUrl),
    if (section == PrivacySection.minors)
      _webLink(palette, LocaleKeys.privacy_consent_form_link.tr(), AppConfig.guardianConsentFormUrl),
  ];

  /// Un enlace a una página pública del panel web.
  Widget _webLink(AppPalette palette, String label, String url) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      onPressed: () => ExternalLauncher.open(Uri.parse(url)),
      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, AppSizes.touchTarget)),
      child: Text(
        label,
        style: AppTextStyles.secondary.copyWith(color: palette.actionInk, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
