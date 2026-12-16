import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

function displayHour(hour as Number, use24 as Boolean) as String {
    if (!use24) {
        hour = hour % 12;
        if (hour == 0) { hour = 12; }
    }
    return hour.format("%02d");
}

class FaceView extends WatchUi.WatchFace {
    // Start by changing these three colors.
    private const SKY = 0x0A1828;
    private const SUN = 0xFFAE70;
    private const TEXT = 0xFFEFD1;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    private const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    private var asleep as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onEnterSleep() as Void {
        asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        asleep = false;
        WatchUi.requestUpdate();
    }

    // Replace this drawing with your own motif, or draw a background bitmap.
    private function drawArt(dc as Dc, x as Number, y as Number) as Void {
        var r = dc.getWidth() / 14;
        dc.setColor(SUN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, r);
        dc.setColor(SKY, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - r, y, r * 2 + 1, r + 1);
        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 3; i++) {
            var half = r + 12 - i * 12;
            dc.fillRectangle(x - half, y + i * 7, half * 2, 2);
        }
    }

    function onUpdate(dc as Dc) as Void {
        var x = dc.getWidth() / 2;
        var y = dc.getHeight() / 2;
        var now = System.getClockTime();
        var hour = displayHour(now.hour, System.getDeviceSettings().is24Hour);
        var minute = now.min.format("%02d");
        if (asleep) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
            dc.clear();
            dc.setColor(0x968777, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y - 50 + 100 * (now.min % 2), Graphics.FONT_LARGE,
                        hour + ":" + minute, CENTER);
            return;
        }
        dc.setColor(TEXT, SKY);
        dc.clear();
        drawArt(dc, x, y / 2);
        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x - 13, y, Graphics.FONT_NUMBER_MILD, hour,
                    Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(x + 13, y, Graphics.FONT_NUMBER_MILD, minute,
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var day = DAYS[(date.day_of_week as Number) - 1] + " " + date.day.toString();
        dc.setColor(SUN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y - 10, 4);
        dc.fillCircle(x, y + 10, 4);
        dc.drawText(x, y + y * 2 / 5, Graphics.FONT_MEDIUM, day, CENTER);
    }
}
