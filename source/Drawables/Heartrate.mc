import Toybox.Application;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Activity;
import Toybox.UserProfile;

class Heartrate extends WatchUi.Drawable {

    hidden var heartZones as Array = UserProfile.getHeartRateZones(UserProfile.getCurrentSport());

    hidden var zone1 as Numeric = 90;
    hidden var zone2 as Numeric = 120;
    hidden var zone3 as Numeric = 150;
    hidden var zone4 as Numeric = 180;

    hidden var mColorZone as [ColorValue, String];
    hidden var mX as Numeric;
    hidden var mY as Numeric;
    hidden var mInRadius as Numeric;
    hidden var mOutRadius as Numeric;
    hidden var mTextPos as Numeric;

    function initialize(params as Dictionary) {
        params[:identifier] = "Heartrate";
        Drawable.initialize(params);

        mColorZone = [Graphics.COLOR_WHITE, ""];
        mX = params[:x] as Numeric;
        mY = params[:y] as Numeric;
        mInRadius = params[:inRadius] as Numeric;
        mOutRadius = params[:outRadius] as Numeric;
        mTextPos = params[:textPos] as Numeric;

        if(heartZones != null){
            zone1 = heartZones[2];
            zone2 = heartZones[3];
            zone3 = heartZones[4];
            zone4 = heartZones[5];
        }

        self.getSettings();
    }

    // Heart Rate or -1 if invalid value
    function getHr() as Number {
        var rate = Activity.getActivityInfo().currentHeartRate;         
        if(rate != null && rate > 0 && rate < 220){
            return rate;
        }
        return -1;
    }

    // color code + string of the current hr zone
    function getColorAndZone(hr as Number) as [ColorValue, String] {

        if(hr == -1){
            return [Graphics.COLOR_WHITE, ""];
        }
        
        var color = Graphics.COLOR_RED;
        var zone = "L5";

        if(hr < zone1){
            color = Graphics.COLOR_DK_GRAY;
            zone = "L1";
        }
        else if(hr < zone2){
            color = Graphics.COLOR_BLUE;
            zone = "L2";
        }
        else if(hr < zone3){
            color = Graphics.COLOR_GREEN;
            zone = "L3";
        }
        else if(hr < zone4){
            color = Graphics.COLOR_YELLOW;
            zone = "L4";
        }

        return [color, zone];
    }

    function draw(dc as Dc) as Void {

        if(SETTINGSCHANGED){
            self.getSettings();
        }

        var hr = self.getHr();
        mColorZone = self.getColorAndZone(hr);
        var offset = .001;
        var text = "--";
        if(hr != -1){
            offset = ((hr as Float)/220.0)*120 as Numeric;
            text = format("$1$ $2$", [hr, mColorZone[1]]);
        }

        var thickness = mOutRadius - mInRadius;

        self.drawHrArc(dc, offset, thickness, mColorZone[1]);
        
        dc.setColor(mColorZone[0], Graphics.COLOR_TRANSPARENT);     
        dc.drawText(mX, mTextPos, Graphics.FONT_MEDIUM, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    hidden function getSettings() as Void {
        
    }

    hidden function drawHrArc(dc as Graphics.Dc, arcLen as Numeric, thick as Number, hrZone as String) as Void {

        var gap = 3; // degrees
        var segment_len = 24; // 24 is total arc length/5
        var Colors = [Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLUE, Graphics.COLOR_GREEN, Graphics.COLOR_YELLOW, Graphics.COLOR_RED];
        var zone = 6; //out of range

        switch(hrZone){
            case "L1": zone = 0; break;
            case "L2": zone = 1; break;
            case "L3": zone = 2; break;
            case "L4": zone = 3; break;
            case "L5": zone = 4; break;
        }

        dc.setPenWidth(thick);
        dc.drawArc(mX, mY, mInRadius+thick/2, Graphics.ARC_CLOCKWISE, 150, 150-arcLen);

        for(var i=0; i<5; i++){

            if(i == zone){
                dc.setPenWidth(thick*3);
            }
            dc.setColor(Colors[i], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(mX, mY, mInRadius+thick/2, Graphics.ARC_CLOCKWISE, 150-i*segment_len, 150-(i+1)*segment_len+gap);
            dc.setPenWidth(thick); 
        }
    }

    function max(a as Number, b as Number) as Number {
        if(a > b){
            return a;
        }
        return b;
    }
    function min(a as Number, b as Number) as Number {
        if(a > b){
            return b;
        }
        return a;
    }
    

}
