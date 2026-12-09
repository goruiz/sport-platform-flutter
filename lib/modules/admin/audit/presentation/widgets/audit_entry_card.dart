import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/status_tone.dart';
import 'package:sport_platform/modules/admin/audit/data/models/audit_entry_model.dart';
import 'package:sport_platform/modules/admin/audit/domain/audit_elapsed.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_row_card.dart';
import 'package:sport_platform/shared/widgets/status_pill.dart';

/// Un cambio de la auditoría: qué le pasó al registro (insignia), su nombre, dónde está, quién lo cambió y cuándo (la fecha y
/// «hace 2 h»). El propietario ve además de qué organización es.
class AuditEntryCard extends StatelessWidget {
  final AuditEntryModel entry;

  /// El instante en que se leyó la página: todos los «hace…» de la lista cuentan desde él.
  final DateTime now;
  final bool showOrganization;

  const AuditEntryCard({super.key, required this.entry, required this.now, required this.showOrganization});

  @override
  Widget build(BuildContext context) {
    final label = entry.label;
    return AdminRowCard(
      title: (label == null || label.isEmpty) ? LocaleKeys.admin_audit_row_no_label.tr() : label,
      badges: _badges(),
      details: [
        if (entry.context != null && entry.context!.isNotEmpty) entry.context!,
        _actorLine(),
        _momentLine(context.locale.languageCode),
        if (showOrganization) _organizationLine(),
      ],
    );
  }

  /// Un código que la app no conoce se muestra tal cual y en gris, para no esconder un cambio de un backend más nuevo.
  List<Widget> _badges() {
    final action = entry.action;
    final type = entry.entityType;
    final kind = entry.kind;
    return [
      StatusPill(label: action == null ? entry.actionCode : action.translationKey.tr(), tone: action?.tone ?? StatusTone.mute, showDot: false),
      StatusPill(label: type == null ? entry.entityTypeCode : type.translationKey.tr(), tone: StatusTone.mute),
      if (kind != null) StatusPill(label: kind.translationKey.tr(), tone: StatusTone.info),
    ];
  }

  String _actorLine() {
    final actor = entry.actorName;
    return actor == null || actor.isEmpty
        ? LocaleKeys.admin_audit_row_actor_deleted.tr()
        : LocaleKeys.admin_audit_row_by.tr(namedArgs: {'name': actor});
  }

  String _momentLine(String languageCode) {
    final date = DateFormat.yMMMd(languageCode).add_Hm().format(entry.occurredAt);
    final elapsed = describeElapsed(entry.occurredAt, now);
    if (elapsed == null) return date;
    final text = elapsed.count == null ? elapsed.key.tr() : elapsed.key.tr(namedArgs: {'count': '${elapsed.count}'});
    return '$date · $text';
  }

  String _organizationLine() {
    final name = entry.organizationName;
    return name == null || name.isEmpty
        ? LocaleKeys.admin_audit_row_no_organization.tr()
        : LocaleKeys.admin_audit_row_organization.tr(namedArgs: {'name': name});
  }
}
