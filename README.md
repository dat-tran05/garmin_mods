# Garmin mods

Build a digital Garmin watch face in Monkey C. Start with a small, editable sunrise dial or explore [Gilded Pond](faces/gilded_pond/), where lilies bloom as you reach your step goal.

| Project | Devices | What you can change |
| --- | --- | --- |
| [Create a face](#make-your-first-face) | Forerunner 265 and 265S | Colors, shapes, time and date. Uses built-in fonts and requires no sensor permissions. |
| [Gilded Pond](faces/gilded_pond/README.md) | Forerunner 265 only | Step milestones, weather, sensor readings, bitmap fonts and a low-power view. |

[![Gilded Pond design preview with example readings](faces/gilded_pond/preview.png)](faces/gilded_pond/README.md)

## Set up once

The examples below use macOS and Bash. Tested with Connect IQ SDK 9.3.1, Java 21 and Python 3. The generator uses only Python's standard library.

1. Install [Garmin Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/). Sign in, install an SDK and select it as current. Under **Devices**, download **Forerunner 265** (`fr265`) or **Forerunner 265S** (`fr265s`). These profiles are separate downloads.
2. Install [Garmin's Monkey C extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c) for VS Code. If you need a key, open the command palette and run **Monkey C: Generate a Developer Key**. Save the private `.der` file outside your checkout and back it up.
3. If your key is outside the default location shown below, set `CIQ_KEY` to its actual path in the shell you will use for builds. The shell scripts cannot read your VS Code preferences.

```bash
export CIQ_KEY="$HOME/Library/Application Support/Garmin/ConnectIQ/developer_key.der"
git clone https://github.com/dat-tran05/garmin_mods.git
cd garmin_mods
```

## Make your first face

Run these commands from the repository root. To target the smaller 265S, append `--device fr265s` to the first command.

```bash
python3 tools/new_face.py morning_sky
cd faces/morning_sky
./build.sh test
./build.sh sim
```

You should see **Morning Sky** with a peach sunrise above the digital time and the date below. The generator creates a new app ID and refuses to overwrite an existing directory. Keep that ID for future versions of the same face.

**Make a visible change.** In `source/FaceView.mc`, change `SUN` from `0xFFAE70` to `0x69D9C5`. Stop the running face with **File → Kill App** in the simulator, then run `./build.sh sim` again. The sunrise, colon and date should turn mint.

| To change | Edit |
| --- | --- |
| Background and text colors | `SKY` and `TEXT` in `source/FaceView.mc` |
| Sunrise or custom artwork | `drawArt()` in the same file. See [the bitmap example](docs/customize.md). |
| Time layout and dim display | `onUpdate()` in the same file |
| Watch menu name and icon | `resources/strings/strings.xml` and `resources/drawables/icon.svg` |
| Formatting tests | `tests/ClockTests.mc` |

Open the generated face directory in VS Code. Keep it inside the repository to use the shared Bash build helper. On Windows, use the Monkey C extension's **Run Without Debugging** and **Build for Device** commands with that directory open. The Windows workflow has not been tested here.

## Install on a watch

Run `./build.sh release` from your face directory. Copy the resulting `bin/*-release.prg` to the watch's `GARMIN/APPS` directory over USB. Choose **MTP** on the watch if prompted. On macOS use an MTP client and close Garmin Express if it has the connection. Safely disconnect when the transfer finishes, then hold **UP → Watch Face** on the watch, select your face and choose **START → Apply**.

See [Garmin's sideloading guide](https://forums.garmin.com/developer/connect-iq/w/wiki/4/new-developer-faq) and [troubleshooting](docs/customize.md#troubleshooting).

## Reuse

The [MIT license](LICENSE) covers the code, documentation and complete starter template, including its SVG icon. Keep the license notice when you distribute the starter or a derivative. [Gilded Pond artwork and bitmap fonts](faces/gilded_pond/ASSETS.md) are excluded. The starter has no dependency on them.
