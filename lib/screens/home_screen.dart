import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secpal/providers/security_provider.dart';
import 'package:secpal/utils/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SecPal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<SecurityProvider>().refreshSecurityStatus();
            },
          ),
        ],
      ),
      body: Consumer<SecurityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading || provider.securityStatus == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = provider.getDeviceSecurityInfo();
          final device = info['device'] ?? {};
          final security = info['security'] ?? {};
          final system = info['system'] ?? {};
          final permissions = info['permissions'] ?? {};
          final biometric = security['biometricStatus'] ?? {};
          final app = provider.securityStatus?['app'] ?? {};

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection('Device Information', [
                  _buildInfoTile('Brand', device['brand'] ?? '-'),
                  _buildInfoTile('Model', device['model'] ?? '-'),
                  _buildInfoTile(
                      'Android Version', device['androidVersion'] ?? '-'),
                  _buildInfoTile(
                      'Security Patch', device['securityPatch'] ?? '-'),
                  _buildInfoTile(
                      'SDK Version', device['sdkVersion']?.toString() ?? '-'),
                ]),
                const SizedBox(height: 16),
                _buildSection('System Info', [
                  if (system['systemInfo'] != null) ...[
                    for (var entry
                        in (system['systemInfo'] as Map<String, dynamic>)
                            .entries)
                      _buildInfoTile(entry.key, entry.value.toString())
                  ],
                  _buildInfoTile('Storage Free (bytes)',
                      system['systemInfo']?['storageFree']?.toString() ?? '-'),
                  _buildInfoTile('Storage Total (bytes)',
                      system['systemInfo']?['storageTotal']?.toString() ?? '-'),
                  _buildInfoTile(
                      'Wi-Fi Name', system['systemInfo']?['wifiName'] ?? '-'),
                  _buildInfoTile(
                      'Wi-Fi IP', system['systemInfo']?['wifiIP'] ?? '-'),
                  _buildInfoTile(
                      'Wi-Fi BSSID', system['systemInfo']?['wifiBSSID'] ?? '-'),
                  _buildInfoTile('Wi-Fi Gateway',
                      system['systemInfo']?['wifiGateway'] ?? '-'),
                  // Advanced local info
                  _buildInfoTile(
                      'Locale', system['systemInfo']?['locale'] ?? '-'),
                  _buildInfoTile(
                      'Locales',
                      (system['systemInfo']?['locales'] as List?)?.join(', ') ??
                          '-'),
                  _buildInfoTile(
                      'Timezone', system['systemInfo']?['timezone'] ?? '-'),
                  _buildInfoTile(
                      'Is Emulator',
                      (system['systemInfo']?['isEmulator'] == true)
                          ? 'Yes'
                          : 'No'),
                  _buildInfoTile(
                      'Developer Mode',
                      (system['systemInfo']?['developerMode'] == true)
                          ? 'Enabled'
                          : 'Disabled'),
                  _buildInfoTile(
                      'USB Debugging',
                      (system['systemInfo']?['usbDebugging'] == true)
                          ? 'Enabled'
                          : 'Disabled'),
                  _buildInfoTile(
                      'NFC Available',
                      (system['systemInfo']?['nfcAvailable'] == true)
                          ? 'Yes'
                          : 'No'),
                  _buildInfoTile(
                      'Flashlight Available',
                      (system['systemInfo']?['flashlightAvailable'] == true)
                          ? 'Yes'
                          : 'No'),
                  _buildInfoTile(
                      'Proximity Sensor',
                      (system['systemInfo']?['proximitySensor'] == true)
                          ? 'Available'
                          : 'Not Available'),
                  _buildInfoTile(
                      'Accelerometer',
                      (system['systemInfo']?['accelerometer'] == true)
                          ? 'Available'
                          : 'Not Available'),
                  _buildInfoTile(
                      'Gyroscope',
                      (system['systemInfo']?['gyroscope'] == true)
                          ? 'Available'
                          : 'Not Available'),
                  _buildInfoTile('Total RAM (bytes)',
                      system['systemInfo']?['totalRam']?.toString() ?? '-'),
                  _buildInfoTile('Free RAM (bytes)',
                      system['systemInfo']?['freeRam']?.toString() ?? '-'),
                ]),
                const SizedBox(height: 16),
                _buildSection('App Info', [
                  _buildInfoTile('App Name', app['appName'] ?? '-'),
                  _buildInfoTile('Package Name', app['packageName'] ?? '-'),
                  _buildInfoTile('Version', app['version'] ?? '-'),
                  _buildInfoTile('Build Number', app['buildNumber'] ?? '-'),
                ]),
                const SizedBox(height: 16),
                _buildSection('Battery Status', [
                  _buildInfoTile('Battery Level',
                      '${system['batteryLevel'] ?? provider.batteryLevel}%'),
                  _buildInfoTile(
                      'Charging',
                      (system['isCharging'] ?? provider.isCharging)
                          ? 'Charging'
                          : 'Not Charging'),
                ]),
                const SizedBox(height: 16),
                _buildSection('Biometric & Security', [
                  _buildInfoTile(
                    'Device Secure',
                    security['isDeviceSecure'] == true ? 'Yes' : 'No',
                    icon: security['isDeviceSecure'] == true
                        ? Icons.lock
                        : Icons.lock_open,
                    iconColor: security['isDeviceSecure'] == true
                        ? Colors.green
                        : Colors.red,
                  ),
                  _buildInfoTile(
                    'Biometric Support',
                    security['supportsBiometric'] == true
                        ? 'Available'
                        : 'Not Available',
                    icon: security['supportsBiometric'] == true
                        ? Icons.fingerprint
                        : Icons.fingerprint_outlined,
                    iconColor: security['supportsBiometric'] == true
                        ? Colors.green
                        : Colors.red,
                  ),
                  _buildInfoTile('Biometric Available',
                      provider.isBiometricAvailable() ? 'Yes' : 'No'),
                  if (biometric['availableBiometrics'] != null)
                    _buildInfoTile('Available Biometrics',
                        (biometric['availableBiometrics'] as List).join(', ')),
                ]),
                const SizedBox(height: 16),
                _buildSection('Permissions', [
                  for (var entry in permissions.entries)
                    _buildInfoTile(
                      entry.key[0].toUpperCase() + entry.key.substring(1),
                      entry.value == true ? 'Granted' : 'Denied',
                      icon: entry.value == true
                          ? Icons.check_circle
                          : Icons.cancel,
                      iconColor:
                          entry.value == true ? Colors.green : Colors.red,
                    ),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String value, {
    IconData? icon,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: iconColor ?? AppTheme.primaryColor),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.subtitleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
