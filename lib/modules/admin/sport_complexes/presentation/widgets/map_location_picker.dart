import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sport_platform/core/config/app_config.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/services/external_launcher.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/sport_complexes/data/datasource/geocoding_service.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geo_point.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/geocoding_rules.dart';
import 'package:sport_platform/modules/admin/sport_complexes/domain/map_defaults.dart';
import 'package:sport_platform/shared/widgets/app_snackbar.dart';

/// Cómo terminó la última búsqueda de una dirección.
enum _SearchStatus { idle, noResults, failed }

/// El mapa donde se elige una posición: tocarlo, arrastrar el marcador, buscar una dirección (con el botón o Enter: nunca
/// mientras se escribe) o pegar coordenadas («-0.18, -78.46»). Son teselas gratuitas de OpenStreetMap, sin clave.
///
/// Nunca edita [point]: avisa lo que la persona elige ([onPointSelected]) y el formulario decide qué guarda. Cada punto
/// elegido pide su dirección al buscador y la propone con [onAddressSuggested]. No ofrece «usar mi ubicación actual»: la
/// app no incluye un paquete de geolocalización.
class MapLocationPicker extends StatefulWidget {
  /// La posición elegida; null mientras no hay ninguna.
  final GeoPoint? point;
  final ValueChanged<GeoPoint> onPointSelected;
  final ValueChanged<String> onAddressSuggested;
  final GeocodingService? geocodingService;

  const MapLocationPicker({super.key, required this.point, required this.onPointSelected, required this.onAddressSuggested, this.geocodingService});

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  static const double _mapHeight = 260;
  static const double _pinSize = AppSizes.touchTarget;

  late final GeocodingService _geocoding = widget.geocodingService ?? GeocodingService();
  final _mapController = MapController();
  final _searchController = TextEditingController();

  bool _isMapReady = false;
  bool _isSearching = false;
  List<GeocodingResult> _results = const [];
  _SearchStatus _searchStatus = _SearchStatus.idle;

  /// El punto mientras se arrastra el marcador; null el resto del tiempo (entonces manda [MapLocationPicker.point]).
  LatLng? _draggingPoint;

  /// Cuenta las peticiones de dirección: la respuesta de un punto que ya se reemplazó se descarta.
  int _addressRequest = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  LatLng _toLatLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

  /// La única forma de elegir una posición: la redondea, la mueve en el mapa si hace falta, avisa y pide su dirección.
  void _choose(GeoPoint rawPoint, {required bool recenter, bool lookUpAddress = true}) {
    final point = roundGeoPoint(GeoPoint(latitude: rawPoint.latitude, longitude: normalizeLongitude(rawPoint.longitude)));
    setState(() => _draggingPoint = null);
    if (recenter && _isMapReady) _mapController.move(_toLatLng(point), MapDefaults.selectedPointZoom);
    widget.onPointSelected(point);
    if (lookUpAddress) _requestAddress(point);
  }

  void _chooseFromMap(LatLng latLng) => _choose(GeoPoint(latitude: latLng.latitude, longitude: latLng.longitude), recenter: false);

  Future<void> _requestAddress(GeoPoint point) async {
    final request = ++_addressRequest;
    final language = context.locale.languageCode;
    try {
      final address = await _geocoding.reverse(point, language: language);
      if (!mounted || request != _addressRequest || address == null) return;
      widget.onAddressSuggested(address);
    } catch (error) {
      // La dirección solo se propone: sin ella el formulario sigue y la persona la escribe.
      AppLogger.warning('MapLocationPicker._requestAddress', error);
    }
  }

