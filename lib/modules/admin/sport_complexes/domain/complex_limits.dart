/// Los límites de lo que se escribe (los `@Size` del backend, repetidos aquí para rechazarlos antes de enviar) y cuánto cabe
/// en cada página de una lista. Si uno cambia en el backend, cambia aquí.
class ComplexLimits {
  ComplexLimits._();

  static const int complexNameMaxLength = 200;
  static const int complexDescriptionMaxLength = 500;
  static const int complexAddressMaxLength = 500;

  static const int courtNameMaxLength = 150;
  static const int courtLocationMaxLength = 255;
  static const int courtDescriptionMaxLength = 255;

  /// Las listas que el backend no pagina se cortan en el teléfono: complejos, canchas de un complejo y partidos de una cancha.
  static const int complexesPageSize = 10;
  static const int courtsPageSize = 10;
  static const int agendaMatchesPageSize = 10;
}
