import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../services/navigation_service.dart';

class NavigationProvider with ChangeNotifier {
  bool _isNavigating = false;
  LatLng? _destination;
  List<LatLng> _routePoints = [];
  List<Map<String, dynamic>> _instructions = [];
  int _currentStepIndex = 0;
  double _totalDistance = 0;
  double _totalDuration = 0;
  double _remainingDistance = 0;
  String _currentInstruction = '';

  bool get isNavigating => _isNavigating;
  LatLng? get destination => _destination;
  List<LatLng> get routePoints => _routePoints;
  List<Map<String, dynamic>> get instructions => _instructions;
  int get currentStepIndex => _currentStepIndex;
  double get totalDistance => _totalDistance;
  double get totalDuration => _totalDuration;
  double get remainingDistance => _remainingDistance;
  String get currentInstruction => _currentInstruction;

  Future<bool> startNavigation(
      LatLng start, LatLng end, String destinationName) async {
    _destination = end;

    // Get route
    final routeData = await NavigationService.getRoute(start, end);

    if (routeData == null) {
      return false;
    }

    _routePoints = routeData['routePoints'];
    _instructions = routeData['instructions'];
    _totalDistance = routeData['distance'];
    _totalDuration = routeData['duration'];
    _remainingDistance = _totalDistance;
    _currentStepIndex = 0;
    _isNavigating = true;

    // Announce start
    await NavigationService.speak('Starting navigation to $destinationName. '
        'Total distance: ${NavigationService.formatDistance(_totalDistance)}. '
        'Estimated time: ${NavigationService.formatDuration(_totalDuration)}.');

    // Announce first instruction
    if (_instructions.isNotEmpty) {
      _currentInstruction = _instructions[0]['instruction'];
      await NavigationService.speak(_currentInstruction);
    }

    notifyListeners();
    return true;
  }

  void updateCurrentLocation(LatLng currentLocation) {
    if (!_isNavigating || _instructions.isEmpty) return;

    // Check if we've reached current step
    final currentStep = _instructions[_currentStepIndex];
    final stepLocation = currentStep['location'] as LatLng;
    final distanceToStep = NavigationService.calculateDistance(
      currentLocation,
      stepLocation,
    );

    // If within 30 meters of next step, move to next instruction
    if (distanceToStep < 30 && _currentStepIndex < _instructions.length - 1) {
      _currentStepIndex++;
      _currentInstruction = _instructions[_currentStepIndex]['instruction'];

      // Announce new instruction
      NavigationService.speak(_currentInstruction);
    }

    // Calculate remaining distance
    if (_destination != null) {
      _remainingDistance = NavigationService.calculateDistance(
        currentLocation,
        _destination!,
      );

      // Check if reached destination (within 20 meters)
      if (_remainingDistance < 20) {
        _arrivedAtDestination();
      }
    }

    notifyListeners();
  }

  void _arrivedAtDestination() {
    NavigationService.speak('You have arrived at your destination');
    stopNavigation();
  }

  void stopNavigation() {
    _isNavigating = false;
    _destination = null;
    _routePoints = [];
    _instructions = [];
    _currentStepIndex = 0;
    _totalDistance = 0;
    _totalDuration = 0;
    _remainingDistance = 0;
    _currentInstruction = '';

    NavigationService.stopSpeaking();
    notifyListeners();
  }

  Map<String, dynamic>? getNextInstruction() {
    if (_currentStepIndex < _instructions.length - 1) {
      return _instructions[_currentStepIndex + 1];
    }
    return null;
  }
}
