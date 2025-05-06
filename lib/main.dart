import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:location/location.dart';
import 'package:mapbox_gl/mapbox_gl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'services/location_service.dart';
import 'models/transit_models.dart';
import 'services/transit_service.dart';
import 'providers/app_state_provider.dart';
import 'screens/home_screen.dart';
import 'utils/localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize error reporting
  FlutterError.onError = (FlutterErrorDetails details) {
    // In production, this would report to a service like Firebase Crashlytics
    print('Caught error: ${details.exception}');
    FlutterError.dumpErrorToConsole(details);
  };
  
  // Initialize services
  final prefs = await SharedPreferences.getInstance();
  final appState = AppStateProvider();
  
  // Initialize data services
  final transitService = TransitService();
  await transitService.initializeData();
  
  // Initialize app review prompt
  final launchCount = prefs.getInt('launch_count') ?? 0;
  await prefs.setInt('launch_count', launchCount + 1);
  
  if (launchCount > 5) {
    // In production, use proper in-app review API
    // For testing, just reset the counter
    await prefs.setInt('launch_count', 0);
  }
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => appState),
        Provider<TransitService>(create: (_) => transitService),
      ],
      child: DaliniApp(),
    ),
  );
}

class DaliniApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dalini - Iraq Public Transport',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: HomeScreen(),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('ar', 'IQ'), // Default to Arabic
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  MapboxMapController? mapController;
  _onMapCreated(MapboxMapController controller) {
    mapController = controller;
  }

  Widget _activateLocation = const Icon(
    Icons.my_location_rounded,
    color: Colors.white,
    size: 25,
  );

  bool _enableLocation = false;
  CameraPosition initcamera =
      const CameraPosition(target: LatLng(33.315215, 44.366359), zoom: 14);

  _getLocationPremission() async {
    final userLocation = Location();
    final hasPremission = userLocation.hasPermission();
    if (hasPremission != PermissionStatus.granted) {
      await userLocation.requestPermission();
      await userLocation.requestService();
    }
    setState(() {
      _enableLocation = !_enableLocation;
    });
  }

  LatLng? userLocation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            MapboxMap(
              accessToken: "pk.eyJ1IjoibGFpdGgzNDMiLCJhIjoiY2w4bmY0eHFsMHFpeTNvcDQ4ZGZ6Z2V1ciJ9.qT7rhcSHQW1rvCH5ev5SZA",
              onMapCreated: _onMapCreated,
              initialCameraPosition: initcamera,
              myLocationEnabled: _enableLocation,
              styleString: MapboxStyles.MAPBOX_STREETS,
              onUserLocationUpdated: (location) {
                setState(() {
                  userLocation = LatLng(location.position.latitude, location.position.longitude);
                });
              },
            ),
            _buildRoutePanel(),
            Positioned(
              bottom: 20,
              right: 10,
              child: GestureDetector(
                onTap: () async {
                  setState(() {
                    _activateLocation = const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3.5,
                        ));
                  });
                  await _getLocationPremission();
                  setState(() {
                    _activateLocation = const Icon(
                      Icons.my_location_rounded,
                      color: Colors.white,
                      size: 25,
                    );
                  });
                },
                child: Container(
                    decoration: const BoxDecoration(
                        color: Colors.blue, shape: BoxShape.circle),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: SizedBox(
                          height: 30, width: 30, child: _activateLocation),
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRoutePanel() {
    return DraggableScrollableSheet(
      initialChildSize: 0.3,
      minChildSize: 0.1,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 2,
                blurRadius: 5,
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            children: [
              // Route search bar
              Padding(
                padding: EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث عن وجهتك', // 'Search for your destination' in Arabic
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
              // Nearby stops list
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'المحطات القريبة', // 'Nearby Stops' in Arabic
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              FutureBuilder<void>(
                future: Future.delayed(Duration(milliseconds: 500)), // Simulate loading data
                builder: (context, snapshot) {
                  // This would use Consumer<TransitService> in production
                  final nearbyStops = [
                    TransitStop(
                      stopId: 'stop1',
                      stopName: 'Baghdad Central Station',
                      location: LatLng(33.315215, 44.366359),
                      routesServing: ['Route 1', 'Route 2'],
                      localNameTranslations: {
                        'ar': 'محطة بغداد المركزية',
                        'ku': 'وێستگەی ناوەندی بەغدا',
                        'en': 'Baghdad Central Station',
                      },
                    ),
                    TransitStop(
                      stopId: 'stop2',
                      stopName: 'Al Mansour District',
                      location: LatLng(33.3027, 44.3168),
                      routesServing: ['Route 1'],
                      localNameTranslations: {
                        'ar': 'حي المنصور',
                        'ku': 'گەڕەکی مەنسوور',
                        'en': 'Al Mansour District',
                      },
                    ),
                  ];
                  
                  return Column(
                    children: nearbyStops.map((stop) => _buildStopTile(stop)).toList(),
                  );
                },
              ),
              
              // Popular routes section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'المسارات الشائعة', // 'Popular Routes' in Arabic
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              _buildPopularRoutesList(),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildStopTile(TransitStop stop) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(
          stop.localNameTranslations['ar'] ?? stop.stopName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          stop.routesServing.join(', '),
          style: TextStyle(color: Colors.grey),
        ),
        leading: Icon(Icons.directions_bus, color: Colors.blue),
        trailing: Text(
          '${_calculateDistance(userLocation, stop.location).toStringAsFixed(1)} كم',
          style: TextStyle(color: Colors.green),
        ),
        onTap: () => _showStopDetails(stop),
      ),
    );
  }
  
  double _calculateDistance(LatLng? userLocation, LatLng stopLocation) {
    if (userLocation == null) return 0.0;
    // Simple distance calculation - in production use a proper distance formula
    const earthRadius = 6371.0; // in kilometers
    final latDiff = _toRadians(stopLocation.latitude - userLocation.latitude);
    final lngDiff = _toRadians(stopLocation.longitude - userLocation.longitude);
    
    final a = sin(latDiff / 2) * sin(latDiff / 2) +
              cos(_toRadians(userLocation.latitude)) * 
              cos(_toRadians(stopLocation.latitude)) *
              sin(lngDiff / 2) * sin(lngDiff / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  double _toRadians(double degree) {
    return degree * (pi / 180.0);
  }
  
  void _showStopDetails(TransitStop stop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stop.localNameTranslations['ar'] ?? stop.stopName,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'الخدمات المتوفرة:', // 'Available Services:' in Arabic
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              ...stop.routesServing.map((route) => _buildRouteItem(route)).toList(),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Show route planning screen
                },
                icon: Icon(Icons.directions),
                label: Text('الحصول على الاتجاهات'), // 'Get Directions' in Arabic
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildRouteItem(String routeId) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.directions_bus, color: Colors.blue),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    routeId,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'الوصول التالي: 5 دقائق', // 'Next arrival: 5 minutes' in Arabic
                    style: TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ),
            Text(
              '1000 د.ع', // 1000 Iraqi Dinars
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPopularRoutesList() {
    final popularRoutes = [
      {
        'id': 'route1',
        'name': 'بغداد المركزية - المنصور', // 'Baghdad Central - Al Mansour' in Arabic
        'frequency': '15 دقيقة', // '15 minutes' in Arabic
      },
      {
        'id': 'route2',
        'name': 'الكرادة - الاعظمية', // 'Karrada - Adhamiya' in Arabic
        'frequency': '20 دقيقة', // '20 minutes' in Arabic
      },
    ];
    
    return Column(
      children: popularRoutes.map((route) => Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          title: Text(
            route['name']!,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            'التردد: ${route['frequency']}', // 'Frequency: x minutes' in Arabic
          ),
          leading: Icon(Icons.directions_bus, color: Colors.orange),
          trailing: Icon(Icons.arrow_forward_ios),
          onTap: () {
            // Show route details
          },
        ),
      )).toList(),
    );
  }
}
