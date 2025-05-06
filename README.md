# Dalini App (تطبيق دليني)

A mobile application built with Flutter that provides a comprehensive public transportation solution for Iraq. Dalini helps users navigate public transit systems across Iraqi cities, offering real-time information about routes, stops, and schedules.

## Features

- **Interactive Map Interface**: Built with Mapbox integration to visualize transportation routes and stops
- **Real-time Location Tracking**: Users can track their current location and find nearby transit options
- **Nearby Transit Stops**: Displays transit stops in the vicinity with distance calculations
- **Popular Routes Display**: Shows frequently used transportation routes in the area
- **Multi-language Support**: Full support for Arabic (العربية), Kurdish (کوردی), and English languages
- **Route Planning**: Plan journeys from point A to point B using available public transportation
- **Transit Information**: View details about bus routes, arrival times, and ticket prices

## Setup Instructions

### Prerequisites
- Flutter SDK (>=2.18.2 <3.0.0)
- Dart SDK (compatible with Flutter version)
- Android Studio / VS Code
- Android SDK / Xcode (for iOS development)
- Mapbox API key (required for map functionality)

### Installation
1. Clone the repository:
   ```
   git clone https://github.com/zahrra55/Dalini-App.git
   ```
2. Navigate to the project directory:
   ```
   cd Dalini-App
   ```
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the application:
   ```
   flutter run
   ```

## Technology Stack

- **Frontend:** Flutter, Dart
- **State Management:** Provider
- **Maps & Location:** 
  - Mapbox GL (mapbox_gl: ^0.16.0)
  - Location services (location: ^4.4.0)
- **Navigation:** Dijkstra algorithm for route calculations (dijkstra: ^0.0.3)
- **Localization:** Flutter localization with support for Arabic, Kurdish, and English
- **Data Storage:** SharedPreferences for local data persistence
- **Geographical Calculations:** LatLng utilities (latlong2: ^0.8.1)

## Flutter Resources

- [Flutter Documentation](https://docs.flutter.dev/) - Official Flutter documentation with tutorials, samples, and full API reference
- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
