import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:battery_plus_platform_interface/battery_plus_platform_interface.dart';
import 'package:battery_life_predictor/main.dart';

// fake battery so the test does not need a real phone
class FakeBattery extends BatteryPlatform {
  @override
  Future<int> get batteryLevel async => 60;

  @override
  Future<BatteryState> get batteryState async => BatteryState.discharging;

  @override
  Future<bool> get isInBatterySaveMode async => false;

  @override
  Stream<BatteryState> get onBatteryStateChanged => const Stream.empty();
}

void main() {
  setUp(() {
    BatteryPlatform.instance = FakeBattery();
  });

  testWidgets('estimate changes with the usage mode', (tester) async {
    // tall phone screen so the whole page is built
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Battery Life Predictor'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('On battery'), findsOneWidget);

    // normal mode at 60% and 50% brightness: 60 / 11 = 5h 27m
    expect(find.text('5h 27m'), findsOneWidget);

    await tester.tap(find.text('Heavy'));
    await tester.pumpAndSettle();
    // heavy mode: 60 / 22 = 2h 44m
    expect(find.text('2h 44m'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    // light mode: 60 / 6.5 = 9h 14m
    expect(find.text('9h 14m'), findsOneWidget);
  });
}
