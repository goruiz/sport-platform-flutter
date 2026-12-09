/// Con qué cliente se inicia sesión: el backend decide quién entra por cuál (`clientType` del login).
enum ClientType {
  /// Jugadores y dirigentes. El backend rechaza a los administradores con [adminCannotUseMobileAppCode].
  mobileApp('MOBILE_APP'),

  /// Administradores y propietario de la plataforma: lo que antes solo podían hacer desde el panel web.
  adminPanel('ADMIN_PANEL');

  const ClientType(this.apiValue);

  final String apiValue;

  /// El `message` de un 403 cuando una cuenta de administrador entra como [mobileApp]: no es un fallo, es la señal de
  /// que debe reintentar como [adminPanel].
  static const String adminCannotUseMobileAppCode = 'ADMIN_CANNOT_USE_MOBILE_APP';
}
