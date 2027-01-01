import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Position;
import Toybox.Application;

class SkimoView extends WatchUi.DataField {

    hidden var mBgColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mTimerColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mAscentColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mDescentColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mPaceColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mDistColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mPosColor as ColorValue = Graphics.COLOR_WHITE;
    hidden var mInfoColor as ColorValue = Graphics.COLOR_WHITE;

    hidden var mShowPace as Boolean = true;
    hidden var mShowVspeed as Boolean = true;
    hidden var mShowTime as Boolean = true;
    hidden var mShowAlt as Boolean = true;
    hidden var mShowHdg as Boolean = true;
    hidden var mShowSpeed as Boolean = true;

    hidden var mVspeedArr as Array = [0];
    hidden var mLastAlt as Numeric = 0;
    hidden var mLastTime as Numeric = 0;
    hidden var mLastVspeed as Numeric = 0;
    hidden var mWindowSize = 10;    ;

    hidden var mTimer as String = "--";
    hidden var mPace_vspeed as String = "--";
    hidden var mDistance as String = "--";
    hidden var mAscent as String = "--";
    hidden var mDescent as String = "--";
    hidden var mTime_alt_hdg as String = "--";
    hidden var mPos as String = "--";
    hidden var mBatColor as ColorValue = Graphics.COLOR_DK_GRAY;
    hidden var mGpsColor as ColorValue = Graphics.COLOR_DK_GRAY;

    function initialize() {
        DataField.initialize();
        self.getSettings();
    }

    // Set your layout here. Anytime the size of obscurity of
    // the draw context is changed this will be called.
    function onLayout(dc as Dc) as Void {
        View.setLayout(Rez.Layouts.MainLayout(dc));
    }

    // The given info object contains all the current workout information.
    // Calculate a value and save it locally in this method.
    // Note that compute() and onUpdate() are asynchronous, and there is no
    // guarantee that compute() will be called before onUpdate().
    function compute(info as Activity.Info) as Void {

        var timer = null;
        var distance = null;
        var ascent = null;
        var descent = null;
        var pace = null;
        var speed = null;
        var vspeed = null;
        var alt = null;
        var hdg = null;
        var pos = null;
        var gps = null;
        var bat = null;

        try{
            var deviceInfo = System.getSystemStats();

            timer = info.timerTime != null ? info.timerTime/1000.0 : null;
            speed = info.currentSpeed != null ? info.currentSpeed*3.6 : null;
            pace = (info.currentSpeed != null && info.currentSpeed !=0) ? 60.0/(info.currentSpeed*3.6) : null; //pace in min/km
            distance = info.elapsedDistance != null ? info.elapsedDistance/1000.0 : null; // dist in km
            ascent = info.totalAscent;
            descent = info.totalDescent;
            alt = info.altitude;
            hdg = info.currentHeading != null ? info.currentHeading*180/3.1415 : null;
            pos = info.currentLocation;
            gps = info.currentLocationAccuracy;
            bat = deviceInfo.battery;
            vspeed = self.getVspeed(alt);
            
        }catch(ex){
            System.println("ERROR -- SkimoView.compute -- " + ex.getErrorMessage());
        }

        // 'safe' functions which have all a try-catch inside for a faster debug
        mTimer = self.timerString(timer);
        mPace_vspeed = self.paceString(pace, vspeed);
        mAscent = self.ascentString(ascent);
        mDescent = self.descentString(descent);
        mDistance = self.distanceString(distance);
        mTime_alt_hdg = self.infoString(alt, hdg, speed);
        mPos = self.positionString(pos);
        mBatColor = self.batColor(bat);
        mGpsColor = self.gpsColor(gps);
        
    }

    // Display the value you computed here. This will be called
    // once a second when the data field is visible.
    function onUpdate(dc as Dc) as Void {

        if(SETTINGSCHANGED){
            self.getSettings();
            self.applySettings();
        }

        (View.findDrawableById("timer") as Text).setText(mTimer);
        (View.findDrawableById("distance") as Text).setText(mDistance);
        (View.findDrawableById("ascent") as Text).setText(mAscent);
        (View.findDrawableById("pace_vspeed") as Text).setText(mPace_vspeed);
        (View.findDrawableById("descent") as Text).setText(mDescent);
        (View.findDrawableById("time_alt_hdg") as Text).setText(mTime_alt_hdg);
        (View.findDrawableById("pos") as Text).setText(mPos);
        (View.findDrawableById("bat") as Text).setColor(mBatColor);
        (View.findDrawableById("gps") as Text).setColor(mGpsColor);

        // Call parent's onUpdate(dc) to redraw the layout
        View.onUpdate(dc);

        SETTINGSCHANGED = false;
    }

