import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Position;
import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Time;
import Toybox.Math;

class WatchFace2View extends WatchUi.WatchFace {
    var updateTimer;
    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Get the current time and format it correctly

        View.onUpdate(dc);
        var timeFormat = "$1$:$2$";
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        var pos = Position.getInfo();
        var PMAM = View.findDrawableById("AmPm") as Text;

        var h = dc.getHeight();
        var w = dc.getWidth();
        var conditions = Toybox.Weather.getCurrentConditions();


        var activityInfo = ActivityMonitor.getInfo();
        var info = Activity.getActivityInfo();

        var calories = 0;
        var systemStats = System.getSystemStats();

        var battery = systemStats.battery.toLong();
        var dateInfo = Time.Gregorian.info(Time.now(), Time.FORMAT_LONG);

        if (!Application.Properties.getValue("UseMilitaryFormat")) {
            if (hours > 12) {
                hours = hours - 12;
            }
            var ampm = clockTime.hour < 12 ? "AM" : "PM";
            PMAM.setText(ampm);
        } else {
            if (Application.Properties.getValue("UseMilitaryFormat")) {
                timeFormat = "$1$$2$";
                hours = hours.format("%02d");
            }
            PMAM.setText("");
        }



        if (activityInfo != null) {
            calories = activityInfo.calories;
        }
        var heartRate = info.currentHeartRate;
        if (heartRate == null) {
          heartRate = "--";
        }

        var weatherStringH;
        var weatherStringL;
        

        if(conditions == null) {
            weatherStringH = "H: --";
            weatherStringL = "L: --";
        }

        else {

            if(Application.Properties.getValue("Metric")){
            weatherStringH = Lang.format("H: $1$C", [conditions.highTemperature.format("%2d")]);
            weatherStringL = Lang.format("L: $1$C", [conditions.lowTemperature.format("%2d")]);

            }
            else{
            weatherStringH = Lang.format("H: $1$F", [((conditions.highTemperature * 1.8) + 32).format("%2d")]);
            weatherStringL = Lang.format("L: $1$F", [((conditions.lowTemperature * 1.8 ) + 32).format("%2d")]);
            }
            
        }

        var timeString = Lang.format(timeFormat, [hours, clockTime.min.format("%02d")]);
        var hrString = Lang.format("$1$", [heartRate]);
        var battString = Lang.format("$1$%", [battery]);
        var calorieString = Lang.format("$1$k", [(Math.round((calories / 1000.0)*10)/10.0).format("%.1f")]);
        var dateString = Lang.format("$1$ $2$", [dateInfo.day_of_week, dateInfo.day]);

        var altitudeString = "--";
        if (pos != null && pos.altitude != null) {
            var altitude = pos.altitude;
            // Check for reasonable altitude values (between -500 and 10000 meters)
            if (altitude > -500 && altitude < 10000) {
                if(Application.Properties.getValue("Metric")){
                    altitudeString = Lang.format("$1$m", [altitude.toNumber()]);
                } else {
                    var altitudeFeet = (altitude * 3.28084).toNumber();
                    altitudeString = Lang.format("$1$f", [altitudeFeet]);
                }
            }
        }
       
        // Update the view
        var view = View.findDrawableById("TimeLabel") as Text;
        var HR = View.findDrawableById("HeartRate") as Text;
        var BATT = View.findDrawableById("Battery") as Text;
        var CAL = View.findDrawableById("Calorie") as Text;
        var ALT = View.findDrawableById("Altitude") as Text;
        var DATE = View.findDrawableById("Date") as Text;
        var TEMPH = View.findDrawableById("tempH") as Text;
        var TEMPL = View.findDrawableById("tempL") as Text;


        view.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        view.setText(timeString);
        HR.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        HR.setText(hrString);
        BATT.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        BATT.setText(battString); 
        CAL.setColor(Application.Properties.getValue("ForegroundColor") as Number);   
        CAL.setText(calorieString);
        ALT.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        ALT.setText(altitudeString);
        DATE.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        DATE.setText(dateString);
        TEMPH.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        TEMPH.setText(weatherStringH);
        TEMPL.setColor(Application.Properties.getValue("ForegroundColor") as Number);
        TEMPL.setText(weatherStringL);
        


        dc.drawLine(0, h * 0.65, w, h * 0.65);
        dc.drawLine(0, h * 0.35, w, h * 0.35);

        dc.drawLine(w * 0.35, h * 0.75, w * 0.35, h * 0.90);
        dc.drawLine(w * 0.65, h * 0.75, w * 0.65, h * 0.90);

        dc.drawLine(w * 0.35, h * 0.1, w * 0.35, h * 0.25);
        dc.drawLine(w * 0.65, h * 0.1, w * 0.65, h * 0.25);
        

        // Call the parent onUpdate function to redraw the layout
        
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

}
