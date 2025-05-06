import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transit_models.dart';
import '../config/app_config.dart';

class TransitService {
  List<TransitRoute> _routes = [];
  List<TransitStop> _stops = [];
  List<ServiceAlert> _alerts = [];
  
  // Getter methods for data
  List<TransitRoute> get routes => _routes;
  List<TransitStop> get stops => _stops;
  List<ServiceAlert> get alerts => _alerts;
  
  // Initialize data from local assets or API
  Future<void> initializeData() async {
    try {
      // In a real app, this would fetch from API
      // For now, we'll load from a bundled asset
      await _loadLocalData();
      
      // Cache data for offline use
      await _cacheDataLocally();
    } catch (e) {
      print('Error initializing transit data: $e');
      // Try to load from cached data if online fetch fails
      await _loadFromCache();
    }
  }
  
  // Load transit data from local assets (demo data)
  Future<void> _loadLocalData() async {
    try {
      // In a real app, this would come from an API
      final routesJson = await rootBundle.loadString('assets/data/routes.json');
      final stopsJson = await rootBundle.loadString('assets/data/stops.json');
      
      final routesData = json.decode(routesJson) as List;
      final stopsData = json.decode(stopsJson) as List;
      
      _routes = routesData.map((route) => TransitRoute.fromJson(route)).toList();
      _stops = stopsData.map((stop) => TransitStop.fromJson(stop)).toList();
    } catch (e) {
      print('Error loading local transit data: $e');
      // Create some dummy data for demonstration
      _createDummyData();
    }
  }
  
  // Create dummy data for demonstration
  void _createDummyData() {
    // This is temporary until real data is available
    final baghdadCenter = LatLng(33.315215, 44.366359);
    
    // Create some stops
    final stop1 = TransitStop(
      stopId: 'stop1',
      stopName: 'Baghdad Central Station',
      location: baghdadCenter,
      routesServing: ['route1', 'route2'],
      localNameTranslations: {
        'ar': 'محطة بغداد المركزية',
        'ku': 'وێستگەی ناوەندی بەغدا',
        'en': 'Baghdad Central Station',
      },
    );
    
    final stop2 = TransitStop(
      stopId: 'stop2',
      stopName: 'Al Mansour District',
      location: LatLng(33.3027, 44.3168),
      routesServing: ['route1'],
      localNameTranslations: {
        'ar': 'حي المنصور',
        'ku': 'گەڕەکی مەنسوور',
        'en': 'Al Mansour District',
      },
    );
    
    _stops = [stop1, stop2];
    
    // Create a route
    final route1 = TransitRoute(
      routeId: 'route1',
      routeName: 'Baghdad Central - Al Mansour',
      stops: [stop1, stop2],
      transportType: 'bus',
      schedule: [
        OperatingHours(
          dayOfWeek: 'Monday-Friday',
          startTime: '06:00',
          endTime: '22:00',
          frequencyMinutes: 15,
        ),
      ],
      fare: 1000.0, // Iraqi Dinar
      operator: 'Baghdad Transit Authority',
      routePoints: [
        baghdadCenter,
        LatLng(33.3027, 44.3168),
      ],
    );
    
    _routes = [route1];
  }
  
  // Cache data locally for offline use
  Future<void> _cacheDataLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Convert routes and stops to JSON strings
      final routesJson = json.encode(_routes.map((route) => route.toJson()).toList());
      final stopsJson = json.encode(_stops.map((stop) => stop.toJson()).toList());
      
