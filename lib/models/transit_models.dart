import 'package:mapbox_gl/mapbox_gl.dart';

class TransitRoute {
  final String routeId;
  final String routeName;
  final List<TransitStop> stops;
  final String transportType; // bus, train, etc.
  final List<OperatingHours> schedule;
  final double fare;
  final String operator;
  final List<LatLng> routePoints;

  TransitRoute({
    required this.routeId,
    required this.routeName,
    required this.stops,
    required this.transportType,
    required this.schedule,
    required this.fare,
    required this.operator,
    required this.routePoints,
  });

  // Factory method to create from JSON
  factory TransitRoute.fromJson(Map<String, dynamic> json) {
    return TransitRoute(
      routeId: json['routeId'],
      routeName: json['routeName'],
      stops: (json['stops'] as List).map((stop) => TransitStop.fromJson(stop)).toList(),
      transportType: json['transportType'],
      schedule: (json['schedule'] as List).map((hours) => OperatingHours.fromJson(hours)).toList(),
      fare: json['fare'].toDouble(),
      operator: json['operator'],
      routePoints: (json['routePoints'] as List).map((point) => 
        LatLng(point['latitude'], point['longitude'])).toList(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'routeId': routeId,
      'routeName': routeName,
      'stops': stops.map((stop) => stop.toJson()).toList(),
      'transportType': transportType,
      'schedule': schedule.map((hours) => hours.toJson()).toList(),
      'fare': fare,
      'operator': operator,
      'routePoints': routePoints.map((point) => 
        {'latitude': point.latitude, 'longitude': point.longitude}).toList(),
    };
  }
}

class TransitStop {
  final String stopId;
  final String stopName;
  final LatLng location;
  final List<String> routesServing;
  final Map<String, String> localNameTranslations; // Arabic, Kurdish, English

  TransitStop({
    required this.stopId,
    required this.stopName,
    required this.location,
    required this.routesServing,
    required this.localNameTranslations,
  });

  // Factory method to create from JSON
  factory TransitStop.fromJson(Map<String, dynamic> json) {
    return TransitStop(
      stopId: json['stopId'],
      stopName: json['stopName'],
      location: LatLng(json['location']['latitude'], json['location']['longitude']),
      routesServing: List<String>.from(json['routesServing']),
      localNameTranslations: Map<String, String>.from(json['localNameTranslations']),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'stopId': stopId,
      'stopName': stopName,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
      },
      'routesServing': routesServing,
      'localNameTranslations': localNameTranslations,
    };
  }
}

class OperatingHours {
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final int frequencyMinutes;

  OperatingHours({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.frequencyMinutes,
  });

  // Factory method to create from JSON
  factory OperatingHours.fromJson(Map<String, dynamic> json) {
    return OperatingHours(
      dayOfWeek: json['dayOfWeek'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      frequencyMinutes: json['frequencyMinutes'],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'frequencyMinutes': frequencyMinutes,
    };
  }
}

class ServiceAlert {
  final String alertId;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> affectedRoutes;
  final AlertSeverity severity;

  ServiceAlert({
    required this.alertId,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.affectedRoutes,
    required this.severity,
  });
  
  // Utility getter to check if alert is currently active
  bool get isActive => 
    startTime.isBefore(DateTime.now()) && 
    endTime.isAfter(DateTime.now());
    
  // Factory method to create from JSON
  factory ServiceAlert.fromJson(Map<String, dynamic> json) {
    return ServiceAlert(
      alertId: json['alertId'],
      title: json['title'],
      description: json['description'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      affectedRoutes: List<String>.from(json['affectedRoutes']),
      severity: AlertSeverity.values.byName(json['severity']),
    );
  }
  
  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'alertId': alertId,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'affectedRoutes': affectedRoutes,
      'severity': severity.name,
    };
  }
}

enum AlertSeverity {
  info,
  warning,
  critical,
}

