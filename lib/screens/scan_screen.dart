import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'dashboard_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  List<ScanResult> scanResults = [];

  @override
  void initState() {
    super.initState();

    init();
  }

  Future<void> init() async {
    await requestPermissions();
    await startScan();
  }

  Future<void> startScan() async {
    scanResults.clear();

    FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        scanResults = results;
      });
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      print("Connecting...");

      await device.connect(
        license: License.free,
        timeout: const Duration(seconds: 15),
      );

      print("Connected!");

      var services = await device.discoverServices();

      print("Services Found: ${services.length}");

      for (var service in services) {
        print("SERVICE: ${service.uuid}");

        for (var characteristic in service.characteristics) {
          print("CHAR: ${characteristic.uuid}");
        }
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(device: device)),
      );
    } catch (e) {
      print("ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BLE Devices")),
      body: ListView.builder(
        itemCount: scanResults.length,
        itemBuilder: (context, index) {
          final device = scanResults[index].device;

          return Card(
            child: ListTile(
              title: Text(
                device.platformName.isEmpty
                    ? "Unknown Device"
                    : device.platformName,
              ),
              subtitle: Text(device.remoteId.str),
              trailing: const Icon(Icons.bluetooth),
              onTap: () => connectToDevice(device),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: startScan,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
