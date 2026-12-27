import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:de_rebote/core/di/service_locator.dart';
import 'package:de_rebote/modules/events/event_types/leagues/presentation/pages/league_detail_page.dart';
import 'package:de_rebote/modules/events/shared/data/models/event_model.dart';
import 'package:de_rebote/modules/events/shared/data/providers/events_notifier.dart';
import 'package:de_rebote/modules/events/shared/presentation/pages/event_type_page.dart';
import 'package:de_rebote/core/modules/menu_item_model.dart';

class LeaguesPage extends StatelessWidget {
  final MenuItemModel item;

  const LeaguesPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: getIt<EventsNotifier>(instanceName: 'leagues'),
      child: EventTypePage(
        menuItem: item,
        translationPrefix: 'leagues',
        typeIcon: Icons.military_tech,
        onEventTap: (EventModel event) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LeagueDetailPage(event: event),
            ),
          );
        },
      ),
    );
  }
}
