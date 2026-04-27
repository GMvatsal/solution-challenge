import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A reusable widget that renders a Google Map centred on the
/// given [latitude] / [longitude] and places a single red marker there.
class MapView extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double height;

  const MapView({
    Key? key,
    required this.latitude,
    required this.longitude,
    this.height = 250,
  }) : super(key: key);

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final Completer<GoogleMapController> _controller = Completer();

  /// True while the GoogleMapController has not yet been handed to us.
  bool _isLoading = true;

  late final CameraPosition _initialCamera;
  late final Set<Marker> _markers;

  @override
  void initState() {
    super.initState();

    final target = LatLng(widget.latitude, widget.longitude);

    _initialCamera = CameraPosition(target: target, zoom: 15);

    _markers = {
      Marker(
        markerId: const MarkerId('report_location'),
        position: target,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Report Location'),
      ),
    };
  }

  /// Called once the underlying GoogleMap widget is ready.
  void _onMapCreated(GoogleMapController controller) {
    if (!_controller.isCompleted) {
      _controller.complete(controller);
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: _initialCamera,
              markers: _markers,
              onMapCreated: _onMapCreated,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
            ),

            // Loading overlay — shown until the map controller fires.
            if (_isLoading)
              Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text(
                        'Loading map…',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
