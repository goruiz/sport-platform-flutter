import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Los de easy_localization traen nuestras traducciones; los de material_ui, los textos propios de
/// Material (calendarios, botones del sistema), que sin ellos saldrían en inglés.
List<LocalizationsDelegate<dynamic>> buildLocalizationDelegates(BuildContext context) => [
  ...context.localizationDelegates,
  ...GlobalMaterialLocalizations.delegates,
];
