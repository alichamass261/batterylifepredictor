import 'package:flutter_test/flutter_test.dart';
import 'package:battery_life_predictor/prediction_logic.dart';

void main() {
  test('heavy use drains faster than light use', () {
    double light = Prediction.hoursLeft(80, UsageMode.light, 0.5, false);
    double heavy = Prediction.hoursLeft(80, UsageMode.heavy, 0.5, false);
    expect(light > heavy, true);
  });

  test('normal use at 50% brightness', () {
    // 55 / 11 = 5 hours
    expect(Prediction.hoursLeft(55, UsageMode.normal, 0.5, false), 5);
  });

  test('brighter screen gives less time', () {
    double dim = Prediction.hoursLeft(50, UsageMode.normal, 0.2, false);
    double bright = Prediction.hoursLeft(50, UsageMode.normal, 1.0, false);
    expect(dim > bright, true);
  });

  test('battery saver gives more time', () {
    double off = Prediction.hoursLeft(50, UsageMode.normal, 0.5, false);
    double on = Prediction.hoursLeft(50, UsageMode.normal, 0.5, true);
    expect(on > off, true);
  });

  test('format hours', () {
    expect(Prediction.formatHours(2.5), '2h 30m');
    expect(Prediction.formatHours(0.25), '15m');
  });

  test('time to full', () {
    expect(Prediction.minutesToFull(100), 0);
    expect(Prediction.minutesToFull(50), 70);
  });
}
