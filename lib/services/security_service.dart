import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:system_info2/system_info2.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';

class SecurityService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final LocalAuthentication _localAuth = LocalAuthentication();
  AndroidDeviceInfo? _androidInfo;
  PackageInfo? _packageInfo;

  Future<void> initialize() async {
    _androidInfo = await _deviceInfo.androidInfo;
    _packageInfo = await PackageInfo.fromPlatform();
  }

  Future<Map<String, dynamic>> getDeviceInfo() async {
    if (_androidInfo == null) await initialize();

    return {
      'manufacturer': _androidInfo?.manufacturer,
      'model': _androidInfo?.model,
      'androidVersion': _androidInfo?.version.release,
      'sdkVersion': _androidInfo?.version.sdkInt,
      'securityPatch': _androidInfo?.version.securityPatch,
      'brand': _androidInfo?.brand,
      'device': _androidInfo?.device,
      'systemFeatures': _androidInfo?.systemFeatures,
    };
  }

  Future<Map<String, dynamic>> getSystemInfo() async {
    // Storage info
    final directory = await getApplicationDocumentsDirectory();
    int freeSpace = 0;
    int totalSpace = 0;
    try {
      final fs = await File(directory.path).stat();
      freeSpace = fs.size;
    } catch (_) {}

    // Network info
    final info = NetworkInfo();
    final wifiName = await info.getWifiName();
    final wifiIP = await info.getWifiIP();
    final wifiBSSID = await info.getWifiBSSID();
    final wifiGateway = await info.getWifiGatewayIP();

    // Battery info
    final battery = Battery();
    final batteryState = await battery.batteryState;
    String chargingSource = 'Unknown';
    try {
      const platform = MethodChannel('secpal/battery');
      chargingSource =
          await platform.invokeMethod<String>('getChargingSource') ?? 'Unknown';
    } catch (_) {}

    // Uptime
    String uptime = '-';
    try {
      const platform = MethodChannel('secpal/uptime');
      uptime = await platform.invokeMethod<String>('getUptime') ?? '-';
    } catch (_) {}

    // Bluetooth status (Android only)
    bool bluetoothOn = false;
    try {
      const platform = MethodChannel('secpal/bluetooth');
      bluetoothOn = await platform.invokeMethod<bool>('isBluetoothOn') ?? false;
    } catch (_) {}

    // Airplane mode status (Android only)
    bool airplaneMode = false;
    try {
      const platform = MethodChannel('secpal/airplane');
      airplaneMode =
          await platform.invokeMethod<bool>('isAirplaneModeOn') ?? false;
    } catch (_) {}

    // Screen lock status (Android only)
    bool isDeviceSecured = false;
    try {
      const platform = MethodChannel('secpal/lock');
      isDeviceSecured =
          await platform.invokeMethod<bool>('isDeviceSecured') ?? false;
    } catch (_) {}

    return {
      'kernelArchitecture': SysInfo.kernelArchitecture.name,
      'kernelVersion': SysInfo.kernelVersion,
      'kernelName': SysInfo.kernelName,
      'cpuCores': SysInfo.cores,
      'cpuArchitecture': SysInfo.kernelArchitecture.name,
      'storageFree': freeSpace,
      'storageTotal': totalSpace,
      'wifiName': wifiName,
      'wifiIP': wifiIP,
      'wifiBSSID': wifiBSSID,
      'wifiGateway': wifiGateway,
      'batteryState': batteryState.toString(),
      'chargingSource': chargingSource,
      'uptime': uptime,
      'bluetoothOn': bluetoothOn,
      'airplaneMode': airplaneMode,
      'isDeviceSecured': isDeviceSecured,
      // More local info
      'locale': WidgetsBinding.instance.platformDispatcher.locale.toString(),
      'locales': WidgetsBinding.instance.platformDispatcher.locales
          .map((l) => l.toString())
          .toList(),
      'timezone': DateTime.now().timeZoneName,
      'isEmulator': _androidInfo?.isPhysicalDevice == false,
      // The following require platform channels to be implemented natively:
      'developerMode': false, // Placeholder
      'usbDebugging': false, // Placeholder
      'nfcAvailable': false, // Placeholder
      'flashlightAvailable': false, // Placeholder
      'proximitySensor': false, // Placeholder
      'accelerometer': false, // Placeholder
      'gyroscope': false, // Placeholder
      // RAM info
      'totalRam': SysInfo.getTotalPhysicalMemory(),
      'freeRam': SysInfo.getFreePhysicalMemory(),
    };
  }

  Future<Map<String, dynamic>> getBiometricInfo() async {
    final canAuthenticate = await _localAuth.canCheckBiometrics;
    final availableBiometrics =
        canAuthenticate ? await _localAuth.getAvailableBiometrics() : [];

    return {
      'canCheckBiometrics': canAuthenticate,
      'availableBiometrics':
          availableBiometrics.map((e) => e.toString()).toList(),
      'isDeviceSupported': await _localAuth.isDeviceSupported(),
    };
  }

  Future<Map<String, bool>> checkPermissions() async {
    return {
      'camera': await Permission.camera.isGranted,
      'location': await Permission.location.isGranted,
      'storage': await Permission.storage.isGranted,
      'microphone': await Permission.microphone.isGranted,
      'contacts': await Permission.contacts.isGranted,
      'phone': await Permission.phone.isGranted,
      'sms': await Permission.sms.isGranted,
      'calendar': await Permission.calendar.isGranted,
    };
  }

  Future<Map<String, dynamic>> getSecurityStatus() async {
    final deviceInfo = await getDeviceInfo();
    final systemInfo = await getSystemInfo();
    final biometricInfo = await getBiometricInfo();
    final permissions = await checkPermissions();

    return {
      'device': deviceInfo,
      'system': systemInfo,
      'biometric': biometricInfo,
      'permissions': permissions,
      'app': {
        'appName': _packageInfo?.appName,
        'packageName': _packageInfo?.packageName,
        'version': _packageInfo?.version,
        'buildNumber': _packageInfo?.buildNumber,
      },
    };
  }
}
