import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NavigationService {
  static FlutterTts? _flutterTts;
  static bool _isSpeaking = false;

  // Initialize Text-to-Speech
  static Future<void> initTTS() async {
    _flutterTts = FlutterTts();

    await _flutterTts!.setLanguage("en-US");
    await _flutterTts!.setSpeechRate(0.5); // Normal speed
    await _flutterTts!.setVolume(1.0);
    await _flutterTts!.setPitch(1.0);

    // Set voice to female (if available)
    try {
      await _flutterTts!
          .setVoice({"name": "en-US-language", "locale": "en-US"});
    } catch (e) {
      print('Voice setting error: $e');
    }
  }

  // Speak navigation instruction
  static Future<void> speak(String text) async {
    if (_flutterTts == null) await initTTS();
    if (_isSpeaking) return;

    _isSpeaking = true;
    await _flutterTts!.speak(text);

    // Reset speaking flag after delay
    Future.delayed(const Duration(seconds: 3), () {
      _isSpeaking = false;
    });
  }

  // Stop speaking
  static Future<void> stopSpeaking() async {
    if (_flutterTts != null) {
      await _flutterTts!.stop();
      _isSpeaking = false;
    }
  }

  // Get route from OSRM (Open Source Routing Machine) - FREE!
  static Future<Map<String, dynamic>?> getRoute(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson&steps=true&annotations=true',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['code'] == 'Ok' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final legs = route['legs'][0];
          final steps = legs['steps'] as List;

          // Extract route points
          final coordinates = route['geometry']['coordinates'] as List;
          final routePoints = coordinates.map((coord) {
            return LatLng(coord[1], coord[0]);
          }).toList();

          // Extract turn-by-turn instructions
          final instructions = steps.map((step) {
            return {
              'instruction': step['maneuver']['instruction'] ?? 'Continue',
              'distance': step['distance'],
              'duration': step['duration'],
              'type': step['maneuver']['type'],
              'modifier': step['maneuver']['modifier'],
              'location': LatLng(
                step['maneuver']['location'][1],
                step['maneuver']['location'][0],
              ),
            };
          }).toList();

          return {
            'routePoints': routePoints,
            'instructions': instructions,
            'distance': route['distance'], // in meters
            'duration': route['duration'], // in seconds
          };
        }
      }
      return null;
    } catch (e) {
      print('Route error: $e');
      return null;
    }
  }

  // Calculate bearing between two points
  static double calculateBearing(LatLng start, LatLng end) {
    final startLat = _toRadians(start.latitude);
    final startLng = _toRadians(start.longitude);
    final endLat = _toRadians(end.latitude);
    final endLng = _toRadians(end.longitude);

    final dLng = endLng - startLng;

    final y = sin(dLng) * cos(endLat);
    final x =
        cos(startLat) * sin(endLat) - sin(startLat) * cos(endLat) * cos(dLng);

    final bearing = atan2(y, x);
    return (_toDegrees(bearing) + 360) % 360;
  }

  // Get direction text from bearing
  static String getDirectionFromBearing(double bearing) {
    if (bearing >= 337.5 || bearing < 22.5) return 'North';
    if (bearing >= 22.5 && bearing < 67.5) return 'Northeast';
    if (bearing >= 67.5 && bearing < 112.5) return 'East';
    if (bearing >= 112.5 && bearing < 157.5) return 'Southeast';
    if (bearing >= 157.5 && bearing < 202.5) return 'South';
    if (bearing >= 202.5 && bearing < 247.5) return 'Southwest';
    if (bearing >= 247.5 && bearing < 292.5) return 'West';
    if (bearing >= 292.5 && bearing < 337.5) return 'Northwest';
    return 'North';
  }

  // Format distance
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  // Format duration
  static String formatDuration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = (minutes / 60).floor();
      final mins = minutes % 60;
      return '$hours hr $mins min';
    }
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
  static double _toDegrees(double radians) => radians * 180 / pi;

  // Calculate distance between two points
  static double calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371000; // meters

    final lat1 = _toRadians(start.latitude);
    final lat2 = _toRadians(end.latitude);
    final dLat = _toRadians(end.latitude - start.latitude);
    final dLon = _toRadians(end.longitude - start.longitude);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }
}
