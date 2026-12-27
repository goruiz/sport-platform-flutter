import 'package:material_ui/material_ui.dart';

class AppInputDecoration {
  /// El campo con etiqueta flotante de las hojas: el borde, el relleno y los colores los pone el `InputDecorationTheme`.
  static InputDecoration standard(String label) => InputDecoration(labelText: label);
}
