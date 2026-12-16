# Gilded Pond

A digital watch face for the 416 × 416 Garmin Forerunner 265 (`fr265`). The image in the repository root is a design preview with example readings.

## Build

Install [Garmin Connect IQ](https://developer.garmin.com/connect-iq/sdk/), choose an active SDK in SDK Manager, and install **Forerunner 265** under Devices. Use Java 21 and the [Monkey C extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c) for VS Code. To work in the extension, open this directory as the project.

If you do not already have a developer key, use **Monkey C → Generate a Developer Key**. Keep the private DER file outside the repository. The script defaults to `$HOME/Library/Application Support/Garmin/ConnectIQ/developer_key.der` on macOS. Override with `CIQ_KEY` for a different location. Set `CIQ_SDK` to the SDK directory if you do not use the macOS SDK Manager default.

From this directory run

```sh
./build.sh test
./build.sh sim
./build.sh release
```

The release command produces `bin/GildedPond-release.prg`. To sideload, copy that file to `GARMIN/APPS` over USB, then disconnect and select **Gilded Pond** on the watch. Use an MTP file transfer client on macOS. Close Garmin Express first if it is holding the USB connection.

## Behavior

- The active face follows the system clock, 12/24-hour setting and temperature units. The weekday is abbreviated in English.
- The top row below the time shows today's forecast high and low, Body Battery and heart rate. The lower row shows watch charge and steps. Missing data displays as two dashes. Only SensorHistory permission is requested. The face makes no network calls.
- The face reads activity and weather on wake and once per awake minute. Body Battery and heart rate use the newest valid sample from the last five records, with age limits of 30 and 5 minutes respectively.
- The nine lily stages begin at 0%, 10%, 25%, 40%, 55%, 70%, 85%, 100% and 125% of the watch's daily goal. No goal or step data defaults to the first stage. The face keeps no separate goal or daily counter.
- In low-power mode only dim time remains. It moves between two positions each minute.

## Artwork and testing

The dial uses a fixed background, one pair of small side images at a time, and four bitmap fonts. The PNG and BMFont assets are ready to compile. The two koi, marbled pond and flowers came from the original AI-assisted design study.

The tests cover step thresholds, missing data, time formatting, temperature conversion thousands separators and the dimensions of all 19 dial images. For visual checks use the simulator's activity monitor and low-power controls. On the watch check wrist wake, midnight rollover, sensor freshness, weather sync, battery drain and long values such as a three-digit pulse.
