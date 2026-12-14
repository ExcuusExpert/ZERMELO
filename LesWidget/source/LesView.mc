import Toybox.Application;
import Toybox.Communications;
import Toybox.Graphics;
import Toybox.WatchUi;

class LesView extends WatchUi.View {
    var index = 0;
    var status = "";
    var bezig = false;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        ophalen();
    }

    function ophalen() {
        if (bezig) { return; }
        bezig = true;
        status = "Laden...";
        WatchUi.requestUpdate();
        Communications.makeWebRequest(
            Config.URL,
            { "key" => Config.SLEUTEL },
            {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            },
            method(:ontvangen));
    }

    function ontvangen(code, data) {
        bezig = false;
        if (code == 200 && data != null && data["l"] != null) {
            Application.Storage.setValue("lessen", data["l"]);
            index = 0;
            status = "";
        } else {
            status = "Niet bijgewerkt (" + code + ")";
        }
        WatchUi.requestUpdate();
    }

    function blader(stap) {
        var n = Rooster.komende().size();
        if (n > 0) {
            index = (index + stap + n) % n;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var lessen = Rooster.komende();
        if (lessen.size() == 0) {
            regel(dc, 50, Graphics.FONT_SMALL, status.length() > 0 ? status : "Geen lessen");
            return;
        }
        if (index >= lessen.size()) { index = 0; }
        var les = lessen[index];
        regel(dc, 18, Graphics.FONT_SMALL, Rooster.wanneer(les));
        regel(dc, 40, Graphics.FONT_LARGE, les["r"]);
        regel(dc, 60, Graphics.FONT_SMALL, les["v"]);
        regel(dc, 74, Graphics.FONT_SMALL, Rooster.tijd(les["s"]) + " - " + Rooster.tijd(les["e"]));
        regel(dc, 88, Graphics.FONT_XTINY, status);
    }

    // y in procenten van de schermhoogte
    function regel(dc, y, font, tekst) {
        dc.drawText(dc.getWidth() / 2, dc.getHeight() * y / 100, font, tekst,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class LesDelegate extends WatchUi.BehaviorDelegate {
    var view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        view = v;
    }

    function onNextPage() {
        view.blader(1);
        return true;
    }

    function onPreviousPage() {
        view.blader(-1);
        return true;
    }

    function onSelect() {
        view.ophalen();
        return true;
    }
}
