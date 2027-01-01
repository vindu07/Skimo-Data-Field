import Toybox.Application;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.System;

class Layout extends WatchUi.Drawable {

    hidden var mY1 as Numeric;
    hidden var mY2 as Numeric;
    hidden var mX1 as Numeric;
    hidden var mThickness as Numeric = 2;
    hidden var mColor as ColorValue = Graphics.COLOR_WHITE;

    function initialize(params as Dictionary) {
        params[:identifier] = "Layout";
        Drawable.initialize(params);

        mY1 = params[:y1] as Numeric;
        mY2 = params[:y2] as Numeric;
        mX1 = params[:x1] as Numeric;
        mThickness = params[:thickness] as Numeric;

        self.getSettings();
    }

    function draw(dc as Dc) as Void {

        if(SETTINGSCHANGED){
            self.getSettings();
        }

        dc.setColor(mColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(mThickness);
        dc.drawLine(0, mY1, System.getDeviceSettings().screenWidth, mY1);
        dc.drawLine(0, mY2, System.getDeviceSettings().screenWidth, mY2);
        dc.drawLine(mX1, mY1, mX1, mY2);
    }

    hidden function getSettings() as Void {
        mColor = Properties.getValue("layout-color") as ColorValue;
    }

}