  /// Unas coordenadas escritas o pegadas van directo al mapa; cualquier otro texto se busca como dirección.
  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    final typedPoint = parseGeoPoint(query);
    if (typedPoint != null) {
      setState(() {
        _results = const [];
        _searchStatus = _SearchStatus.idle;
      });
      _choose(typedPoint, recenter: true);
      return;
    }
    await _searchAddress(query);
  }

  Future<void> _searchAddress(String query) async {
    final language = context.locale.languageCode;
    final nearTo = _visibleBounds();
    setState(() {
      _isSearching = true;
      _searchStatus = _SearchStatus.idle;
    });
    try {
      final results = await _geocoding.search(query, language: language, nearTo: nearTo);
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _results = results;
        _searchStatus = results.isEmpty ? _SearchStatus.noResults : _SearchStatus.idle;
      });
    } catch (error, stackTrace) {
      AppLogger.error('MapLocationPicker._searchAddress', error, stackTrace);
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _results = const [];
        _searchStatus = _SearchStatus.failed;
      });
    }
  }

  void _pickResult(GeocodingResult result) {
    setState(() => _results = const []);
    _addressRequest++;
    // Ya trae su dirección: pedirla otra vez gastaría una de las peticiones por segundo que permite el buscador.
    _choose(result.point, recenter: true, lookUpAddress: false);
    widget.onAddressSuggested(result.displayName);
  }

  GeoBounds? _visibleBounds() {
    if (!_isMapReady) return null;
    final bounds = _mapController.camera.visibleBounds;
    return GeoBounds(south: bounds.south, west: bounds.west, north: bounds.north, east: bounds.east);
  }

  Future<void> _openExternalMap(String url) async {
    final opened = await ExternalLauncher.open(Uri.parse(url));
    if (!opened && mounted) AppSnackbar.error(context, LocaleKeys.admin_sport_complexes_open_map_error.tr());
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSearchRow(),
        if (_results.isNotEmpty) _buildResults(),
        if (_searchStatus != _SearchStatus.idle) _buildSearchStatus(),
        const SizedBox(height: AppSpacing.sm),
        _buildMap(),
        const SizedBox(height: AppSpacing.sm),
        _buildFooter(),
      ],
    );
  }

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(hintText: LocaleKeys.admin_sport_complexes_map_picker_search_hint.tr(), prefixIcon: const Icon(Icons.search)),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: _isSearching ? null : _search,
          child: _isSearching
              ? Text(LocaleKeys.admin_sport_complexes_map_picker_searching.tr())
              : Text(LocaleKeys.admin_sport_complexes_map_picker_search.tr()),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: palette.line), borderRadius: BorderRadius.circular(AppRadius.compact)),
        child: Column(
          children: [
            for (final result in _results)
              ListTile(
                dense: true,
                title: Text(result.displayName, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption.copyWith(color: palette.ink)),
                onTap: () => _pickResult(result),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchStatus() {
    final message = _searchStatus == _SearchStatus.noResults
        ? LocaleKeys.admin_sport_complexes_map_picker_no_results
        : LocaleKeys.admin_sport_complexes_map_picker_search_failed;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(message.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.warnInk)),
    );
  }

  Widget _buildMap() {
    final point = widget.point;
    final markerPoint = _draggingPoint ?? (point == null ? null : _toLatLng(point));
    final initialCenter = _toLatLng(point ?? MapDefaults.defaultCenter);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: _mapHeight,
        // El mapa va dentro de una hoja que se desplaza: sin esto arrastrar sobre él desplazaría la hoja en vez de moverlo.
        child: RawGestureDetector(
          gestures: {EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(EagerGestureRecognizer.new, (_) {})},
          child: Semantics(
            label: LocaleKeys.admin_sport_complexes_map_picker_map_label.tr(),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: point == null ? MapDefaults.defaultZoom : MapDefaults.selectedPointZoom,
                maxZoom: MapDefaults.maxZoom,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                onMapReady: () => _isMapReady = true,
                onTap: (_, latLng) => _chooseFromMap(latLng),
              ),
              children: [
                TileLayer(urlTemplate: AppConfig.mapTileUrlTemplate, userAgentPackageName: AppConfig.mapUserAgentPackageName),
                if (markerPoint != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        key: const ValueKey('selected-location-pin'),
                        point: markerPoint,
                        width: _pinSize,
                        height: _pinSize,
                        // La punta del icono es lo que señala el punto, no su centro.
                        alignment: Alignment.topCenter,
                        child: _DraggablePin(
                          point: markerPoint,
                          onDragged: (dragged) => setState(() => _draggingPoint = dragged),
                          onDropped: _chooseFromMap,
                        ),
                      ),
                    ],
                  ),
                const SimpleAttributionWidget(source: Text(AppConfig.mapAttribution)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final palette = context.palette;
    final point = widget.point;
    if (point == null) {
      return Text(LocaleKeys.admin_sport_complexes_map_picker_hint_empty.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3));
    }
    final url = buildExternalMapUrl(MapDefaults.externalMapUrlTemplate, point);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.admin_sport_complexes_map_picker_coordinates.tr(namedArgs: {'coordinates': formatGeoPoint(point)}),
          style: AppTextStyles.caption.copyWith(color: palette.ink2),
        ),
        Text(LocaleKeys.admin_sport_complexes_map_picker_hint_adjust.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
        TextButton.icon(
          onPressed: () => _openExternalMap(url),
          icon: const Icon(Icons.open_in_new),
          label: Text(LocaleKeys.admin_sport_complexes_map_picker_open_external.tr()),
        ),
      ],
    );
  }
}

/// El marcador del mapa, que se puede arrastrar: flutter_map no mueve marcadores, así que se traduce lo que se arrastra en
/// píxeles a la posición que queda bajo la punta.
class _DraggablePin extends StatefulWidget {
  final LatLng point;
  final ValueChanged<LatLng> onDragged;
  final ValueChanged<LatLng> onDropped;

  const _DraggablePin({required this.point, required this.onDragged, required this.onDropped});

  @override
  State<_DraggablePin> createState() => _DraggablePinState();
}

class _DraggablePinState extends State<_DraggablePin> {
  Offset _startOffset = Offset.zero;
  Offset _dragged = Offset.zero;
  LatLng? _current;

  void _onPanStart(DragStartDetails details) {
    _startOffset = MapCamera.of(context).latLngToScreenOffset(widget.point);
    _dragged = Offset.zero;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    _dragged += details.delta;
    _current = MapCamera.of(context).screenOffsetToLatLng(_startOffset + _dragged);
    widget.onDragged(_current!);
  }

  void _onPanEnd(DragEndDetails details) {
    final dropped = _current;
    if (dropped != null) widget.onDropped(dropped);
    _current = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Icon(Icons.location_on, color: context.palette.liveInk, size: AppSizes.touchTarget),
    );
  }
}
