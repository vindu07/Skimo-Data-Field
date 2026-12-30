import Toybox.Application;
import Toybox.Graphics;
import Toybox.WatchUi;

class Background extends WatchUi.Drawable {

    hidden var mColor as ColorValue;

    function initialize() {
        var dictionary = {
            :identifier => "Background"
        };

        Drawable.initialize(dictionary);

        mColor = Graphics.COLOR_BLACK;

        self.getSettings();
    }

    function draw(dc as Dc) as Void {

        if(SETTINGSCHANGED){
            self.getSettings();
        }
        dc.setColor(Graphics.COLOR_TRANSPARENT, mColor);
        dc.clear();
    }

    hidden function getSettings() as Void {
        mColor = Properties.getValue("background-color") as ColorValue;
    }

}
