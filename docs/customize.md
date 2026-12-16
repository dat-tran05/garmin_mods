# Customizing a generated watch face

Follow the [quick start](../README.md#make-your-first-face) first. Paths below are relative to the generated project, for example `faces/morning_sky/`.

## Replace the sunrise with an image

Use a PNG you have permission to distribute. For this example, make it a 64 × 64 transparent image and save it as `resources/drawables/motif.png`. Add this line inside the existing `<drawables>` element in `resources/drawables/drawables.xml`.

```xml
<bitmap id="Motif" filename="motif.png" />
```

Inside the `FaceView` class in `source/FaceView.mc`, declare the bitmap alongside the other fields.

```monkeyc
private var motif as Graphics.BitmapType;
```

Add this line after `WatchFace.initialize();` in `initialize()` so the face loads the image once.

```monkeyc
motif = WatchUi.loadResource(Rez.Drawables.Motif) as Graphics.BitmapType;
```

Replace the entire `drawArt()` method with the following method. The caller already passes the center of the motif.

```monkeyc
private function drawArt(dc as Dc, x as Number, y as Number) as Void {
    dc.drawBitmap(x - motif.getWidth() / 2, y - motif.getHeight() / 2, motif);
}
```

Run `./build.sh sim`. Check the edges against the round bezel and switch **Settings → Display Mode → Always-On** to check the dim view. Return to **High Power** to wake it. The full artwork should return.

## Make the drawing respond to steps

For a simple first experiment, change the sun color at your daily goal. Add this import to `source/FaceView.mc`.

```monkeyc
import Toybox.ActivityMonitor;
```

In the original sunrise version of `drawArt()`, replace the first `dc.setColor(SUN, Graphics.COLOR_TRANSPARENT);` line with these lines.

```monkeyc
var info = ActivityMonitor.getInfo();
var goal = info.stepGoal;
var steps = info.steps;
var reached = goal != null && goal > 0 && steps != null && steps >= goal;
dc.setColor(reached ? 0x69D9C5 : SUN, Graphics.COLOR_TRANSPARENT);
```

In the simulator use **Simulation → Activity Monitoring → Set Activity Monitor Info**. Set today's goal to 8,000, try 7,999 and 8,000 steps, and click **Apply** after each change. The sun should change from peach to mint. For a more complex face, see how [Gilded Pond](../faces/gilded_pond/source/PondView.mc) caches readings and [selects artwork](../faces/gilded_pond/source/Pond.mc).

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Cannot find `monkeyc` | Select the current SDK or set `CIQ_SDK` to the unpacked directory containing `bin/`. Confirm `java -version` works. |
| Signing key missing | Set `CIQ_KEY` to the full path of your private DER file. Keep the quotes if the path has spaces. |
| Invalid device ID | Download the exact device in SDK Manager. The 265 and 265S have different screen sizes. |
| Simulator cannot connect | Open the Garmin simulator, stop any running app and rerun the command. A successful test ends with a `PASSED` summary. |
| Changes do not appear | Confirm VS Code opened your generated directory and you rebuilt the same face. Check the manifest ID if two projects replace each other. |
| Missing digits or icons | Check the font's glyph set and the IDs in the resource XML. The starter uses device fonts. Gilded Pond has limited character sets. |

## Before sharing

- Run `./build.sh test` and `./build.sh release` in your face directory. Test low-power mode, long values and missing readings. Check battery use on a real watch.
- To check the generator alone, run `python3 tools/test_new_face.py` from the repository root. No SDK or signing key is required.
- Include only your source and assets you can share. Keep private signing keys, personal activity data and generated build folders out of commits.
