import 'package:maplibre_gl/maplibre_gl.dart';

class MarkerModel {
  final String id;
  final LatLng position;
  final String title;
  final String? description;
  final String? iconImage;
  final String? category;
  final DateTime createdAt;

  MarkerModel({
    required this.id,
    required this.position,
    required this.title,
    this.description,
    this.iconImage,
    this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'title': title,
      'description': description,
      'iconImage': iconImage,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MarkerModel.fromJson(Map<String, dynamic> json) {
    return MarkerModel(
      id: json['id'],
      position: LatLng(json['latitude'], json['longitude']),
      title: json['title'],
      description: json['description'],
      iconImage: json['iconImage'],
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
