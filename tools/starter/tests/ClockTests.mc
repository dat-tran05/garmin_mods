import Toybox.Lang;
import Toybox.Test;

(:test)
function clockFormat(logger as Test.Logger) as Boolean {
    Test.assertEqual("12", displayHour(0, false));
    Test.assertEqual("00", displayHour(0, true));
    Test.assertEqual("12", displayHour(12, false));
    Test.assertEqual("05", displayHour(17, false));
    Test.assertEqual("23", displayHour(23, true));
    return true;
}
