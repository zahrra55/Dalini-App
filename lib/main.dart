import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:mapbox_gl/mapbox_gl.dart';

const ACCESS_TOKEN =
    "pk.eyJ1IjoibGFpdGgzNDMiLCJhIjoiY2w4bmY0eHFsMHFpeTNvcDQ4ZGZ6Z2V1ciJ9.qT7rhcSHQW1rvCH5ev5SZA";

void main() {
  runApp(const MaterialApp(
    home: MainPage(),
  ));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            MapboxMap(
              accessToken: ACCESS_TOKEN,
              onMapCreated: _onMapCreated,
              initialCameraPosition: initcamera,
              myLocationEnabled: _enableLocation,
              styleString: MapboxStyles.MAPBOX_STREETS,
            ),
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
}
