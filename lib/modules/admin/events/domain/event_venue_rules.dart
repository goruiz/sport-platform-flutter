import 'package:sport_platform/modules/admin/events/data/models/event_venue.dart';

/// Los complejos donde se puede jugar un evento de esa organización: los suyos (null es el propietario). Un administrador
/// de organización ya recibe del backend solo los suyos, así que esto solo acota lo que ve el propietario.
List<EventVenue> listSelectableVenues(List<EventVenue> venues, String? organizationId) => [
      for (final venue in venues)
        if (venue.organizationId == organizationId) venue,
    ];

/// Los ids que todavía son un complejo: uno borrado después de guardar el evento lo rechazaría el backend.
List<String> keepExistingVenueIds(List<String> venueIds, List<EventVenue> venues) {
  final existingIds = {for (final venue in venues) venue.id};
  return venueIds.where(existingIds.contains).toList();
}

/// Los complejos por nombre.
List<EventVenue> sortVenuesByName(List<EventVenue> venues) => [...venues]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
