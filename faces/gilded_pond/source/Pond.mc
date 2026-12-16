import Toybox.Lang;
import Toybox.Math;

// Keep goal math independent of the clock and the watch's sensors.
module Pond {
    function stage(steps as Number?, goal as Number?) as Number {
        if (steps == null || steps <= 0 || goal == null || goal <= 0) {
            return 0;
        }
        var percent = steps * 100 / goal;
        if (percent >= 125) { return 8; }
        if (percent >= 100) { return 7; }
        if (percent >= 85) { return 6; }
        if (percent >= 70) { return 5; }
        if (percent >= 55) { return 4; }
        if (percent >= 40) { return 3; }
        if (percent >= 25) { return 2; }
        if (percent >= 10) { return 1; }
        return 0;
    }

    function hour(value as Number, military as Boolean) as String {
        if (!military) {
            value = value % 12;
            if (value == 0) { value = 12; }
        }
        return value.format("%02d");
    }

    function temperature(celsius as Numeric?, fahrenheit as Boolean) as String {
        if (celsius == null) { return "--"; }
        var value = celsius.toFloat();
        if (fahrenheit) { value = value * 1.8 + 32; }
        return Math.round(value).toNumber().toString() + "°";
    }

    function count(value as Number?) as String {
        if (value == null) { return "--"; }
        if (value < 1000) { return value.toString(); }
        return (value / 1000).toString() + "," + (value % 1000).format("%03d");
    }
}
