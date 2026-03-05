import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  // ─── Microphone ───────────────────────────────────────────────────
  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status == PermissionStatus.granted;
  }

  static Future<bool> hasMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status == PermissionStatus.granted;
  }

  // ─── Location ─────────────────────────────────────────────────────
  static Future<LocationPermissionResult> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationPermissionResult.serviceDisabled;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return LocationPermissionResult.denied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationPermissionResult.deniedForever;
    }

    return LocationPermissionResult.granted;
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      return null;
    }
  }

  // ─── Request all at once ──────────────────────────────────────────
  static Future<PermissionsResult> requestAllPermissions() async {
    final mic = await requestMicrophonePermission();
    final loc = await requestLocationPermission();
    return PermissionsResult(
      micGranted: mic,
      locationResult: loc,
    );
  }
}

enum LocationPermissionResult {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class PermissionsResult {
  final bool micGranted;
  final LocationPermissionResult locationResult;

  PermissionsResult({
    required this.micGranted,
    required this.locationResult,
  });

  bool get locationGranted =>
      locationResult == LocationPermissionResult.granted;

  bool get allGranted => micGranted && locationGranted;
}