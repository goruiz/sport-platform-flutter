/// Las reglas de los partidos que una organización puede fijar. [apiName] es el nombre del campo en la respuesta, en la
/// petición y en los rechazos del backend, así que un error del backend siempre se puede atribuir a su control.
enum SettingKey {
  matchWaitMinutes('matchWaitMinutes'),
  maxSubstitutions('maxSubstitutions'),
  drawsAllowed('drawsAllowed'),
  extraTimeMinutes('extraTimeMinutes'),
  penaltiesEnabled('penaltiesEnabled'),
  disputeWindowHours('disputeWindowHours');

  const SettingKey(this.apiName);

  final String apiName;

  static SettingKey? fromApiName(String name) {
    for (final key in values) {
      if (key.apiName == name) return key;
    }
    return null;
  }
}
