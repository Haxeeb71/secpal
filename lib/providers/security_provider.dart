import 'package:flutter/foundation.dart';
import 'package:secpal/services/security_service.dart';
import 'package:battery_plus/battery_plus.dart';

class SecurityProvider extends ChangeNotifier {
  final SecurityService _securityService = SecurityService();
  final Battery _battery = Battery();

  Map<String, dynamic>? _securityStatus;
  bool _isLoading = false;
  int _batteryLevel = 0;
  bool _isCharging = false;

  Map<String, dynamic>? get securityStatus => _securityStatus;
  bool get isLoading => _isLoading;
  int get batteryLevel => _batteryLevel;
  bool get isCharging => _isCharging;

  SecurityProvider() {
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      _initializeBattery(),
      refreshSecurityStatus(),
    ]);
  }

  Future<void> _initializeBattery() async {
    _batteryLevel = await _battery.batteryLevel;
    _isCharging = await _battery.batteryState == BatteryState.charging;

    _battery.onBatteryStateChanged.listen((BatteryState state) async {
      _isCharging = state == BatteryState.charging;
      _batteryLevel = await _battery.batteryLevel;
      notifyListeners();
    });
  }

  Future<void> refreshSecurityStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _securityStatus = await _securityService.getSecurityStatus();
    } catch (e) {
      debugPrint('Error refreshing security status: $e');
      _securityStatus = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isFeatureAvailable(String feature) {
    final systemFeatures =
        _securityStatus?['device']?['systemFeatures'] as List?;
    return systemFeatures?.contains(feature) ?? false;
  }

  bool isPermissionGranted(String permission) {
    return _securityStatus?['permissions']?[permission] ?? false;
  }

  bool isBiometricAvailable() {
    return _securityStatus?['biometric']?['canCheckBiometrics'] ?? false;
  }

  List<String> getAvailableBiometrics() {
    return List<String>.from(
        _securityStatus?['biometric']?['availableBiometrics'] ?? []);
  }

  String getAndroidVersion() {
    return _securityStatus?['device']?['androidVersion'] ?? 'Unknown';
  }

  String getSecurityPatchLevel() {
    return _securityStatus?['device']?['securityPatch'] ?? 'Unknown';
  }

  Map<String, dynamic> getDeviceSecurityInfo() {
    if (_securityStatus == null) return {};

    return {
      'device': _securityStatus!['device'],
      'security': {
        'isDeviceSecure': isFeatureAvailable('android.software.device_admin'),
        'supportsBiometric': isFeatureAvailable('android.hardware.fingerprint'),
        'biometricStatus': _securityStatus!['biometric'],
      },
      'system': {
        'batteryLevel': _batteryLevel,
        'isCharging': _isCharging,
        'systemInfo': _securityStatus!['system'],
      },
      'permissions': _securityStatus!['permissions'],
    };
  }
}
