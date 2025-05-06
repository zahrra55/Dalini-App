import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/transit_service.dart';

class PrivacySettingsScreen extends StatefulWidget {
  final TransitService transitService;
  
  const PrivacySettingsScreen({
    Key? key, 
    required this.transitService,
  }) : super(key: key);

  @override
  _PrivacySettingsScreenState createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _locationEnabled = true;
  bool _analyticsEnabled = true;
  bool _notificationsEnabled = true;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }
  
  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
    });
    
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _locationEnabled = prefs.getBool('location_enabled') ?? true;
      _analyticsEnabled = prefs.getBool('analytics_enabled') ?? true;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _isLoading = false;
    });
  }
  
  Future<void> _savePreferences() async {
    setState(() {
      _isLoading = true;
    });
    
    await widget.transitService.updatePrivacyPreferences(
      locationEnabled: _locationEnabled,
      analyticsEnabled: _analyticsEnabled,
      notificationsEnabled: _notificationsEnabled,
    );
    
    setState(() {
      _isLoading = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حفظ الإعدادات'), // 'Settings saved' in Arabic
        duration: Duration(seconds: 2),
      ),
    );
  }
  
  Future<void> _exportData() async {
    setState(() {
      _isLoading = true;
    });
    
    final userData = await widget.transitService.exportUserData();
    
    setState(() {
      _isLoading = false;
    });
    
    // Show data export dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('بياناتك'), // 'Your Data' in Arabic
        content: SingleChildScrollView(
          child: Text(userData.toString()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إغلاق'), // 'Close' in Arabic
          ),
        ],
      ),
    );

