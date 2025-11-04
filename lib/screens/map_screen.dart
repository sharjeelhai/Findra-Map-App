import 'dart:math';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../providers/map_provider.dart';
import '../providers/navigation_provider.dart';
import '../widgets/map_controls.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/navigation_panel.dart';
import '../services/geocoding_service.dart';
import '../utils/colors.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  MapLibreMapController? _mapController;
  final Map<String, Symbol> _symbols = {};
  Symbol? _userLocationSymbol;
  Symbol? _destinationSymbol;
  Line? _routeLine;

  String? _currentStreet;
  String? _currentArea;
  List<Map<String, dynamic>> _nearbyPOIs = [];
  bool _isLoadingSurroundings = false;

  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();

    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );

    _fabAnimationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final position = await locationProvider.getCurrentLocation();

    if (position != null) {
      final userLatLng = LatLng(position.latitude, position.longitude);

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(userLatLng, 16.0),
      );

      await _loadSurroundingInfo(userLatLng);

      locationProvider.startTracking();
      _listenToLocationChanges();
    }
  }

  void _listenToLocationChanges() {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);

    locationProvider.addListener(() {
      final position = locationProvider.currentPosition;
      if (position != null) {
        final userLatLng = LatLng(position.latitude, position.longitude);
        _updateUserMarker(userLatLng);

        // Update navigation if active
        if (navProvider.isNavigating) {
          navProvider.updateCurrentLocation(userLatLng);
        } else {
          _loadSurroundingInfo(userLatLng);
        }
      }
    });
  }

  Future<void> _updateUserMarker(LatLng position) async {
    if (_mapController == null) return;

    if (_userLocationSymbol != null) {
      await _mapController!.removeSymbol(_userLocationSymbol!);
    }

    _userLocationSymbol = await _mapController!.addSymbol(
      SymbolOptions(
        geometry: position,
        iconImage: 'marker-15',
        iconSize: 2.5,
        iconColor: '#0000FF',
        textField: '📍 You',
        textOffset: const Offset(0, 2),
        textAnchor: 'top',
        textColor: '#0000FF',
        textSize: 12.0,
      ),
    );
  }

  Future<void> _loadSurroundingInfo(LatLng position) async {
    if (_isLoadingSurroundings) return;

    setState(() {
      _isLoadingSurroundings = true;
    });

    try {
      final address =
          await GeocodingService.getAddressFromCoordinates(position);

      if (address != null) {
        final addressParts = address.split(',');
        setState(() {
          _currentStreet = addressParts.isNotEmpty
              ? addressParts[0].trim()
              : 'Unknown Street';
          _currentArea = addressParts.length > 1 ? addressParts[1].trim() : '';
        });
      }

      final pois = await GeocodingService.getAllNearbyPOIs(position);

      setState(() {
        _nearbyPOIs = pois;
      });

      await _addSurroundingMarkers(pois);
    } catch (e) {
      print('Error loading surroundings: $e');
    } finally {
      setState(() {
        _isLoadingSurroundings = false;
      });
    }
  }

  Future<void> _addSurroundingMarkers(List<Map<String, dynamic>> pois) async {
    if (_mapController == null) return;

    for (var symbol in _symbols.values) {
      await _mapController!.removeSymbol(symbol);
    }
    _symbols.clear();

    int markerCount = 0;
    for (var poi in pois.take(30)) {
      if (markerCount >= 30) break;

      final String markerId =
          'poi_${DateTime.now().millisecondsSinceEpoch}_$markerCount';

      try {
        final symbol = await _mapController!.addSymbol(
          SymbolOptions(
            geometry: LatLng(poi['lat'], poi['lon']),
            iconImage: 'marker-15',
            iconSize: 1.5,
            iconColor: _getColorForType(poi['type']),
            textField: _getShortName(poi['name']),
            textOffset: const Offset(0, 1.5),
            textAnchor: 'top',
            textColor: '#333333',
            textSize: 9.0,
          ),
        );

        _symbols[markerId] = symbol;
        markerCount++;
      } catch (e) {
        print('Error adding marker: $e');
      }
    }
  }

  String _getShortName(String fullName) {
    final parts = fullName.split(',');
    final name = parts.isNotEmpty ? parts[0] : fullName;
    return name.length > 20 ? '${name.substring(0, 20)}...' : name;
  }

  String _getColorForType(String? type) {
    switch (type?.toLowerCase()) {
      case 'restaurant':
      case 'cafe':
        return '#FF6B6B';
      case 'shop':
      case 'supermarket':
        return '#4ECDC4';
      case 'hospital':
      case 'pharmacy':
        return '#95E1D3';
      case 'bank':
      case 'atm':
        return '#F38181';
      case 'school':
        return '#AA96DA';
      case 'hotel':
        return '#FCBAD3';
      case 'fuel':
        return '#FFD93D';
      default:
        return '#6C5CE7';
    }
  }

  void _onMapCreated(MapLibreMapController controller) {
    _mapController = controller;
    Provider.of<MapProvider>(context, listen: false)
        .setMapController(controller);
    controller.onSymbolTapped.add(_onSymbolTapped);
  }

  void _onSymbolTapped(Symbol symbol) {
    final poiName = symbol.options.textField ?? 'Unknown';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(poiName),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _onMapClick(Point<double> point, LatLng coordinates) async {
    Provider.of<MapProvider>(context, listen: false)
        .setSelectedLocation(coordinates);
    await _loadSurroundingInfo(coordinates);
  }

  // NEW: Start navigation to a location
  Future<void> _startNavigation(
      LatLng destination, String destinationName) async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);
    final position = locationProvider.currentPosition;

    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enable location first'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 15),
                Text('Calculating route...'),
              ],
            ),
          ),
        ),
      ),
    );

    final userLatLng = LatLng(position.latitude, position.longitude);
    final success = await navProvider.startNavigation(
      userLatLng,
      destination,
      destinationName,
    );

    // ignore: use_build_context_synchronously
    Navigator.pop(context); // Close loading dialog

    if (success) {
      // Draw route on map
      await _drawRoute(navProvider.routePoints);

      // Add destination marker
      await _addDestinationMarker(destination, destinationName);

      // Fit map to show route
      await _fitMapToRoute(userLatLng, destination);

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Navigation started'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not find route'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _drawRoute(List<LatLng> routePoints) async {
    if (_mapController == null || routePoints.isEmpty) return;

    // Remove old route
    if (_routeLine != null) {
      await _mapController!.removeLine(_routeLine!);
    }

    // Draw new route
    _routeLine = await _mapController!.addLine(
      LineOptions(
        geometry: routePoints,
        lineColor: "#1E88E5",
        lineWidth: 6.0,
        lineOpacity: 0.8,
      ),
    );
  }

  Future<void> _addDestinationMarker(LatLng position, String name) async {
    if (_mapController == null) return;

    // Remove old destination marker
    if (_destinationSymbol != null) {
      await _mapController!.removeSymbol(_destinationSymbol!);
    }

    _destinationSymbol = await _mapController!.addSymbol(
      SymbolOptions(
        geometry: position,
        iconImage: 'marker-15',
        iconSize: 2.5,
        iconColor: '#FF0000',
        textField: '🎯 $name',
        textOffset: const Offset(0, 2),
        textAnchor: 'top',
        textColor: '#FF0000',
        textSize: 12.0,
      ),
    );
  }

  Future<void> _fitMapToRoute(LatLng start, LatLng end) async {
    if (_mapController == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        start.latitude < end.latitude ? start.latitude : end.latitude,
        start.longitude < end.longitude ? start.longitude : end.longitude,
      ),
      northeast: LatLng(
        start.latitude > end.latitude ? start.latitude : end.latitude,
        start.longitude > end.longitude ? start.longitude : end.longitude,
      ),
    );

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds,
          top: 100, bottom: 400, left: 50, right: 50),
    );
  }

  Future<void> _goToMyLocation() async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final position = await locationProvider.getCurrentLocation();

    if (position != null && _mapController != null) {
      final userLatLng = LatLng(position.latitude, position.longitude);

      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(userLatLng, 16.0),
        duration: const Duration(milliseconds: 1000),
      );

      await _loadSurroundingInfo(userLatLng);
    }
  }

  void _clearAllMarkers() {
    if (_mapController != null) {
      for (var symbol in _symbols.values) {
        _mapController!.removeSymbol(symbol);
      }
      setState(() {
        _symbols.clear();
        _nearbyPOIs = [];
      });
    }
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.7749, -122.4194),
              zoom: 12.0,
            ),
            styleString: 'https://demotiles.maplibre.org/style.json',
            myLocationEnabled: true,
            myLocationTrackingMode: MyLocationTrackingMode.trackingGps,
            onMapClick: _onMapClick,
            compassEnabled: true,
            minMaxZoomPreference: const MinMaxZoomPreference(0, 20),
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
          ),

          // Search Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            right: 10,
            child: SearchBarWidget(
              onLocationSelected: (LatLng location, String placeName) async {
                await _mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(location, 15.0),
                );

                // Show navigation option
                _showNavigationDialog(location, placeName);
              },
            ),
          ),

          // Map Controls
          Positioned(
            right: 10,
            bottom: 200,
            child: MapControls(
              onZoomIn: () {
                _mapController?.animateCamera(CameraUpdate.zoomIn());
              },
              onZoomOut: () {
                _mapController?.animateCamera(CameraUpdate.zoomOut());
              },
              onLayersToggle: () {
                _showMapStyleDialog();
              },
            ),
          ),

          // Navigation Panel (NEW!)
          Consumer<NavigationProvider>(
            builder: (context, navProvider, child) {
              if (navProvider.isNavigating) {
                return const Positioned(
                  top: 100,
                  left: 10,
                  right: 10,
                  child: NavigationPanel(),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Surrounding Info Panel
          Consumer<NavigationProvider>(
            builder: (context, navProvider, child) {
              if (!navProvider.isNavigating) {
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SurroundingInfoPanel(
                    currentStreet: _currentStreet,
                    currentArea: _currentArea,
                    nearbyPOIs: _nearbyPOIs,
                    isLoading: _isLoadingSurroundings,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          if (_isLoadingSurroundings)
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      // ignore: deprecated_member_use
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('Loading surroundings...'),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ScaleTransition(
            scale: _fabAnimation,
            child: FloatingActionButton(
              heroTag: 'location',
              onPressed: _goToMyLocation,
              child: const Icon(Icons.my_location),
            ),
          ),
          const SizedBox(height: 10),
          ScaleTransition(
            scale: _fabAnimation,
            child: FloatingActionButton(
              heroTag: 'clear',
              onPressed: _clearAllMarkers,
              backgroundColor: AppColors.error,
              child: const Icon(Icons.clear_all),
            ),
          ),
        ],
      ),
    );
  }

  void _showNavigationDialog(LatLng destination, String placeName) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                placeName.split(',').first,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _startNavigation(destination, placeName.split(',').first);
                },
                icon: const Icon(Icons.navigation),
                label: const Text('Start Navigation'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMapStyleDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Map Styles',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildStyleOption('Default', Icons.map),
              _buildStyleOption('Streets', Icons.location_city),
              _buildStyleOption('Satellite', Icons.satellite),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStyleOption(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title style selected'),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      },
    );
  }
}

class SurroundingInfoPanel extends StatelessWidget {
  final String? currentStreet;
  final String? currentArea;
  final List<Map<String, dynamic>> nearbyPOIs;
  final bool isLoading;

  // ignore: use_super_parameters
  const SurroundingInfoPanel({
    Key? key,
    this.currentStreet,
    this.currentArea,
    this.nearbyPOIs = const [],
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            // ignore: deprecated_member_use
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Loading surroundings...'),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                currentStreet ?? 'Unknown Street',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (currentArea != null && currentArea!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    currentArea!,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'Nearby Places',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 140,
                child: nearbyPOIs.isEmpty
                    ? const Center(child: Text('No nearby places found'))
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: nearbyPOIs.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final poi = nearbyPOIs[index];
                          final name = (poi['name'] ?? 'Unknown') as String;
                          final type = (poi['type'] ?? '') as String;
                          return Container(
                            width: 220,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black12),
                              boxShadow: [
                                // ignore: deprecated_member_use
                                BoxShadow(
                                    // ignore: deprecated_member_use
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 4),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  type,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    // Optionally allow tapping the POI for more actions
                                  },
                                  child: const Text('Details'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
