/// El tono de un estado (una pastilla, un punto, una insignia). El color nunca va solo: cada tono se acompaña de una
/// palabra o de un punto, y los colores concretos de cada modo salen de `AppPalette` (`fillOf`, `inkOf`, `softOf`).
enum StatusTone {
  /// Bien: avance, confirmado, a favor.
  ok,

  /// Atención: algo pendiente, aplazado, por revisar.
  warn,

  /// Urgente o en vivo: error, en juego, en contra.
  live,

  /// Informativo: por jugar, reprogramado.
  info,

  /// Neutro: terminado, cancelado, sin dato.
  mute,
}
