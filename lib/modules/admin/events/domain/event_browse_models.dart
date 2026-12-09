/// Los pasos de la pantalla de eventos, de afuera hacia adentro: quién creó el evento, de qué tipo es y los eventos mismos.
/// El primer paso solo existe para el propietario de la plataforma, que ve los eventos de todas las organizaciones.
enum EventBrowseLevel { creators, types, events }

/// Las claves de los grupos que no son el id de una organización ni el de un formato.
class EventGroupKey {
  EventGroupKey._();

  /// Los eventos del propietario: no tienen organización.
  static const String platformOwner = 'platform-owner';

  /// Un evento anterior a los formatos, que nunca tuvo uno.
  static const String noType = 'no-type';
}

/// Una opción de un paso: una organización (o el propietario) o un tipo de evento.
class EventGroup {
  /// El id de la organización o del formato, o una [EventGroupKey] en los grupos que no tienen.
  final String key;

  /// Null cuando el grupo no tiene un nombre que mostrar: [nameFallbackKey] dice cómo llamarlo.
  final String? name;
  final String nameFallbackKey;

  /// La clave de la línea bajo el nombre: la estructura de un tipo o lo que es el grupo del propietario.
  final String? subtitleKey;
  final int eventCount;

  /// Los eventos que están en curso ahora.
  final int activeCount;

  /// Los resultados por registrar, sumados sobre los eventos del grupo; 0 mientras no se sabe.
  final int awaitingResultCount;

  const EventGroup({
    required this.key,
    required this.name,
    required this.nameFallbackKey,
    required this.subtitleKey,
    required this.eventCount,
    required this.activeCount,
    required this.awaitingResultCount,
  });
}

/// Lo que se ha elegido hasta ahora; null es «aún no». El creador solo cuenta si existe el primer paso y el tipo solo se
/// elige después de él.
class EventBrowseSelection {
  final String? creatorKey;
  final String? typeKey;

  const EventBrowseSelection({this.creatorKey, this.typeKey});

  static const EventBrowseSelection empty = EventBrowseSelection();

  @override
  bool operator ==(Object other) => other is EventBrowseSelection && other.creatorKey == creatorKey && other.typeKey == typeKey;

  @override
  int get hashCode => Object.hash(creatorKey, typeKey);
}

/// Un eslabón de las migas («Todos los eventos › Liga Norte › Liga»): tocarlo vuelve a ese paso.
class EventBrowseStep {
  final String label;
  final EventBrowseSelection selection;
  final bool isCurrent;

  const EventBrowseStep({required this.label, required this.selection, required this.isCurrent});
}
