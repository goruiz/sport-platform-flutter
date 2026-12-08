import 'package:sport_platform/modules/users/data/datasource/account_service.dart';
import 'package:sport_platform/modules/users/data/providers/account_capabilities_notifier.dart';
import 'package:sport_platform/modules/users/domain/enums/account_capability.dart';

class _FixedCapabilitiesAccountService extends AccountService {
  final Set<AccountCapability> _capabilities;

  _FixedCapabilitiesAccountService(this._capabilities);

  @override
  Future<Set<AccountCapability>> loadCapabilities() async => _capabilities;
}

/// Un [AccountCapabilitiesNotifier] cuyo backend siempre responde las mismas [capabilities]: lo que necesita una pantalla
/// para decidir qué acciones ofrece, sin armar un servicio falso en cada test. Sin argumentos es una cuenta común.
AccountCapabilitiesNotifier capabilitiesNotifierOf([Set<AccountCapability> capabilities = const {}]) =>
    AccountCapabilitiesNotifier(_FixedCapabilitiesAccountService(capabilities));
