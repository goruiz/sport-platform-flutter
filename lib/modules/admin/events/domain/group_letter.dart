/// Los grupos se numeran desde 1 en el backend y se muestran como letras: 1 → A, 2 → B… Pasada la Z se sigue con A1, B1…
String groupLetter(int groupNumber) {
  const firstLetter = 0x41; // 'A'
  const lettersInAlphabet = 26;
  if (groupNumber < 1) return '$groupNumber';
  final offset = (groupNumber - 1) % lettersInAlphabet;
  final cycles = (groupNumber - 1) ~/ lettersInAlphabet;
  final letter = String.fromCharCode(firstLetter + offset);
  return cycles == 0 ? letter : '$letter$cycles';
}
