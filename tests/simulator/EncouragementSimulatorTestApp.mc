import Toybox.Application;
import Toybox.WatchUi;

class EncouragementSimulatorTestApp extends Application.AppBase {
    public function initialize() {
        AppBase.initialize();
    }

    public function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new $.EncouragementView();
        view.setSimulatedActivity(true);
        return [view];
    }
}