    hidden function paceString(pace as Numeric?, vspeed as Numeric?) as String {
        
        try{
            var part1, part2;
            
            if(mShowPace){
                if(pace == null || pace > 59.9){
                    part1 = "--/km";
                }
                else{
                    var min = Math.floor(pace) as Number;
                    var sec = Math.floor((pace - min)*60);
                    part1 = format("$1$'$2$/km", [min.format("%2d"), sec.format("%02d")]);
                }
            }else{
                part1 = "";
            }
            if(mShowVspeed){
                if(vspeed == null){
                    part2 = "--m/h";
                }
                else{
                    part2 = format("$1$m/h", [vspeed.format("%d")]);
                }
            }else{
                part2 = "";
            }
            
            if(mShowPace && mShowVspeed){
                return (part1 + "  |  " + part2);
            }
            else if(mShowPace){
                return part1;
            }
            else if(mShowVspeed){
                return part2;
            }
            else{
                return "";
            }
            

        }catch(ex){
            System.println("ERROR -- SkimoView.paceString -- " + ex.getErrorMessage());
            return "err";
        }
    }
    
    hidden function timerString(timer as Numeric?) as String {
            
        try{
            if(timer == null){
                return "00:00";
            }
            
            var string = "";

            var hours = Math.floor(timer/3600.0) as Number;
            var min = Math.floor((timer - hours*3600)/60.0) as Number;
            var sec = Math.floor(timer - hours*3600 - min*60) as Number;

            if(hours > 0){
                string = format("$1$h $2$:$3$", [hours.format("%02d"), min.format("%02d"), sec.format("%02d")]);
            }
            else{
                string = format("$1$:$2$", [min.format("%02d"), sec.format("%02d")  ]);
            }
            return string;
        }catch(ex){
            System.println("ERROR -- SkimoView.timerString -- " + ex.getErrorMessage());
            return "err";
        }
    }

    hidden function ascentString(ascent as Numeric?) as String {
            
        try{
            if(ascent == null){
                return "D+  --";
            }
            
            var string = format("D+ $1$", [ascent.format("%4d")]);
            return string;

        }catch(ex){
            System.println("ERROR -- SkimoView.ascentString -- " + ex.getErrorMessage());
            return "err";
        }
    }

    hidden function descentString(descent as Numeric?) as String {
            
        try{
            if(descent == null){
                return "D-  --";
            }
            
            var string = format("D- $1$", [descent.format("%4d")]);
            return string;

        }catch(ex){
            System.println("ERROR -- SkimoView.descentString -- " + ex.getErrorMessage());
            return "err";
        }
    }

    hidden function distanceString(dist as Numeric?) as String {
            
        try{
            if(dist == null){
                return "-- km";
            }
            
            var string = format("$1$km", [dist.format("%4.2f")]);
            return string;

        }catch(ex){
            System.println("ERROR -- SkimoView.distString -- " + ex.getErrorMessage());
            return "err";
        }
    }

    hidden function infoString(alt as Numeric?, hdg as Numeric?, speed as Numeric?) as String {
            
        try{
            var part1, part2, part3, timeStr;

            // time
            if(mShowTime){
                var time = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
                timeStr = format("$1$:$2$  ", [time.hour.format("%02d"), time.min.format("%02d")]);
            }
            else{
                timeStr = "";
            }
            
            // alt
            if(mShowAlt){
                if(alt == null){
                    part1 = "  --  ";
                }
                else{
                    part1 = format("$1$m  ", [alt.format("%4d")]);
                }
            }else{
                part1 = "";
            }
            // hdg
            if(mShowHdg){
                if(hdg == null){
                    part2 = "  --  ";
                }
                else{
                    if(hdg < 0){
                        hdg += 360;
                    }
                    part2 = format("$1$°  ", [hdg.format("%03d")]);
                }
            }else{
                part2 = "";
            }
            // speed
            if(mShowSpeed){
                if(speed == null){
                    part3 = "  --  ";
                }
                else{
                    part3 = format("$1$km/h", [speed.format("%3.1f")]);
                }
            }else{
                part3 = "";
            }
            
            
            var string = format("$1$$2$$3$$4$", [timeStr, part1, part2, part3]);
            
            return string;

        }catch(ex){
            System.println("ERROR -- SkimoView.infoString -- " + ex.getErrorMessage());
            return "ciao";
        }
    }

