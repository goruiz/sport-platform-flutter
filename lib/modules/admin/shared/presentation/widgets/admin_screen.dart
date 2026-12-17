import 'package:flutter/material.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/modules/admin/billing/presentation/widgets/plan_notice_banner.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';

/// El marco de toda pantalla de gestión a la que se llega desde el menú: su título con el botón de volver y, debajo, el
/// cuerpo. [floatingAction] es el «+» de crear, [headerAction] lo que va a la derecha del título. Entre los dos va el aviso
/// del plan (si lo que la organización tiene ya no lo cubre su plan): se ve en toda pantalla de gestión.
class AdminScreen extends StatelessWidget {
  final MenuItemModel item;
  final Widget body;
  final Widget? floatingAction;
  final Widget? headerAction;

  /// Falso en «Mi plan», que es a donde lleva el enlace del aviso del plan.
  final bool showsPlanNoticeLink;

  const AdminScreen({super.key, required this.item, required this.body, this.floatingAction, this.headerAction, this.showsPlanNoticeLink = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingAction,
      body: Column(
        children: [
          ScreenHeader(title: item.localizedName, onBack: () => Navigator.of(context).maybePop(), trailing: headerAction),
          PlanNoticeBanner(showsMyPlanLink: showsPlanNoticeLink),
          Expanded(child: body),
        ],
      ),
    );
  }
}
