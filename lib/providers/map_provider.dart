import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../models/marker_model.dart';

class MapProvider with ChangeNotifier {
  MapLibreMapController? _mapController;
  final List<MarkerModel> _markers = [];
  String _currentMapStyle = 'https://demotiles.maplibre.org/style.json';
  double _currentZoom = 14.0;
  LatLng? _selectedLocation;

  MapLibreMapController? get mapController => _mapController;
  List<MarkerModel> get markers => _markers;
  String get currentMapStyle => _currentMapStyle;
  double get currentZoom => _currentZoom;
  LatLng? get selectedLocation => _selectedLocation;

  void setMapController(MapLibreMapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  void addMarker(MarkerModel marker) {
    _markers.add(marker);
    notifyListeners();
  }

  void removeMarker(String markerId) {
    _markers.removeWhere((marker) => marker.id == markerId);
    notifyListeners();
  }

  void clearMarkers() {
    _markers.clear();
    notifyListeners();
  }

  void changeMapStyle(String styleUrl) {
    _currentMapStyle = styleUrl;
    notifyListeners();
  }

  void setZoom(double zoom) {
    _currentZoom = zoom;
    notifyListeners();
  }

  void setSelectedLocation(LatLng location) {
    _selectedLocation = location;
    notifyListeners();
  }

  Future<void> animateCamera(LatLng target, {double? zoom}) async {
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(target, zoom ?? _currentZoom),
    );
  }
}
