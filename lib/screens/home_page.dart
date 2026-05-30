import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

import '../ble/ble_manager.dart';
import 'device_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ble = FlutterReactiveBle();

  final devices = <DiscoveredDevice>[];

  @override
  void initState() {
    super.initState();
    scanDevices();
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  void scanDevices() async {
    await requestPermissions();

    devices.clear();

    ble.scanForDevices(withServices: [], scanMode: ScanMode.lowLatency).listen((
      device,
    ) {
      final exists = devices.any((e) => e.id == device.id);

      if (!exists) {
        devices.add(device);

        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final manager = BleManager.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('BLE Devices')),
      body: ListView.builder(
        itemCount: devices.length,
        itemBuilder: (_, index) {
          final device = devices[index];

          final connected = manager.isDeviceConnected(device.id);

          return ListTile(
            title: Text(device.name.isEmpty ? 'Unknown Device' : device.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.id),
                Text(connected ? 'Connected' : 'Disconnected'),
              ],
            ),
            trailing: ElevatedButton(
              child: Text(connected ? 'Open' : 'Connect'),
              onPressed: () async {
                if (!connected) {
                  await manager.connect(device.id);
                }

                if (!mounted) {
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DevicePage(device: device)),
                ).then((_) {
                  setState(() {});
                });
              },
            ),
          );
        },
      ),
    );
  }
}
