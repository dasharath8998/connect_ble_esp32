import 'dart:async';

import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BleManager {
  BleManager._();

  static final BleManager instance = BleManager._();

  final FlutterReactiveBle ble = FlutterReactiveBle();

  StreamSubscription<ConnectionStateUpdate>? connection;

  DeviceConnectionState state = DeviceConnectionState.disconnected;

  String? connectedDeviceId;

  bool get isConnected => state == DeviceConnectionState.connected;

  bool isDeviceConnected(String deviceId) {
    return connectedDeviceId == deviceId &&
        state == DeviceConnectionState.connected;
  }

  Future<void> connect(String deviceId) async {
    if (isDeviceConnected(deviceId)) {
      return;
    }

    await connection?.cancel();

    connectedDeviceId = deviceId;

    connection = ble
        .connectToDevice(
          id: deviceId,
          connectionTimeout: const Duration(seconds: 10),
        )
        .listen((event) {
          state = event.connectionState;

          print('BLE => ${event.connectionState}');

          if (event.connectionState == DeviceConnectionState.disconnected) {
            connectedDeviceId = null;
          }
        });
  }

  Future<void> disconnect() async {
    await connection?.cancel();

    connection = null;

    state = DeviceConnectionState.disconnected;

    connectedDeviceId = null;

    print('BLE Disconnected');
  }
}
