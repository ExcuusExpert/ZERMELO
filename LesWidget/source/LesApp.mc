import Toybox.Application;
import Toybox.WatchUi;

(:glance)
class LesApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new LesView();
        return [view, new LesDelegate(view)];
    }

    function getGlanceView() {
        return [new LesGlance()];
    }
}
