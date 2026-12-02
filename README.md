# Battery Life Predictor

CSCI410 Mobile Application - Project 1
Prepared by: Ali Chamas
Instructor: Dr. Bassel Dhaini

A one page Flutter app that reads the phone battery level and charging state
and estimates how much time is left depending on how you use the phone.

<img src="screenshots/app.webp" width="300" alt="App screenshot">

## Features
- Live battery level and charging state (battery_plus package)
- Usage profile selector: Light, Normal, Heavy
- Screen brightness slider that changes the estimate
- Estimated time left, and the clock time the battery will die
- Time until full when the phone is charging
- How long the battery lasts for common activities (calls, video, gaming...)
- Battery saving tips that change with the level, mode and brightness
- Manual level input (useful on emulators)
- No database, everything is calculated on the device

Note: the brightness slider is only an input for the estimate. It does not
change the real screen brightness of the phone.

## How the estimate works
Each mode drains a fixed percent per hour (Light 6.5%, Normal 11%, Heavy 22%).
Brightness multiplies the drain by (0.8 + 0.4 * brightness), and battery saver
lowers it by 20%.

    hours left = battery level / (drain per hour * brightness factor)

Example: 60% on Heavy at 50% brightness = 60 / 22 = 2h 44m

## Project structure
    lib/main.dart              entry point
    lib/home_page.dart         UI layout (the only screen)
    lib/battery_service.dart   reads the battery (platform API)
    lib/prediction_logic.dart  math model and tips
    test/                      unit tests and a widget test

## Setup
You need Flutter 3.27 or newer (Dart 3.6+).

    git clone https://github.com/alichamass261/batterylifepredictor.git
    cd batterylifepredictor
    flutter pub get
    flutter run

Choose an Android emulator, an Android phone (USB debugging on) or Chrome.
On an emulator the battery level does not change, so turn on
"Enter level manually" and move the slider.

Run the tests with:

    flutter test

## Troubleshooting
If the Android build fails with a Gradle or AGP version error (the android
folder was made with a newer Flutter), recreate it with your Flutter version.
This does not touch the code in lib/:

    rm -rf android            (Windows: rmdir /s /q android)
    flutter create --platforms=android --org com.alichamas .
    flutter run
