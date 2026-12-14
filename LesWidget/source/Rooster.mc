import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:glance)
module Rooster {
    // Opgeslagen lessen die nog niet voorbij zijn
    function komende() {
        var alle = Application.Storage.getValue("lessen");
        var uit = [];
        if (alle != null) {
            var nu = Time.now().value();
            for (var i = 0; i < alle.size(); i++) {
                if (alle[i]["e"] > nu) { uit.add(alle[i]); }
            }
        }
        return uit;
    }

    function tijd(epoch) {
        var t = Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        return t.hour.format("%02d") + ":" + t.min.format("%02d");
    }

    function wanneer(les) {
        var nu = Time.now().value();
        if (les["s"] <= nu) { return "NU"; }
        var d = Gregorian.info(new Time.Moment(les["s"]), Time.FORMAT_SHORT);
        var v = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        if (d.day == v.day && d.month == v.month) { return "STRAKS"; }
        var dagen = ["zo", "ma", "di", "wo", "do", "vr", "za"];
        return dagen[d.day_of_week - 1] + " " + d.day + "-" + d.month;
    }
}
