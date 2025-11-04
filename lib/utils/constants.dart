import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Findra';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Navigate Your World';

  static const double defaultZoom = 14.0;
  static const double minZoom = 0.0;
  static const double maxZoom = 20.0;
  static const double defaultLatitude = 37.7749;
  static const double defaultLongitude = -122.4194;

  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 1000);

  static const String defaultMapStyle =
      'https://demotiles.maplibre.org/style.json';
  static const String streetsMapStyle =
      'https://tiles.openfreemap.org/styles/liberty';

  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String userAgent = 'Findra-App/1.0';

  static const int locationUpdateInterval = 5000;
  static const double locationDistanceFilter = 10.0;

  static const double borderRadius = 15.0;
  static const double cardElevation = 4.0;
  static const EdgeInsets defaultPadding = EdgeInsets.all(16.0);
}

class MapCategories {
  static const List<Map<String, dynamic>> categories = [
    {'name': 'Restaurants', 'icon': Icons.restaurant, 'query': 'restaurant'},
    {'name': 'Hotels', 'icon': Icons.hotel, 'query': 'hotel'},
    {
      'name': 'Gas Stations',
      'icon': Icons.local_gas_station,
      'query': 'gas_station'
    },
    {'name': 'Hospitals', 'icon': Icons.local_hospital, 'query': 'hospital'},
    {'name': 'ATM', 'icon': Icons.atm, 'query': 'atm'},
    {'name': 'Parking', 'icon': Icons.local_parking, 'query': 'parking'},
    {'name': 'Shopping', 'icon': Icons.shopping_bag, 'query': 'shopping'},
    {'name': 'Cafe', 'icon': Icons.local_cafe, 'query': 'cafe'},
  ];
}
