/// Caracteres por grupo al mostrar un código: «AB3D9FK2» se lee y se dicta mejor como «AB3D-9FK2».
const int joinCodeGroupSize = 4;

/// El código en grupos separados por un guion. La app lo lee sin el guion: solo cambia lo que se ve.
String formatJoinCode(String code) {
  final groups = <String>[];
  for (var start = 0; start < code.length; start += joinCodeGroupSize) {
    final end = start + joinCodeGroupSize;
    groups.add(code.substring(start, end > code.length ? code.length : end));
  }
  return groups.join('-');
}

/// Si el equipo se puede unir con un código ahora mismo.
bool hasJoinCode(String? joinCode) => joinCode != null && joinCode.isNotEmpty;
