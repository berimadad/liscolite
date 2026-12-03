import 'dart:async';
import '../models/device.dart';

class MockService {
  /// Simulates a network scan with realistic delay and results.
  static Future<List<Device>> scanNetwork() async {
    await Future.delayed(const Duration(seconds: 2));
    final now = DateTime.now();
    return [
      Device(
        ip: '10.88.202.1',
        mac: '00:50:56:c0:00:08',
        hostname: 'gateway.lan',
        vendor: 'VMware',
        osGuess: 'RouterOS / Linux',
        lastSeen: now,
      ),
      Device(
        ip: '10.88.202.20',
        mac: '00:0c:29:aa:bb:cc',
        hostname: 'kali',
        vendor: 'VMware',
        osGuess: 'Kali Linux',
        lastSeen: now,
      ),
      Device(
        ip: '10.88.202.31',
        mac: 'b8:27:eb:12:34:56',
        hostname: 'raspberrypi',
        vendor: 'Raspberry Pi Foundation',
        osGuess: 'Linux (Raspbian)',
        lastSeen: now,
      ),
      Device(
        ip: '10.88.202.45',
        mac: 'dc:a6:32:fe:dc:ba',
        hostname: 'DESKTOP-7A2F',
        vendor: 'Microsoft',
        osGuess: 'Windows 11',
        lastSeen: now,
      ),
      Device(
        ip: '10.88.202.61',
        mac: 'f4:f5:d8:9a:bc:de',
        hostname: 'android-phone',
        vendor: 'Google',
        osGuess: 'Android 14',
        lastSeen: now,
      ),
    ];
  }
}
