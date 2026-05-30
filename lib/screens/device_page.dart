import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

import '../ble/ble_manager.dart';

class DevicePage extends StatefulWidget {
  final DiscoveredDevice device;

  const DevicePage({super.key, required this.device});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

class _DevicePageState extends State<DevicePage> {
  final manager = BleManager.instance;

  String received = '';

  late QualifiedCharacteristic characteristic;

  static const serviceUuid = '12345678-1234-1234-1234-123456789abc';

  static const characteristicUuid = '87654321-4321-4321-4321-cba987654321';

  @override
  void initState() {
    super.initState();

    characteristic = QualifiedCharacteristic(
      serviceId: Uuid.parse(serviceUuid),
      characteristicId: Uuid.parse(characteristicUuid),
      deviceId: widget.device.id,
    );

    listenNotifications();
  }

  void listenNotifications() {
    manager.ble.subscribeToCharacteristic(characteristic).listen((data) {
      final msg = utf8.decode(data);

      print('📥 Flutter Received: $msg');

      setState(() {
        received = msg;
      });
    });
  }

  Future<void> sendData() async {
    print('📤 Flutter Sending: Hello ESP32');

    await manager.ble.writeCharacteristicWithResponse(
      characteristic,
      value: utf8.encode('Hello ESP32'),
    );
  }

  Future<void> disconnect() async {
    await manager.disconnect();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(manager.isConnected ? 'Connected' : 'Disconnected'),

            const SizedBox(height: 20),

            ElevatedButton(onPressed: sendData, child: const Text('Send Data')),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: disconnect,
              child: const Text('Disconnect'),
            ),

            const SizedBox(height: 20),

            const Text('Received:'),

            Text(received),
          ],
        ),
      ),
    );
  }
}
