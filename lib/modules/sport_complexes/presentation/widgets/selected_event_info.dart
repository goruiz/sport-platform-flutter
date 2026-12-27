import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/theme/app_text_styles.dart';
import 'package:de_rebote/core/utils/date_formatters.dart';
import 'package:de_rebote/modules/events/shared/data/models/event_model.dart';
import 'package:de_rebote/shared/widgets/status_pill.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// Lo que se sabe del evento elegido en el selector, de un vistazo: cuándo se juega y en qué estado está.
class SelectedEventInfo extends StatelessWidget {
  final EventModel event;

  const SelectedEventInfo({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 15, color: context.palette.ink3),
          const SizedBox(width: AppSpacing.tight),
          Expanded(
            child: Text(
              DateFormatters.shortRange(event.startDate, event.endDate, context.locale.languageCode),
              style: AppTextStyles.caption.copyWith(color: context.palette.ink3),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusPill.forEvent(event.status),
        ],
      ),
    );
  }
}
