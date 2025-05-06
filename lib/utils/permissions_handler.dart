import 'package:flutter/material.dart';
import 'package:location/location.dart';

class PermissionsHandler {
  static Future<bool> requestLocationPermission() async {
    final location = Location();
    
    // Check if location services are enabled
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }
    
    // Check if permission is granted
    PermissionStatus permissionStatus = await location.hasPermission();
    if (permissionStatus == PermissionStatus.denied) {
      permissionStatus = await location.requestPermission();
      if (permissionStatus != PermissionStatus.granted) {
        return false;
      }
    }
    
    return true;
  }
  
  static Future<void> showPermissionRationale(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('نحتاج إلى إذن الموقع'), // 'We need location permission' in Arabic
        content: Text(
          'تحتاج Dalini إلى الوصول إلى موقعك لتقديم معلومات دقيقة حول وسائل النقل العام القريبة ومساعدتك في التنقل بسهولة.',
          // 'Dalini needs access to your location to provide accurate information about nearby public transportation and help you navigate easily.' in Arabic
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('فهمت'), // 'I understand' in Arabic
          ),
        ],
      ),
    );
  }
}

