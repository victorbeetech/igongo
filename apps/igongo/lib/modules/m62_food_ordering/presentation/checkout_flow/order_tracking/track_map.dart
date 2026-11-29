// The transit map on the tracker: OpenStreetMap tiles with the rider's dot
// while the order is on the road, and the delivery point's dot otherwise.
// Read-only: the guest looks, and does not pick a point.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../map/map_setup.dart';
import '../../../domain/track_coords.dart';

/// The tracker's map. [rider] is drawn in the brand colour, [destination] in white with a brand ring.
class TrackMap extends StatefulWidget {
  /// Creates the map. At least one of [rider] and [destination] should be set; the camera centres on the rider first.
  const TrackMap({super.key, required this.rider, required this.destination});

  /// The rider's last position, or null when the delivery is not on the road.
  final TrackCoords? rider;

  /// The delivery point, or null when the place has no map point.
  final TrackCoords? destination;

  @override
  State<TrackMap> createState() => _TrackMapState();
}

class _TrackMapState extends State<TrackMap> {
  /// The map's controller, set once the map has been created.
  MapLibreMapController? _controller;

  /// False until the style has loaded, so the spinner shows meanwhile.
  bool _ready = false;

  /// Keeps the controller for drawing the dots.
  void _onMapCreated(MapLibreMapController controller) => _controller = controller;

  /// The style is ready: show the map and draw the dots.
  void _onStyleLoaded() {
    setState(() => _ready = true);
    _drawDots();
  }

  /// Draws the rider's dot and the delivery point's dot, when they are known.
  Future<void> _drawDots() async {
    // Step 1: nothing to draw until the map exists.
    final controller = _controller;
    if (controller == null) return;
    // Step 2: the brand colour as hex text, read before any await.
    final color = Theme.of(context).colorScheme.primary;
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    // Step 3: the rider in the brand colour, the delivery point white with a brand ring.
    final rider = widget.rider;
    if (rider != null) {
      await controller.addCircle(
        CircleOptions(
          geometry: LatLng(rider.lat, rider.lng),
          circleColor: hex,
          circleRadius: 9,
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 2,
        ),
      );
    }
    final destination = widget.destination;
    if (destination != null) {
      await controller.addCircle(
        CircleOptions(
          geometry: LatLng(destination.lat, destination.lng),
          circleColor: '#FFFFFF',
          circleRadius: 7,
          circleStrokeColor: hex,
          circleStrokeWidth: 3,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Step 1: centre on the rider when on the road, else on the delivery point, else the default start.
    final centre = widget.rider ?? widget.destination;
    final start = centre == null ? kMapStartPoint : LatLng(centre.lat, centre.lng);
    return ClipRRect(
      borderRadius: BorderRadius.circular(IgongoRadius.lg),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            // Step 2: the map itself, with its tiles and no tap handling.
            MapLibreMap(
              styleString: mapStyle,
              initialCameraPosition: CameraPosition(target: start, zoom: kMapStartZoom),
              onMapCreated: _onMapCreated,
              onStyleLoadedCallback: _onStyleLoaded,
            ),
            // Step 3: a spinner until the style has loaded.
            if (!_ready) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
