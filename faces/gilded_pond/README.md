# Gilded Pond

A digital watch face for the 416 × 416 Garmin Forerunner 265 (`fr265`). The [preview](preview.png) uses sample readings. This face has run on a physical Forerunner 265.

## Build

Complete the [one-time setup](../../README.md#set-up-once) with the Forerunner 265 profile. From the repository root run

```bash
cd faces/gilded_pond
./build.sh test
./build.sh sim
```

Stop the simulator app with **File → Kill App**, then run `./build.sh release` to produce `bin/GildedPond-release.prg`. Follow the [USB installation instructions](../../README.md#install-on-a-watch).

For an independent design use the [starter generator](../../README.md#make-your-first-face). Copying this folder preserves the same application ID and the [excluded assets](ASSETS.md).

## Behavior

- The active face follows the system clock, 12/24-hour setting and temperature units. The weekday is abbreviated in English.
- The top row below the time shows today's forecast high and low, Body Battery and heart rate. The lower row shows watch charge and steps. Missing data displays as two dashes. Only SensorHistory permission is requested. The face makes no network calls.
- The face reads activity and weather on wake and once per awake minute. Body Battery and heart rate use the newest valid sample from the last five records, with age limits of 30 and 5 minutes respectively.
- The nine lily stages begin at 0%, 10%, 25%, 40%, 55%, 70%, 85%, 100% and 125% of the watch's daily goal. No goal or step data defaults to the first stage. The face keeps no separate goal or daily counter.
- In low-power mode only dim time remains. It moves between two positions each minute.

## Artwork and testing

The dial uses a fixed background, one pair of small side images at a time, and four bitmap fonts. The PNG and BMFont assets are ready to compile. The two koi, marbled pond and flowers came from the original AI-assisted design study.

The tests cover step thresholds, missing data, time formatting, temperature conversion, thousands separators and the dimensions of all 19 dial images. For visual checks use the simulator's activity monitor and low-power controls. On the watch check wrist wake, midnight rollover, sensor freshness, weather sync, battery drain and long values such as a three-digit pulse.

## How the dial fits together

| Component | Source |
| --- | --- |
| Step thresholds and number formatting | [Pond.mc](source/Pond.mc) |
| Weather, activity and sensor samples | [Readings.mc](source/Readings.mc) |
| On-screen positions, fonts, sleep and wake | [PondView.mc](source/PondView.mc) |
| Threshold and artwork checks | [PondTests.mc](tests/PondTests.mc) |

The 416 × 416 `Pond.png` includes the koi, hour markers, colon and metric icons. The left tiles (`West0` to `West8`) are 114 × 148 at (0, 147). The right tiles (`East0` to `East8`) are 112 × 122 at (304, 166). The tiles include their own background pixels, so changing the pond requires matching the edges of all 18 tiles. Changing the step thresholds only requires editing `Pond.stage()` and its boundary tests.

To preview full bloom, set today's steps and goal to the same positive number in the simulator. Switch to always-on mode and back to force a refresh.
