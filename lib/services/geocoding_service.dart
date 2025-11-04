// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

class GeocodingService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  static Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    try {
      final url = Uri.parse('$_baseUrl/search?q=$query&format=json&limit=10');

      final response = await http.get(
        url,
        headers: {'User-Agent': 'Findra-App/1.0'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((item) => {
                  'name': item['display_name'],
                  'lat': double.parse(item['lat']),
                  'lon': double.parse(item['lon']),
                  'type': item['type'] ?? 'place',
                  'importance': item['importance'] ?? 0.0,
                })
            .toList();
      }
      return [];
    } catch (e) {
      print('Geocoding error: $e');
      return [];
    }
  }

  static Future<String?> getAddressFromCoordinates(LatLng position) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/reverse?lat=${position.latitude}&lon=${position.longitude}&format=json',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'Findra-App/1.0'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'];
      }
      return null;
    } catch (e) {
      print('Reverse geocoding error: $e');
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getNearbyPlaces(
    LatLng position,
    String category,
  ) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/search?q=$category&format=json&limit=20&'
        'lat=${position.latitude}&lon=${position.longitude}',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'Findra-App/1.0'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((item) => {
                  'name': item['display_name'],
                  'lat': double.parse(item['lat']),
                  'lon': double.parse(item['lon']),
                  'type': item['type'] ?? category,
                })
            .toList();
      }
      return [];
    } catch (e) {
      print('Nearby places error: $e');
      return [];
    }
  }

  static Future getAllNearbyPOIs(LatLng position) async {}
}
