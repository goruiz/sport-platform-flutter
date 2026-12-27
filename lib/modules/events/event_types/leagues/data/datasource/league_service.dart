import 'package:de_rebote/core/constants/event_type_ids.dart';
import 'package:de_rebote/modules/events/shared/data/datasource/event_service.dart';

class LeagueService extends EventService {
  LeagueService() : super(eventTypeId: EventTypeIds.league);
}
