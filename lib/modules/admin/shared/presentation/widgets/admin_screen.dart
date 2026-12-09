import 'package:flutter/material.dart';
import 'package:sport_platform/core/modules/menu_item_model.dart';
import 'package:sport_platform/shared/widgets/screen_header.dart';

/// El marco de toda pantalla de gestión a la que se llega desde el menú: su título con el botón de volver y, debajo, el
/// cuerpo. [floatingAction] es el «+» de crear, [headerAction] lo que va a la derecha del título.
class AdminScreen extends StatelessWidget {
  final MenuItemModel item;
  final Widget body;
  final Widget? floatingAction;
  final Widget? headerAction;

  const AdminScreen({super.key, required this.item, required this.body, this.floatingAction, this.headerAction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: floatingAction,
      body: Column(
        children: [
          ScreenHeader(title: item.localizedName, onBack: () => Navigator.of(context).maybePop(), trailing: headerAction),
          Expanded(child: body),
        ],
      ),
    );
  }
}
