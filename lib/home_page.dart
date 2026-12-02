import 'dart:async';

import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';

import 'battery_service.dart';
import 'prediction_logic.dart';

const green = Color(0xFF10B981);
const cardColor = Color(0xFF131C2E);
const borderColor = Color(0xFF1F2A3F);
const greyText = Color(0xFF8A94A8);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BatteryService service = BatteryService();
  StreamSubscription<BatteryState>? subscription;
  Timer? timer;

  int realLevel = -1;
  BatteryState state = BatteryState.unknown;
  bool saverOn = false;
  bool loading = true;

  UsageMode mode = UsageMode.normal;
  double brightness = 0.5;

  // manual mode is for testing on emulators where the level never changes
  bool manual = false;
  double manualLevel = 60;

  @override
  void initState() {
    super.initState();
    readBattery();
    subscription = service.stateChanges.listen((s) {
      setState(() => state = s);
      readBattery();
    }, onError: (e) {});
    timer = Timer.periodic(const Duration(seconds: 30), (t) => readBattery());
  }

  @override
  void dispose() {
    subscription?.cancel();
    timer?.cancel();
    super.dispose();
  }

  Future<void> readBattery() async {
    int l = await service.getLevel();
    BatteryState s = await service.getState();
    bool saver = await service.isSaverOn();
    if (!mounted) return;
    setState(() {
      realLevel = l;
      state = s;
      saverOn = saver;
      loading = false;
      // if the phone can't give us the level, switch to manual
      if (l < 0) manual = true;
    });
  }

  int get level => manual ? manualLevel.round() : realLevel;

  bool get charging =>
      !manual && (state == BatteryState.charging || state == BatteryState.full);

  Color levelColor(int l) {
    if (l > 50) return green;
    if (l > 20) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  String stateText() {
    if (manual) return 'Manual input';
    switch (state) {
      case BatteryState.charging:
        return 'Charging';
      case BatteryState.full:
        return 'Fully charged';
      case BatteryState.discharging:
        return 'On battery';
      case BatteryState.connectedNotCharging:
        return 'Plugged in';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: green))
            : RefreshIndicator(
                color: green,
                onRefresh: readBattery,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                  children: [
                    header(),
                    const SizedBox(height: 20),
                    batteryCard(),
                    const SizedBox(height: 24),
                    sectionTitle('Usage profile'),
                    modeSelector(),
                    const SizedBox(height: 20),
                    sectionTitle('Screen brightness'),
                    brightnessSlider(),
                    const SizedBox(height: 20),
                    estimateBanner(),
                    const SizedBox(height: 24),
                    sectionTitle('With $level% you can get'),
                    activityGrid(),
                    const SizedBox(height: 24),
                    tipCard(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: green.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt, color: green),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Battery Life Predictor',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                'CSCI410 - Mobile Application',
                style: TextStyle(fontSize: 12, color: greyText),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: readBattery,
          icon: const Icon(Icons.refresh, color: greyText),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          letterSpacing: 1.2,
          color: green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  BoxDecoration cardBox() {
    return BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor),
    );
  }

  Widget batteryCard() {
    Color c = levelColor(level);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        children: [
          Row(
            children: [
              batteryIcon(c),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$level%',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.bold,
                        color: c,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        chip(
                          charging ? Icons.power : Icons.battery_std,
                          stateText(),
                          charging ? green : greyText,
                        ),
                        if (saverOn && !manual)
                          chip(Icons.eco, 'Saver on', const Color(0xFFF59E0B)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 30, color: borderColor),
          Row(
            children: [
              const Icon(Icons.tune, size: 18, color: greyText),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Enter level manually',
                  style: TextStyle(color: greyText),
                ),
              ),
              Switch(
                value: manual,
                activeTrackColor: green,
                onChanged: realLevel < 0
                    ? null
                    : (v) => setState(() => manual = v),
              ),
            ],
          ),
          if (manual)
            Slider(
              value: manualLevel,
              min: 1,
              max: 100,
              divisions: 99,
              activeColor: c,
              label: '${manualLevel.round()}%',
              onChanged: (v) => setState(() => manualLevel = v),
            ),
        ],
      ),
    );
  }

  // battery drawn with containers, the fill grows with the level
  Widget batteryIcon(Color c) {
    return Column(
      children: [
        Container(
          width: 26,
          height: 8,
          decoration: BoxDecoration(
            color: greyText,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        Container(
          width: 80,
          height: 130,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            border: Border.all(color: greyText, width: 3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                height: 114 * level / 100,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              if (charging)
                const Center(
                  child: Icon(Icons.bolt, color: Colors.white, size: 40),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget chip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget modeSelector() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          modeButton(UsageMode.light, Icons.chat_bubble_outline),
          const SizedBox(width: 10),
          modeButton(UsageMode.normal, Icons.public),
          const SizedBox(width: 10),
          modeButton(UsageMode.heavy, Icons.sports_esports),
        ],
      ),
    );
  }

  Widget modeButton(UsageMode m, IconData icon) {
    bool selected = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => mode = m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? green.withValues(alpha: 0.15) : cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? green : borderColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? green : greyText),
              const SizedBox(height: 6),
              Text(
                Prediction.modeName(m),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : greyText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                Prediction.modeDescription(m),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: greyText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget brightnessSlider() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: cardBox(),
      child: Row(
        children: [
          const Icon(Icons.brightness_low, color: greyText, size: 20),
          Expanded(
            child: Slider(
              value: brightness,
              divisions: 10,
              activeColor: green,
              label: '${(brightness * 100).round()}%',
              onChanged: (v) => setState(() => brightness = v),
            ),
          ),
          const Icon(Icons.brightness_high, color: Colors.amber, size: 20),
          SizedBox(
            width: 44,
            child: Text(
              '${(brightness * 100).round()}%',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget estimateBanner() {
    String big;
    String small;
    IconData icon;
    if (charging) {
      double mins = Prediction.minutesToFull(level);
      icon = Icons.battery_charging_full;
      if (level >= 100) {
        big = 'Fully charged';
        small = 'You can unplug your phone now';
      } else {
        big = Prediction.formatHours(mins / 60);
        small = 'until full, around ${clockTime(mins)}';
      }
    } else {
      double hours = Prediction.hoursLeft(
        level,
        mode,
        brightness,
        saverOn && !manual,
      );
      icon = Icons.schedule;
      big = Prediction.formatHours(hours);
      small =
          'left on ${Prediction.modeName(mode)} use, dies around ${clockTime(hours * 60)}';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF059669), Color(0xFF10B981)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 44),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  charging ? 'CHARGING ESTIMATE' : 'ESTIMATED TIME LEFT',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: Colors.white70,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    big,
                    key: ValueKey(big),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(small, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String clockTime(double minutesFromNow) {
    DateTime t = DateTime.now().add(Duration(minutes: minutesFromNow.round()));
    int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    String m = t.minute.toString().padLeft(2, '0');
    String ampm = t.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }

  Widget activityGrid() {
    List<IconData> icons = [
      Icons.nightlight_round,
      Icons.call,
      Icons.headphones,
      Icons.language,
      Icons.play_circle_outline,
      Icons.sports_esports,
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (context, i) {
        Activity a = activities[i];
        double hours =
            level / (a.drain * Prediction.brightnessFactor(brightness));
        return Container(
          decoration: cardBox(),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icons[i], color: green, size: 22),
              const SizedBox(height: 6),
              Text(
                Prediction.formatHours(hours),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                a.name,
                style: const TextStyle(fontSize: 11, color: greyText),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget tipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb, color: Colors.amber),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Optimization tip',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  Prediction.tip(level, mode, brightness, charging),
                  style: const TextStyle(color: Color(0xFFCBD5E1)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
