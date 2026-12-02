# Battery Life Predictor

CSCI410 Mobile Application - Project 1
Prepared by: Ali Chamas
Instructor: Dr. Bassel Dhaini

A one page Flutter app that reads the phone battery level and charging state
and estimates how much time is left depending on how you use the phone.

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

## How the estimate works
Each mode drains a fixed percent per hour (Light 6.5%, Normal 11%, Heavy 22%).
Brightness multiplies the drain by (0.8 + 0.4 * brightness), and battery saver
lowers it by 20%.

    hours left = battery level / (drain per hour * brightness factor)

## Project structure
    lib/main.dart              entry point
    lib/home_page.dart         UI layout
    lib/battery_service.dart   reads the battery (platform API)
    lib/prediction_logic.dart  math model and tips

## Run
    flutter pub get
    flutter run
