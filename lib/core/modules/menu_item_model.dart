import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:de_rebote/core/network/json_reader.dart';

class MenuItemModel {
  final String id;
  final String name;
  final String? translationKey;
  final String? description;
  final String? descriptionTranslationKey;
  final String? icon;
  final String? url;
  final int order;
  final int? navOrder;
  final String? idParentMenu;
  final List<MenuItemModel> children;

  const MenuItemModel({
    required this.id,
    required this.name,
    this.translationKey,
    this.description,
    this.descriptionTranslationKey,
    this.icon,
    this.url,
    this.order = 0,
    this.navOrder,
    this.idParentMenu,
    this.children = const [],
  });

  /// The name in the app's language: the dictionary's text for [translationKey], or the [name] the database stores
  /// when there is no key or the dictionary does not have it.
  String get localizedName => _translateOr(translationKey, name);

  /// The description in the app's language, resolved like [localizedName]; null when the item has none.
  String? get localizedDescription {
    final text = _translateOr(descriptionTranslationKey, description ?? '');
    return text.isEmpty ? null : text;
  }

  /// `tr()` answers the key itself when the dictionary does not know it, which would show "menu.something" on screen.
  static String _translateOr(String? key, String fallback) {
    if (key == null || key.isEmpty) return fallback;
    final translated = key.tr();
    return translated == key ? fallback : translated;
  }

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, resource: 'opción del menú');
    // Handles both nested (submenus/children arrays) and flat (id_parent_menu) responses
    final submenus = reader.list('submenus', MenuItemModel.fromJson);
    final children = [...(submenus.isNotEmpty ? submenus : reader.list('children', MenuItemModel.fromJson))]
      ..sort((a, b) => a.order.compareTo(b.order));

    return MenuItemModel(
      id: reader.requiredString('id'),
      // El nombre propio puede faltar en una opción que solo trae su clave de traducción.
      name: reader.textOrEmpty('name'),
      translationKey: reader.optionalString('translationKey'),
      description: reader.optionalString('description'),
      descriptionTranslationKey: reader.optionalString('descriptionTranslationKey'),
      icon: reader.optionalString('icon'),
      url: reader.optionalString('url'),
      // Una opción sin posición va al principio: el backend las manda siempre, es solo por si falta.
      order: reader.optionalInt('order') ?? 0,
      navOrder: reader.optionalInt('navOrder'),
      idParentMenu: reader.optionalString('idParentMenu'),
      children: children,
    );
  }

  MenuItemModel copyWith({List<MenuItemModel>? children}) => MenuItemModel(
        id: id,
        name: name,
        translationKey: translationKey,
        description: description,
        descriptionTranslationKey: descriptionTranslationKey,
        icon: icon,
        url: url,
        order: order,
        navOrder: navOrder,
        idParentMenu: idParentMenu,
        children: children ?? this.children,
      );

  bool get hasChildren => children.isNotEmpty;
  bool get isNavItem   => navOrder != null && navOrder! > 0;
  bool get isTopLevel  => idParentMenu == null;

  static const Map<String, IconData> _filledIcons = {
    'home':              Icons.home,
    'leaderboard':       Icons.leaderboard,
    'person':            Icons.person,
    'group':             Icons.group,
    'group_add':         Icons.group_add,
    'event':             Icons.event,
    'emoji_events':      Icons.emoji_events,
    'trophy':            Icons.emoji_events,
    'military_tech':     Icons.military_tech,
    'notifications':     Icons.notifications,
    'settings':          Icons.settings,
    'search':            Icons.search,
    'star':              Icons.star,
    'add':               Icons.add,
    'flag':              Icons.flag,
    'shield':            Icons.shield,
    'message':           Icons.message,
    'chat':              Icons.chat,
    'location_on':       Icons.location_on,
    'bar_chart':         Icons.bar_chart,
    'timeline':          Icons.timeline,
    'calendar_today':    Icons.calendar_today,
    'fitness_center':    Icons.fitness_center,
    'directions_run':    Icons.directions_run,
    'login':             Icons.login,
    'workspace_premium': Icons.workspace_premium,
    'sports':            Icons.sports,
    'sports_soccer':     Icons.sports_soccer,
    'sports_basketball': Icons.sports_basketball,
    'sports_tennis':     Icons.sports_tennis,
    'sports_volleyball': Icons.sports_volleyball,
  };

  /// Los iconos del catálogo del panel web, con el nombre de CoreUI con que el backend los guarda (`cilSoccer`…). Son
  /// los mismos 139 que ofrece el selector de la pantalla «Menús»: uno que falte aquí se vería como el balón genérico.
  static const Map<String, IconData> _coreUiIcons = {
    'cilAddressBook':          Icons.contacts,
    'cilAlarm':                Icons.alarm,
    'cilApplications':         Icons.apps,
    'cilApplicationsSettings': Icons.settings_applications,
    'cilApps':                 Icons.widgets,
    'cilBadge':                Icons.badge,
    'cilBank':                 Icons.account_balance,
    'cilBarChart':             Icons.bar_chart,
    'cilBaseball':             Icons.sports_baseball,
    'cilBasket':               Icons.shopping_basket,
    'cilBasketball':           Icons.sports_basketball,
    'cilBell':                 Icons.notifications,
    'cilBike':                 Icons.pedal_bike,
    'cilBolt':                 Icons.bolt,
    'cilBook':                 Icons.menu_book,
    'cilBookmark':             Icons.bookmark,
    'cilBowling':              Icons.album,
    'cilBuilding':             Icons.apartment,
    'cilBullhorn':             Icons.campaign,
    'cilBusAlt':               Icons.directions_bus,
    'cilCalculator':           Icons.calculate,
    'cilCalendar':             Icons.event,
    'cilCalendarCheck':        Icons.event_available,
    'cilCamera':               Icons.photo_camera,
    'cilCart':                 Icons.shopping_cart,
    'cilCash':                 Icons.payments,
    'cilChart':                Icons.bar_chart,
    'cilChartLine':            Icons.show_chart,
    'cilChartPie':             Icons.pie_chart,
    'cilChatBubble':           Icons.chat_bubble,
    'cilCheckCircle':          Icons.check_circle,
    'cilClipboard':            Icons.assignment,
    'cilClock':                Icons.schedule,
    'cilCloud':                Icons.cloud,
    'cilCode':                 Icons.code,
    'cilCoffee':               Icons.coffee,
    'cilCog':                  Icons.settings,
    'cilColumns':              Icons.view_column,
    'cilCompass':              Icons.explore,
    'cilContact':              Icons.contact_page,
    'cilCreditCard':           Icons.credit_card,
    'cilDescription':          Icons.description,
    'cilDiamond':              Icons.diamond,
    'cilDollar':               Icons.attach_money,
    'cilEducation':            Icons.school,
    'cilEnvelopeClosed':       Icons.mail,
    'cilEnvelopeOpen':         Icons.drafts,
    'cilEqualizer':            Icons.equalizer,
    'cilFile':                 Icons.insert_drive_file,
    'cilFilter':               Icons.filter_alt,
    'cilFingerprint':          Icons.fingerprint,
    'cilFire':                 Icons.local_fire_department,
    'cilFlagAlt':              Icons.flag,
    'cilFlightTakeoff':        Icons.flight_takeoff,
    'cilFolder':               Icons.folder,
    'cilFolderOpen':           Icons.folder_open,
    'cilFootball':             Icons.sports_football,
    'cilGamepad':              Icons.sports_esports,
    'cilGem':                  Icons.diamond_outlined,
    'cilGlobeAlt':             Icons.public,
    'cilGolf':                 Icons.sports_golf,
    'cilGraph':                Icons.insights,
    'cilGrid':                 Icons.grid_view,
    'cilGroup':                Icons.groups,
    'cilHandshake':            Icons.handshake,
    'cilHeart':                Icons.favorite,
    'cilHistory':              Icons.history,
    'cilHome':                 Icons.home,
    'cilHospital':             Icons.local_hospital,
    'cilHouse':                Icons.stadium,
    'cilImage':                Icons.image,
    'cilIndustry':             Icons.factory,
    'cilInfo':                 Icons.info,
    'cilInstitution':          Icons.domain,
    'cilLanguage':             Icons.language,
    'cilLaptop':               Icons.laptop,
    'cilLayers':               Icons.layers,
    'cilLeaf':                 Icons.eco,
    'cilLibraryBuilding':      Icons.museum,
    'cilLightbulb':            Icons.lightbulb,
    'cilLink':                 Icons.link,
    'cilList':                 Icons.format_list_bulleted,
    'cilListNumbered':         Icons.format_list_numbered,
    'cilListRich':             Icons.list_alt,
    'cilLocationPin':          Icons.location_on,
    'cilLockLocked':           Icons.lock,
    'cilLockUnlocked':         Icons.lock_open,
    'cilMap':                  Icons.map,
    'cilMedicalCross':         Icons.medical_services,
    'cilMenu':                 Icons.menu,
    'cilMobile':               Icons.smartphone,
    'cilMoney':                Icons.money,
    'cilMonitor':              Icons.monitor,
    'cilMoon':                 Icons.dark_mode,
    'cilMovie':                Icons.movie,
    'cilMusicNote':            Icons.music_note,
    'cilNewspaper':            Icons.newspaper,
    'cilNotes':                Icons.sticky_note_2,
    'cilOptions':              Icons.tune,
    'cilPaperPlane':           Icons.send,
    'cilPeople':               Icons.people,
    'cilPhone':                Icons.phone,
    'cilPrint':                Icons.print,
    'cilPuzzle':               Icons.extension,
    'cilRestaurant':           Icons.restaurant,
    'cilRoom':                 Icons.meeting_room,
    'cilRunning':              Icons.directions_run,
    'cilSchool':               Icons.cast_for_education,
    'cilScreenDesktop':        Icons.desktop_windows,
    'cilSettings':             Icons.settings,
    'cilShieldAlt':            Icons.shield,
    'cilSitemap':              Icons.account_tree,
    'cilSoccer':               Icons.sports_soccer,
    'cilSpeech':               Icons.forum,
    'cilSpeedometer':          Icons.speed,
    'cilSpreadsheet':          Icons.table_chart,
    'cilStar':                 Icons.star,
    'cilStorage':              Icons.storage,
    'cilSun':                  Icons.light_mode,
    'cilSwimming':             Icons.pool,
    'cilSync':                 Icons.sync,
    'cilTag':                  Icons.label,
    'cilTags':                 Icons.sell,
    'cilTask':                 Icons.task_alt,
    'cilTennis':               Icons.sports_tennis,
    'cilThumbUp':              Icons.thumb_up,
    'cilTransfer':             Icons.swap_horiz,
    'cilTranslate':            Icons.translate,
    'cilTruck':                Icons.local_shipping,
    'cilUser':                 Icons.person,
    'cilUserFollow':           Icons.person_add_alt_1,
    'cilUserPlus':             Icons.person_add,
    'cilVideo':                Icons.videocam,
    'cilViewModule':           Icons.view_module,
    'cilViewQuilt':            Icons.view_quilt,
    'cilWalk':                 Icons.directions_walk,
    'cilWallet':               Icons.account_balance_wallet,
    'cilWarning':              Icons.warning_amber,
    'cilXCircle':              Icons.cancel,
  };

  /// Los nombres de ese catálogo, en el orden del panel web (el del selector de iconos).
  static List<String> get coreUiIconNames => List.unmodifiable(_coreUiIcons.keys);

  /// Verdadero si el nombre es uno del catálogo (los de la app móvil, como `home`, no lo son).
  static bool isCoreUiIcon(String? name) => _coreUiIcons.containsKey(name);

  static const Map<String, IconData> _outlinedIcons = {
    'home':          Icons.home_outlined,
    'leaderboard':   Icons.leaderboard_outlined,
    'person':        Icons.person_outline,
    'group':         Icons.group_outlined,
    'event':         Icons.event_outlined,
    'notifications': Icons.notifications_outlined,
    'settings':      Icons.settings_outlined,
    'search':        Icons.search_outlined,
    'star':          Icons.star_outline,
    'flag':          Icons.flag_outlined,
    'shield':        Icons.shield_outlined,
    'military_tech': Icons.military_tech_outlined,
  };

  static IconData iconFromString(String? name) =>
      _filledIcons[name] ?? _coreUiIcons[name] ?? Icons.sports;

  static IconData iconOutlinedFromString(String? name) =>
      _outlinedIcons[name] ?? iconFromString(name);
}
