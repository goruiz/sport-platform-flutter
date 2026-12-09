import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/utils/text_folding.dart';
import 'package:sport_platform/modules/admin/events/domain/event_browse_models.dart';
import 'package:sport_platform/modules/events/shared/data/models/event_model.dart';
import 'package:sport_platform/modules/events/shared/domain/enums/event_status.dart';

/// Quién creó el evento: su organización o, si no tiene, el propietario de la plataforma.
String getCreatorKey(EventModel event) => event.organizationId ?? EventGroupKey.platformOwner;

/// De qué tipo es el evento (lo que el panel llama su formato); uno anterior a los formatos tiene su propio grupo.
String getTypeKey(EventModel event) => event.eventFormatId ?? EventGroupKey.noType;

/// Dónde está quien navega según lo que eligió: el primer paso solo existe con [hasCreatorStep].
EventBrowseLevel getBrowseLevel(EventBrowseSelection selection, {required bool hasCreatorStep}) {
  if (selection.typeKey != null) return EventBrowseLevel.events;
  return hasCreatorStep && selection.creatorKey == null ? EventBrowseLevel.creators : EventBrowseLevel.types;
}

/// Lo elegido menos lo que ya no existe (se borró el último evento de un tipo, o se movió a otro): la pantalla vuelve al
/// paso anterior en vez de enseñar una lista vacía que nadie eligió.
EventBrowseSelection resolveBrowseSelection(List<EventModel> events, EventBrowseSelection selection, {required bool hasCreatorStep}) {
  final creatorKey = hasCreatorStep && events.any((event) => getCreatorKey(event) == selection.creatorKey) ? selection.creatorKey : null;
  final eventsOfCreator = filterEventsBySelection(events, EventBrowseSelection(creatorKey: creatorKey));
  final canPickType = !hasCreatorStep || creatorKey != null;
  final typeKey = canPickType && eventsOfCreator.any((event) => getTypeKey(event) == selection.typeKey) ? selection.typeKey : null;
  return EventBrowseSelection(creatorKey: creatorKey, typeKey: typeKey);
}

List<EventModel> filterEventsBySelection(List<EventModel> events, EventBrowseSelection selection) => [
      for (final event in events)
        if ((selection.creatorKey == null || getCreatorKey(event) == selection.creatorKey) &&
            (selection.typeKey == null || getTypeKey(event) == selection.typeKey))
          event,
    ];

/// Dónde vive un evento recién creado, para que la pantalla se abra en él.
EventBrowseSelection getSelectionOfEvent(EventModel event, {required bool hasCreatorStep}) =>
    EventBrowseSelection(creatorKey: hasCreatorStep ? getCreatorKey(event) : null, typeKey: getTypeKey(event));

/// El paso anterior al actual; null en el primero (no hay a dónde volver).
EventBrowseSelection? getPreviousSelection(EventBrowseSelection selection) {
  if (selection.typeKey != null) return EventBrowseSelection(creatorKey: selection.creatorKey);
  if (selection.creatorKey != null) return EventBrowseSelection.empty;
  return null;
}

/// Los eventos separados por quién los creó: las organizaciones con nombre primero (por nombre), luego las que no se pudo
/// nombrar y al final las del propietario. [awaitingResultsOf] dice cuántos resultados espera un evento.
List<EventGroup> buildCreatorGroups(
  List<EventModel> events,
  Map<String, String> organizationNames,
  int Function(EventModel event) awaitingResultsOf,
) {
  return _buildGroups(events, getCreatorKey, awaitingResultsOf, (key, sample) {
    if (key == EventGroupKey.platformOwner) {
      return const _GroupWording(
        name: null,
        nameFallbackKey: LocaleKeys.admin_events_browse_platform_owner,
        subtitleKey: LocaleKeys.admin_events_browse_platform_owner_hint,
      );
    }
    return _GroupWording(name: organizationNames[key], nameFallbackKey: LocaleKeys.admin_common_unnamed_organization, subtitleKey: null);
  });
}

/// Los eventos separados por tipo, por nombre, con los anteriores a los formatos al final.
List<EventGroup> buildTypeGroups(List<EventModel> events, int Function(EventModel event) awaitingResultsOf) {
  return _buildGroups(events, getTypeKey, awaitingResultsOf, (key, sample) {
    return _GroupWording(
      name: sample.eventFormatName,
      nameFallbackKey: LocaleKeys.admin_events_no_type,
      subtitleKey: sample.formatStructure?.translationKey,
    );
  });
}

/// Cómo se llama un grupo en pantalla: su nombre o, si no tiene, las palabras fijas de su clase.
String getGroupLabel(EventGroup group, String Function(String key) translate) => group.name ?? translate(group.nameFallbackKey);

/// Las migas de arriba de la lista: siempre «Todos los eventos» y un eslabón por cada cosa elegida; el último es donde se está.
List<EventBrowseStep> buildBrowseSteps(
  EventBrowseSelection selection, {
  required String rootLabel,
  required String creatorLabel,
  required String typeLabel,
}) {
  final steps = <(String, EventBrowseSelection)>[
    (rootLabel, EventBrowseSelection.empty),
    if (selection.creatorKey != null) (creatorLabel, EventBrowseSelection(creatorKey: selection.creatorKey)),
    if (selection.typeKey != null) (typeLabel, selection),
  ];
  return [
    for (var index = 0; index < steps.length; index++)
      EventBrowseStep(label: steps[index].$1, selection: steps[index].$2, isCurrent: index == steps.length - 1),
  ];
}

class _GroupWording {
  final String? name;
  final String nameFallbackKey;
  final String? subtitleKey;

  const _GroupWording({required this.name, required this.nameFallbackKey, required this.subtitleKey});
}

List<EventGroup> _buildGroups(
  List<EventModel> events,
  String Function(EventModel event) keyOf,
  int Function(EventModel event) awaitingResultsOf,
  _GroupWording Function(String key, EventModel sample) describe,
) {
  final eventsByKey = <String, List<EventModel>>{};
  for (final event in events) {
    eventsByKey.putIfAbsent(keyOf(event), () => []).add(event);
  }
  final groups = [
    for (final entry in eventsByKey.entries)
      _toGroup(entry.key, entry.value, describe(entry.key, entry.value.first), awaitingResultsOf),
  ];
  groups.sort(_compareGroups);
  return groups;
}

EventGroup _toGroup(String key, List<EventModel> events, _GroupWording wording, int Function(EventModel event) awaitingResultsOf) {
  return EventGroup(
    key: key,
    name: wording.name,
    nameFallbackKey: wording.nameFallbackKey,
    subtitleKey: wording.subtitleKey,
    eventCount: events.length,
    activeCount: events.where((event) => event.statusType == EventStatus.active).length,
    awaitingResultCount: events.fold(0, (total, event) => total + awaitingResultsOf(event)),
  );
}

int _compareGroups(EventGroup a, EventGroup b) {
  final platformDifference = (a.key == EventGroupKey.platformOwner ? 1 : 0) - (b.key == EventGroupKey.platformOwner ? 1 : 0);
  if (platformDifference != 0) return platformDifference;
  final nameA = a.name;
  final nameB = b.name;
  if (nameA == null || nameB == null) return (nameA == null ? 1 : 0) - (nameB == null ? 1 : 0);
  return foldForComparison(nameA).compareTo(foldForComparison(nameB));
}
