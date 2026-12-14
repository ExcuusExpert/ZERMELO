import Toybox.Graphics;
import Toybox.WatchUi;

(:glance)
class LesGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc) {
        var lessen = Rooster.komende();
        var boven = "Lesrooster";
        var onder = "Open om te laden";
        if (lessen.size() > 0) {
            var les = lessen[0];
            boven = Rooster.wanneer(les) + " " + Rooster.tijd(les["s"]);
            onder = les["r"] + "  " + les["v"];
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, 0, Graphics.FONT_GLANCE, boven, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(0, dc.getHeight() / 2, Graphics.FONT_GLANCE, onder, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
