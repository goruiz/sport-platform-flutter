import 'package:flutter/foundation.dart';

enum AppEnvironment { dev, staging, prod }

enum ApiKeyFormat { camelCase, snakeCase }

class AppConfig {
  static const String _env = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  // Permite apuntar la app a cualquier backend sin tocar código, p. ej. un dispositivo
  // físico por la red local:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8080/api
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static const String _localBackendHost = 'localhost';
  // El emulador de Android no ve el localhost de la PC: la alcanza con esta IP especial.
  static const String _androidEmulatorHostOfPc = '10.0.2.2';
  static const String _localBackendPort = '8080';
  static const String _backendContextPath = '/api';

  static AppEnvironment get environment => switch (_env) {
        'staging' => AppEnvironment.staging,
        'prod' => AppEnvironment.prod,
        _ => AppEnvironment.dev,
      };

  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;

    return switch (environment) {
      AppEnvironment.dev => _localBackendUrl,
      AppEnvironment.staging => 'https://dev-api.derebote.app/api',
      AppEnvironment.prod => 'https://api.derebote.app/api',
    };
  }

  static String get _localBackendUrl {
    final host = _isAndroidApp ? _androidEmulatorHostOfPc : _localBackendHost;
    return 'http://$host:$_localBackendPort$_backendContextPath';
  }

  // En web `defaultTargetPlatform` refleja el sistema del navegador, no que la app
  // sea de Android: ahí el backend local sí se alcanza por localhost.
  static bool get _isAndroidApp =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isDev => environment == AppEnvironment.dev;
  static bool get isProd => environment == AppEnvironment.prod;

  // Formato de keys que devuelve el backend. Cambia aquí si el backend cambia.
  static const ApiKeyFormat apiKeyFormat = ApiKeyFormat.camelCase;

  // Mapa de los complejos deportivos: teselas gratuitas de OpenStreetMap, cuyo servidor público pide un uso
  // ligero. `--dart-define=MAP_TILE_URL=...` las cambia por otro servidor si el tráfico crece.
  static const String mapTileUrlTemplate = String.fromEnvironment(
    'MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  // Quien sirve las teselas pide que la app se identifique: debe ser el applicationId de Android.
  static const String mapUserAgentPackageName = 'app.derebote';

  static const String mapAttribution = '© OpenStreetMap';

  // Zoom con el que se abre el mapa de un complejo (el de calle, para ver dónde queda la entrada).
  static const double mapComplexZoom = 16;

  // Quién responde por la política de privacidad y adónde escribirle: los mismos valores que en el panel web
  // (`environment.legal`). `--dart-define=LEGAL_OWNER_NAME=...` y `LEGAL_CONTACT_EMAIL=...` los cambian.
  static const String legalOwnerName = String.fromEnvironment('LEGAL_OWNER_NAME', defaultValue: 'De Rebote');
  static const String legalContactEmail = String.fromEnvironment('LEGAL_CONTACT_EMAIL', defaultValue: 'contacto@derebote.app');

  // El formato de autorización de representantes, para imprimir y firmar: una página pública del panel web.
  static const String guardianConsentFormUrl = String.fromEnvironment(
    'GUARDIAN_CONSENT_FORM_URL',
    defaultValue: 'https://admin.derebote.app/guardian-consent',
  );

  // Para eliminar la cuenta desde la web: la misma dirección que se le da a Google Play.
  static const String accountDeletionUrl = String.fromEnvironment(
    'ACCOUNT_DELETION_URL',
    defaultValue: 'https://admin.derebote.app/delete-account',
  );

  // Día de la última versión del texto de la política: cámbialo cuando cambie el texto.
  static const String privacyUpdatedOn = '2026-12-27';

  // El rol «Administrador» de los clientes: debe coincidir con `app.security.admin-role-id` del backend (y con el
  // `adminRoleId` del panel web). Sirve para reconocer ese rol sin compararlo por nombre, que es editable.
  // `--dart-define=ADMIN_ROLE_ID=...` lo cambia sin tocar código.
  static const String adminRoleId = String.fromEnvironment(
    'ADMIN_ROLE_ID',
    defaultValue: '4fd36dd3-c40a-4063-9e88-fed84872564f',
  );
}