      // Save to SharedPreferences
      await prefs.setString('cached_routes', routesJson);
      await prefs.setString('cached_stops', stopsJson);
      await prefs.setString('last_cache_time', DateTime.now().toIso8601String());
    } catch (e) {
      print('Error caching transit data: $e');
    }
  }
  
  // Load from cached data if available
  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final routesJson = prefs.getString('cached_routes');
      final stopsJson = prefs.getString('cached_stops');
      
      if (routesJson != null && stopsJson != null) {
        final routesData = json.decode(routesJson) as List;
        final stopsData = json.decode(stopsJson) as List;
        
        _routes = routesData.map((route) => TransitRoute.fromJson(route)).toList();
        _stops = stopsData.map((stop) => TransitStop.fromJson(stop)).toList();
      } else {
        // If no cached data, create dummy data
        _createDummyData();
      }
    } catch (e) {
      print('Error loading cached transit data: $e');
      _createDummyData();
    }
  }
  
  // Get nearby stops based on location
  List<TransitStop> getNearbyStops(LatLng userLocation, {double radiusKm = 1.0}) {
    // Simple distance calculation for demonstration
    // In a real app, use more sophisticated geospatial queries
    return _stops.where((stop) {
      final distance = _calculateDistance(
        userLocation.latitude, 
        userLocation.longitude,
        stop.location.latitude,
        stop.location.longitude,
      );
      return distance <= radiusKm;
    }).toList();
  }
  
  // Calculate distance between two points (Haversine formula)
  double _calculateDistance(
    double lat1, double lon1, 
    double lat2, double lon2,
  ) {
    const R = 6371.0; // Earth radius in km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = sin(dLat/2) * sin(dLat/2) +
              cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * 
              sin(dLon/2) * sin(dLon/2);
    final c = 2 * atan2(sqrt(a), sqrt(1-a));
    return R * c;
  }
  
  double _toRadians(double degree) {
    return degree * (pi / 180.0);
  }
  
  // Add real-time bus tracking
  Future<Map<String, LatLng>> getVehicleLocations(String routeId) async {
    // In production, this would fetch from your backend
    // For now, return simulated positions
    return {
      'vehicle1': LatLng(33.315215, 44.366359),
      'vehicle2': LatLng(33.3027, 44.3168),
    };
  }

  // Add fare calculation
  double calculateFare(String routeId, String fromStopId, String toStopId) {
    try {
      final route = _routes.firstWhere((r) => r.routeId == routeId);
      // Basic fare calculation - in production, this would be more sophisticated
      return route.fare;
    } catch (e) {
      // Default fare if route not found
      return 1000.0; // Default to 1000 Iraqi Dinars
    }
  }

  // Add schedule prediction
  Future<DateTime> getNextArrival(String stopId, String routeId) async {
    try {
      final stop = _stops.firstWhere((s) => s.stopId == stopId);
      final route = _routes.firstWhere((r) => r.routeId == routeId);
      
      final now = DateTime.now();
      final currentDayOfWeek = now.weekday;
      
      // Find applicable schedule for current day
      final schedule = route.schedule.firstWhere(
        (s) => _isScheduleApplicable(s, currentDayOfWeek),
        orElse: () => route.schedule.first, // fallback to first schedule
      );
      
      // Parse schedule times
      final startTime = _parseTimeString(schedule.startTime);
      final endTime = _parseTimeString(schedule.endTime);
      
      if (now.hour < startTime.hour || 
          (now.hour == startTime.hour && now.minute < startTime.minute)) {
        // Service hasn't started yet today
        return DateTime(
          now.year, now.month, now.day,
          startTime.hour, startTime.minute,
        );
      }
      
      if (now.hour > endTime.hour || 
          (now.hour == endTime.hour && now.minute > endTime.minute)) {
        // Service ended for today, return tomorrow's first service
        final tomorrow = now.add(Duration(days: 1));
        return DateTime(
          tomorrow.year, tomorrow.month, tomorrow.day,
          startTime.hour, startTime.minute,
        );
      }
      
      // Calculate next arrival based on frequency
      final minutesSinceLastBus = now.minute % schedule.frequencyMinutes;
      final minutesToNextBus = schedule.frequencyMinutes - minutesSinceLastBus;
      
      return now.add(Duration(minutes: minutesToNextBus));
    } catch (e) {
      print('Error calculating next arrival: $e');
      // Return a default prediction 15 minutes from now
      return DateTime.now().add(Duration(minutes: 15));
    }
  }
  
  bool _isScheduleApplicable(OperatingHours schedule, int currentDayOfWeek) {
    final days = schedule.dayOfWeek.toLowerCase();
    if (days == 'monday-friday' && currentDayOfWeek >= 1 && currentDayOfWeek <= 5) {
      return true;
    }
    if (days == 'saturday' && currentDayOfWeek == 6) {
      return true;
    }
    if (days == 'sunday' && currentDayOfWeek == 7) {
      return true;
    }
    return false;
  }
  
  DateTime _parseTimeString(String timeStr) {
    final parts = timeStr.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year, now.month, now.day,
      int.parse(parts[0]), int.parse(parts[1]),
    );
  }
  
  // Add service alerts system
  Future<List<ServiceAlert>> getActiveAlerts(String? routeId) async {
    try {
      if (routeId != null) {
        return _alerts.where((alert) => 
          alert.affectedRoutes.contains(routeId) && 
          alert.endTime.isAfter(DateTime.now())
        ).toList();
      }
      return _alerts.where((alert) => alert.endTime.isAfter(DateTime.now())).toList();
    } catch (e) {
      print('Error fetching service alerts: $e');
      return [];
    }
  }
  
  // Add analytics reporting
  Future<void> logRouteSearch(String query) async {
    // In production, this would send to analytics service
    print('Route search logged: $query');
  }
  
  Future<void> logRouteView(String routeId) async {
    // In production, this would send to analytics service
    print('Route view logged: $routeId');
  }
  
  Future<void> logTripStart(String routeId, String fromStop, String toStop) async {
    // In production, this would send to analytics service
    print('Trip start logged: $routeId from $fromStop to $toStop');
  }
  
  // Required Privacy-related methods for Play Store compliance
  Future<void> deleteUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // In production, also clear any other stored user data
  }
  
  Future<Map<String, dynamic>> exportUserData() async {
    final prefs = await SharedPreferences.getInstance();
    // Return user data in a GDPR-compliant format
    return {
      'saved_routes': prefs.getStringList('saved_routes') ?? [],
      'recent_searches': prefs.getStringList('recent_searches') ?? [],
      'preferences': {
        'language': prefs.getString('language') ?? 'ar',
        'notifications_enabled': prefs.getBool('notifications_enabled') ?? true,
      },
    };
  }
  
  Future<void> updatePrivacyPreferences({
    required bool locationEnabled,
    required bool analyticsEnabled,
    required bool notificationsEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('location_enabled', locationEnabled);
    await prefs.setBool('analytics_enabled', analyticsEnabled);
    await prefs.setBool('notifications_enabled', notificationsEnabled);
  }
