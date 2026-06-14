import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DashboardScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DashboardScreen({super.key, required this.device});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String angle = "0.00";
  bool connected = true;

  @override
  void initState() {
    super.initState();

    listenConnectionState();
    discoverAndListen();
  }

  void listenConnectionState() {
    widget.device.connectionState.listen((state) {
      setState(() {
        connected = state == BluetoothConnectionState.connected;
      });
    });
  }

  Future<void> discoverAndListen() async {
    final services = await widget.device.discoverServices();

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        try {
          if (characteristic.properties.notify) {
            await characteristic.setNotifyValue(true);

            characteristic.lastValueStream.listen((data) {
              if (data.isEmpty) return;

              try {
                final value = utf8.decode(data);

                setState(() {
                  angle = value;
                });

                debugPrint("ANGLE: $value");
              } catch (e) {
                debugPrint(e.toString());
              }
            });
          }
        } catch (e) {
          debugPrint(e.toString());
        }
      }
    }
  }

  Future<void> disconnect() async {
    await widget.device.disconnect();

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.platformName),
        actions: [
          IconButton(onPressed: disconnect, icon: const Icon(Icons.close)),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
              size: 80,
            ),

            const SizedBox(height: 20),

            Text(
              connected ? "Connected" : "Disconnected",
              style: const TextStyle(fontSize: 22),
            ),

            const SizedBox(height: 40),

            const Text("AS5600 Angle", style: TextStyle(fontSize: 24)),

            const SizedBox(height: 20),

            Text(
              "$angle°",
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
