import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

var SETTINGSCHANGED as Lang.Boolean = true;

class SkimoApp extends Application.AppBase {

    enum Mode {
        DARK_MODE,
        LIGHT_MODE
    }

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {

    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    function onSettingsChanged() as Void {
        SETTINGSCHANGED = true;
    }

    //! Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new SkimoView() ];
    }

}

function getApp() as SkimoApp {
    return Application.getApp() as SkimoApp;
}