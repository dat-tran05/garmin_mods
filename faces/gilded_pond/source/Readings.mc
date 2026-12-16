import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Weather;

class Readings {
    var high as String = "--";
    var low as String = "--";
    var body as String = "--";
    var heart as String = "--";
    var count as String = "--";
    var battery as Number = 0;
    var stage as Number = 0;

    // Ignore gaps and stale samples (e.g. after taking the watch off).
    private function recent(history as SensorHistory.SensorHistoryIterator,
                            cutoff as Number) as String {
        for (var i = 0; i < 5; i++) {
            var sample = history.next();
            if (sample == null || sample.when.value() < cutoff) { break; }
            var value = sample.data;
            if (value != null && value > 0) { return value.toNumber().toString(); }
        }
        return "--";
    }

    function refresh(now as Number) as Void {
        var info = ActivityMonitor.getInfo();
        stage = Pond.stage(info.steps, info.stepGoal);
        count = Pond.count(info.steps);
        battery = System.getSystemStats().battery.toNumber();
        var weather = Weather.getCurrentConditions();
        var imperial = System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
        high = Pond.temperature(weather == null ? null : weather.highTemperature, imperial);
        low = Pond.temperature(weather == null ? null : weather.lowTemperature, imperial);

        var options = { :period => 5, :order => SensorHistory.ORDER_NEWEST_FIRST };
        body = recent(SensorHistory.getBodyBatteryHistory(options), now - 1800);
        heart = recent(SensorHistory.getHeartRateHistory(options), now - 300);
    }
}
