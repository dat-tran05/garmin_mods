import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

module LilyTiles {
    const WEST = [Rez.Drawables.West0, Rez.Drawables.West1, Rez.Drawables.West2,
        Rez.Drawables.West3, Rez.Drawables.West4, Rez.Drawables.West5,
        Rez.Drawables.West6, Rez.Drawables.West7, Rez.Drawables.West8];
    const EAST = [Rez.Drawables.East0, Rez.Drawables.East1, Rez.Drawables.East2,
        Rez.Drawables.East3, Rez.Drawables.East4, Rez.Drawables.East5,
        Rez.Drawables.East6, Rez.Drawables.East7, Rez.Drawables.East8];
}

class PondView extends WatchUi.WatchFace {
    private const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    private const IVORY = 0xFFF8ED;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    private var asleep as Boolean = false;
    private var lastMinute as Number = -1;
    private var readings as Readings = new Readings();
    private var pond as Graphics.BitmapType;
    private var west as Graphics.BitmapType;
    private var east as Graphics.BitmapType;
    private var digits as Graphics.FontType;
    private var calendar as Graphics.FontType;
    private var metrics as Graphics.FontType;
    private var compact as Graphics.FontType;

    function initialize() {
        WatchFace.initialize();
        pond = WatchUi.loadResource(Rez.Drawables.Pond) as Graphics.BitmapType;
        west = WatchUi.loadResource(LilyTiles.WEST[0]) as Graphics.BitmapType;
        east = WatchUi.loadResource(LilyTiles.EAST[0]) as Graphics.BitmapType;
        digits = WatchUi.loadResource(Rez.Fonts.TimeDigits) as Graphics.FontType;
        calendar = WatchUi.loadResource(Rez.Fonts.Calendar) as Graphics.FontType;
        metrics = WatchUi.loadResource(Rez.Fonts.Metrics) as Graphics.FontType;
        compact = WatchUi.loadResource(Rez.Fonts.Compact) as Graphics.FontType;
    }

    function onEnterSleep() as Void {
        asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        asleep = false;
        lastMinute = -1;
        WatchUi.requestUpdate();
    }

    private function refresh(now as Number) as Void {
        var current = readings.stage;
        readings.refresh(now);
        if (current != readings.stage) {
            west = WatchUi.loadResource(LilyTiles.WEST[readings.stage]) as Graphics.BitmapType;
            east = WatchUi.loadResource(LilyTiles.EAST[readings.stage]) as Graphics.BitmapType;
        }
    }

    function onUpdate(dc as Dc) as Void {
        var clock = System.getClockTime();
        var hours = Pond.hour(clock.hour, System.getDeviceSettings().is24Hour);
        var minutes = clock.min.format("%02d");
        if (asleep) {
            // Alternate disjoint time positions each minute to protect the OLED.
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
            dc.clear();
            dc.setColor(0xA2967B, Graphics.COLOR_TRANSPARENT);
            dc.drawText(208, 158 + 100 * (clock.min % 2), Graphics.FONT_LARGE,
                        hours + ":" + minutes, CENTER);
            return;
        }
        var now = Time.now();
        var minute = now.value() / 60;
        if (minute != lastMinute) {
            refresh(now.value());
            lastMinute = minute;
        }
        dc.drawBitmap(0, 0, pond);
        dc.drawBitmap(0, 147, west);
        dc.drawBitmap(304, 166, east);

        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var day = DAYS[(date.day_of_week as Number) - 1] + " " + date.day.toString();
        dc.setColor(0xFFF6D9, Graphics.COLOR_TRANSPARENT);
        dc.drawText(208, 73, calendar, day, CENTER);
        dc.setColor(IVORY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(153, 202, digits, hours, CENTER);
        dc.drawText(263, 202, digits, minutes, CENTER);

        var tempFont = (readings.high.length() > 3 || readings.low.length() > 3) ? compact : metrics;
        dc.drawText(116, 276, tempFont, readings.high, CENTER);
        dc.drawText(168, 276, tempFont, readings.low, CENTER);
        dc.drawText(237, 276, metrics, readings.body, CENTER);
        dc.drawText(301, 276, metrics, readings.heart, CENTER);
        dc.drawText(212, 317, metrics, readings.count,
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setPenWidth(2);
        dc.drawRectangle(135, 310, 28, 14);
        dc.fillRectangle(164, 314, 3, 6);
        if (readings.battery > 0) {
            dc.fillRectangle(138, 313, (readings.battery * 22 + 99) / 100, 8);
        }
    }
}
