// Math model for the battery estimate.
// Every usage mode drains a fixed % of battery per hour,
// then brightness makes it a bit faster or slower.

enum UsageMode { light, normal, heavy }

class Prediction {
  // drain in percent per hour at 50% brightness
  static double drainPerHour(UsageMode mode) {
    switch (mode) {
      case UsageMode.light:
        return 6.5;
      case UsageMode.normal:
        return 11.0;
      case UsageMode.heavy:
        return 22.0;
    }
  }

  // brightness goes from 0.0 to 1.0
  // at 0% the phone uses 20% less, at 100% it uses 20% more
  static double brightnessFactor(double brightness) {
    return 0.8 + 0.4 * brightness;
  }

  static double hoursLeft(
    int level,
    UsageMode mode,
    double brightness,
    bool saver,
  ) {
    double rate = drainPerHour(mode) * brightnessFactor(brightness);
    if (saver) {
      rate = rate * 0.8;
    }
    return level / rate;
  }

  // around 1.4 minutes for every 1% when charging
  static double minutesToFull(int level) {
    return (100 - level) * 1.4;
  }

  static String formatHours(double hours) {
    int totalMinutes = (hours * 60).round();
    int h = totalMinutes ~/ 60;
    int m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m}m';
  }

  static String modeName(UsageMode mode) {
    switch (mode) {
      case UsageMode.light:
        return 'Light';
      case UsageMode.normal:
        return 'Normal';
      case UsageMode.heavy:
        return 'Heavy';
    }
  }

  static String modeDescription(UsageMode mode) {
    switch (mode) {
      case UsageMode.light:
        return 'Texting, music, calls';
      case UsageMode.normal:
        return 'Social media, web browsing';
      case UsageMode.heavy:
        return 'Gaming, video, camera';
    }
  }

  static String tip(
    int level,
    UsageMode mode,
    double brightness,
    bool charging,
  ) {
    if (charging) {
      if (level >= 80) {
        return 'Unplug around 80-90% to keep your battery healthy for longer.';
      }
      return 'Avoid gaming while charging, it heats the phone and slows charging.';
    }
    if (level <= 15) {
      return 'Battery is critical! Turn on battery saver and find a charger soon.';
    }
    if (brightness > 0.7) {
      return 'Your screen is very bright. Lowering it to 50% can add about '
          '${Prediction.formatHours(hoursLeft(level, mode, 0.5, false) - hoursLeft(level, mode, brightness, false))}.';
    }
    if (mode == UsageMode.heavy) {
      return 'Heavy apps drain fast. Lower the game graphics or close apps running in the background.';
    }
    if (level <= 40) {
      return 'Turn off Bluetooth, GPS and Wi-Fi when you are not using them.';
    }
    if (mode == UsageMode.normal) {
      return 'Use dark mode and Wi-Fi instead of mobile data to save battery.';
    }
    return 'You are doing great! Light use keeps your phone going all day.';
  }
}

// how long the battery lasts for some common activities
class Activity {
  final String name;
  final double drain; // percent per hour

  Activity(this.name, this.drain);
}

List<Activity> activities = [
  Activity('Standby', 1.5),
  Activity('Calls', 7),
  Activity('Music', 5),
  Activity('Web', 12),
  Activity('Video', 16),
  Activity('Gaming', 26),
];
