import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String areaType;
  final double latitude;
  final double longitude;
  final int population;
  final int nearbyHouses;
  final String roadAccessibility;
  final String mlStatus;
  final String? mlSeverity;
  final String? mlPriority;

  ReportModel({
    required this.id,
    required this.areaType,
    required this.latitude,
    required this.longitude,
    required this.population,
    required this.nearbyHouses,
    required this.roadAccessibility,
    required this.mlStatus,
    this.mlSeverity,
    this.mlPriority,
  });

  factory ReportModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ReportModel(
      id: doc.id,
      areaType: data["area_type"] ?? "",
      latitude: (data["latitude"] ?? 0).toDouble(),
      longitude: (data["longitude"] ?? 0).toDouble(),
      population: data["population"] ?? 0,
      nearbyHouses: data["nearby_houses"] ?? 0,
      roadAccessibility: data["road_accessibility"] ?? "",
      mlStatus: data["ml_status"] ?? "pending",
      mlSeverity: data["ml_severity"],
      mlPriority: data["ml_priority"],
    );
  }
}