    hidden function positionString(pos as Location?) as String {
            
        try{
            if(pos == null){
                return "--      --";
            }
            var degPos = pos.toDegrees();
            var lat = degPos[0] as Double;
            var lon = degPos[1] as Double;
            var string = format("$1$  $2$", [lat.format("%3.5f"), lon.format("%3.5f")]);
           
            return string;

        }catch(ex){
            System.println("ERROR -- SkimoView.positionString -- " + ex.getErrorMessage());
            return "err";
        }
    }

    hidden function batColor(bat as Numeric?) as ColorValue {
            
        try{
            if(bat == null){
                return Graphics.COLOR_DK_GRAY;
            }
            else if(bat < 20){
                return Graphics.COLOR_RED;
            }
            else if(bat < 50){
                return Graphics.COLOR_YELLOW;
            }
            else{
                return Graphics.COLOR_GREEN;
            }

        }catch(ex){
            System.println("ERROR -- SkimoView.batColor -- " + ex.getErrorMessage());
            return Graphics.COLOR_WHITE;
        }
    }

    hidden function gpsColor(gps as Numeric?) as ColorValue {
            
        try{
            if(gps == null){
                return Graphics.COLOR_DK_GRAY;
            }
            else if(gps < 2){
                return Graphics.COLOR_RED;
            }
            else if(gps < 3){
                return Graphics.COLOR_YELLOW;
            }
            else{
                return Graphics.COLOR_BLUE;
            }

        }catch(ex){
            System.println("ERROR -- SkimoView.gpsColor -- " + ex.getErrorMessage());
            return Graphics.COLOR_WHITE;
        }
    }

    hidden function getVspeed(currAlt as Numeric?) as Numeric? {

        try{
            if(currAlt == null){
                return null;
            }
            var currVspeed, smoothedVspeed;
            var currTime = System.getTimer().toFloat(); // millisec
            var mean = 0;

            currVspeed = ((currAlt as Float) - (mLastAlt as Float))/((currTime as Float) - (mLastTime as Float)); // vspeed in m/millisecond
            currVspeed *= 1000*3600; // m/h
            self.mVspeedArr.add(currVspeed);
            
            // smoothing array max size 
            if(self.mVspeedArr.size() > mWindowSize){
                self.mVspeedArr = self.mVspeedArr.slice(1, null) as Array;
            }

            mVspeedArr.sort(null); // sort in ascending order
            smoothedVspeed = mVspeedArr[Math.floor(mVspeedArr.size()/2) as Number];

            mean = (smoothedVspeed+mLastVspeed)/2.0 as Float;

            mLastAlt = currAlt;
            mLastTime = currTime;
            mLastVspeed = smoothedVspeed;

            return mean;
        }catch(ex){
            System.println("ERROR -- SkimoView.getVspeed -- " + ex.getErrorMessage());
            return 0;
        }
    }


    hidden function getSettings() as Void {

        mBgColor = Properties.getValue("background-color") as ColorValue;
        mTimerColor = Properties.getValue("timer-color") as ColorValue;
        mAscentColor = Properties.getValue("ascent-color") as ColorValue;
        mDescentColor = Properties.getValue("descent-color") as ColorValue;
        mPaceColor = Properties.getValue("pace_vspeed-color") as ColorValue;
        mDistColor = Properties.getValue("distance-color") as ColorValue;
        mPosColor = Properties.getValue("pos-color") as ColorValue;
        mInfoColor = Properties.getValue("time-color") as ColorValue;

        mShowPace = Properties.getValue("show-pace") as Boolean;
        mShowVspeed = Properties.getValue("show-vspeed") as Boolean;
        mShowTime = Properties.getValue("show-time") as Boolean;
        mShowAlt = Properties.getValue("show-alt") as Boolean;
        mShowHdg = Properties.getValue("show-hdg") as Boolean;
        mShowSpeed = Properties.getValue("show-speed") as Boolean;
    }

    hidden function applySettings() as Void {
        (View.findDrawableById("timer") as Text).setColor(mTimerColor);
        (View.findDrawableById("distance") as Text).setColor(mDistColor);
        (View.findDrawableById("ascent") as Text).setColor(mAscentColor);
        (View.findDrawableById("pace_vspeed") as Text).setColor(mPaceColor);
        (View.findDrawableById("descent") as Text).setColor(mDescentColor);
        (View.findDrawableById("time_alt_hdg") as Text).setColor(mInfoColor);
        (View.findDrawableById("pos") as Text).setColor(mPosColor);
    }
}
