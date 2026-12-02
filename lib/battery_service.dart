import 'dart:async';

import 'package:battery_plus/battery_plus.dart';

// Reads the real battery info from the phone using battery_plus
class BatteryService {
  final Battery battery = Battery();

  Future<int> getLevel() async {
    try {
      return await battery.batteryLevel;
    } catch (e) {
      return -1; // could not read it
    }
  }

  Future<BatteryState> getState() async {
    try {
      return await battery.batteryState;
    } catch (e) {
      return BatteryState.unknown;
    }
  }

  Future<bool> isSaverOn() async {
    try {
      return await battery.isInBatterySaveMode;
    } catch (e) {
      return false;
    }
  }

  Stream<BatteryState> get stateChanges => battery.onBatteryStateChanged;
}
