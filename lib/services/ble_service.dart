import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  static final BleService instance = BleService._();

  BleService._();

  BluetoothDevice? device;
  BluetoothCharacteristic? characteristic;

  final _angleController = StreamController<double>.broadcast();

  Stream<double> get angleStream => _angleController.stream;

  Future<void> connect(BluetoothDevice target) async {
    device = target;

    await target.connect(license: License.free, autoConnect: false);

    final services = await target.discoverServices();

    for (final service in services) {
      if (service.uuid.toString().toLowerCase() == "") {
        for (final c in service.characteristics) {
          if (c.uuid.toString().toLowerCase() == "") {
            characteristic = c;

            await c.setNotifyValue(true);

            c.lastValueStream.listen((data) {
              try {
                final value = double.parse(utf8.decode(data));

                _angleController.add(value);
              } catch (_) {}
            });
          }
        }
      }
    }
  }

  Future<void> disconnect() async {
    await device?.disconnect();
  }
}
