import Toybox.Lang;
import Toybox.Test;

(:test)
function growthThresholds(logger as Test.Logger) as Boolean {
    // A goal other than 10,000 makes hard-coded step thresholds fail.
    var boundaries = [800, 2000, 3200, 4400, 5600, 6800, 8000, 10000];
    for (var i = 0; i < boundaries.size(); i++) {
        Test.assertEqual(i, Pond.stage(boundaries[i] - 1, 8000));
        Test.assertEqual(i + 1, Pond.stage(boundaries[i], 8000));
    }
    Test.assertEqual(8, Pond.stage(31500, 8000));
    Test.assertEqual(0, Pond.stage(0, 8000));
    Test.assertEqual(0, Pond.stage(6400, 0));
    Test.assertEqual(0, Pond.stage(6400, null));
    Test.assertEqual(0, Pond.stage(null, 6000));
    return true;
}

(:test)
function clockFormat(logger as Test.Logger) as Boolean {
    Test.assertEqual("12", Pond.hour(0, false));
    Test.assertEqual("00", Pond.hour(0, true));
    Test.assertEqual("12", Pond.hour(12, false));
    Test.assertEqual("03", Pond.hour(15, false));
    Test.assertEqual("23", Pond.hour(23, true));
    return true;
}

(:test)
function metricFormat(logger as Test.Logger) as Boolean {
    Test.assertEqual("--", Pond.count(null));
    Test.assertEqual("0", Pond.count(0));
    Test.assertEqual("999", Pond.count(999));
    Test.assertEqual("1,001", Pond.count(1001));
    Test.assertEqual("12,028", Pond.count(12028));
    Test.assertEqual("--", Pond.temperature(null, false));
    Test.assertEqual("32°", Pond.temperature(0, true));
    Test.assertEqual("-10°", Pond.temperature(-10, false));
    Test.assertEqual("100°", Pond.temperature(37.8, true));
    return true;
}

// Exercise the resource compiler and every pair of tiles on the target device.
(:test)
function artworkDimensions(logger as Test.Logger) as Boolean {
    var left = LilyTiles.WEST;
    var right = LilyTiles.EAST;
    Test.assertEqual(Pond.stage(12500, 10000) + 1, left.size());
    Test.assertEqual(left.size(), right.size());
    var bg = Toybox.WatchUi.loadResource(Rez.Drawables.Pond) as Toybox.Graphics.BitmapType;
    Test.assertEqual(416, bg.getWidth());
    Test.assertEqual(416, bg.getHeight());
    for (var i = 0; i < left.size(); i++) {
        var w = Toybox.WatchUi.loadResource(left[i]) as Toybox.Graphics.BitmapType;
        var e = Toybox.WatchUi.loadResource(right[i]) as Toybox.Graphics.BitmapType;
        Test.assertEqual(114, w.getWidth());
        Test.assertEqual(148, w.getHeight());
        Test.assertEqual(112, e.getWidth());
        Test.assertEqual(122, e.getHeight());
    }
    return true;
}
