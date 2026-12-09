import 'package:easy_localization/easy_localization.dart';
import 'package:sport_platform/modules/admin/events/domain/admin_text.dart';

/// Resuelve un texto de la lógica pura en el idioma activo.
extension AdminTextTranslation on AdminText {
  String translate() => key.tr(namedArgs: args);
}
