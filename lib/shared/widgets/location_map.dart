import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:de_rebote/core/theme/app_dimensions.dart';
import 'package:de_rebote/core/config/app_config.dart';
import 'package:de_rebote/core/theme/app_palette.dart';

/// El mapa de un lugar (un complejo, la cancha de un partido): su ubicación marcada sobre teselas de OpenStreetMap. Se puede mover y
/// acercar, pero no elegir otro punto: solo el organizador marca dónde queda.
class LocationMap extends StatelessWidget {
  static const double _height = 240;
  static const double _markerSize = 44;

  final double latitude;
  final double longitude;

  const LocationMap({super.key, required this.latitude, required this.longitude});

  @override
  Widget build(BuildContext context) {
    final position = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: _height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: position,
            initialZoom: AppConfig.mapComplexZoom,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.drag |
                  InteractiveFlag.pinchZoom |
                  InteractiveFlag.doubleTapZoom,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: AppConfig.mapTileUrlTemplate,
              userAgentPackageName: AppConfig.mapUserAgentPackageName,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: position,
                  width: _markerSize,
                  height: _markerSize,
                  // La punta del icono es lo que señala el punto, no su centro.
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    color: context.palette.liveInk,
                    size: _markerSize,
                  ),
                ),
              ],
            ),
            SimpleAttributionLayer.singleLink(text: AppConfig.mapAttribution, backgroundColor: context.palette.surface),
          ],
        ),
      ),
    );
  }
}
