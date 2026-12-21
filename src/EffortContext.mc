import Toybox.Activity;
import Toybox.Lang;
import Toybox.System;

module EffortContext {
    var effortTimeEligible = false;
    var slopeEligible = false;
    var speedEligible = false;
    var averageSpeedEligible = false;
    var priorityContext = "NONE";
    var capturedAt = 0;

    var profileName as String = "standard";
    var sustainedEffortDurationSeconds = 60;
    var slopeThresholdPercent = 5.0;
    var currentSpeedThreshold = 25.0 / 3.6;
    var averageSpeedThreshold = 25.0 / 3.6;

    function loadProfile() as Void {
        if (profileName.equals("low")) {
            sustainedEffortDurationSeconds = 120;
            slopeThresholdPercent = 3.0;
            currentSpeedThreshold = 20.0 / 3.6;
            averageSpeedThreshold = 20.0 / 3.6;
        } else if (profileName.equals("high")) {
            sustainedEffortDurationSeconds = 30;
            slopeThresholdPercent = 8.0;
            currentSpeedThreshold = 30.0 / 3.6;
            averageSpeedThreshold = 30.0 / 3.6;
        } else {
            sustainedEffortDurationSeconds = 60;
            slopeThresholdPercent = 5.0;
            currentSpeedThreshold = 25.0 / 3.6;
            averageSpeedThreshold = 25.0 / 3.6;
        }

    }

    function setCustomProfile(duration as Number, slope as Float, currentSpeed as Float, averageSpeed as Float) as Boolean {
        if (duration != 30 && duration != 60 && duration != 120) {
            return false;
        }
        if (slope < 0.0 || slope > 100.0 || currentSpeed <= 0.0 || averageSpeed <= 0.0) {
            return false;
        }

        profileName = "custom";
        sustainedEffortDurationSeconds = duration;
        slopeThresholdPercent = slope;
        currentSpeedThreshold = currentSpeed;
        averageSpeedThreshold = averageSpeed;
        return true;
    }

    function selectPriorityContext(effortTime, slope, speed, averageSpeed) as String {
        if (effortTime) {
            return "EFFORT_TIME";
        }
        if (slope) {
            return "SLOPE";
        }
        if (speed || averageSpeed) {
            return "SPEED";
        }
        return "NONE";
    }

    function getActivityDurationMilliseconds(timerTime as Number?, elapsedTime as Number?) as Number? {
        if (timerTime != null && timerTime > 0) {
            return timerTime;
        }
        if (elapsedTime != null && elapsedTime > 0) {
            return elapsedTime;
        }
        if (timerTime != null) {
            return timerTime;
        }
        return elapsedTime;
    }

    function resolveAverageSpeed(averageSpeed as Float?, elapsedDistance as Float?, timerTime as Number?, elapsedTime as Number?) as Float? {
        if (averageSpeed != null && averageSpeed > 0.0) {
            return averageSpeed;
        }

        var duration = getActivityDurationMilliseconds(timerTime, elapsedTime);
        if (duration == null || duration <= 0) {
            return null;
        }

        if (elapsedDistance == null) {
            return averageSpeed;
        }

        return elapsedDistance / (duration / 1000.0);
    }

    function evaluate(slopePercent as Float?, currentSpeed as Float?, averageSpeed as Float?, elapsedTimeSeconds as Number?) as String {
        loadProfile();

        slopeEligible = slopePercent != null && slopePercent >= slopeThresholdPercent;
        speedEligible = currentSpeed != null && currentSpeed >= currentSpeedThreshold;
        averageSpeedEligible = averageSpeed != null && averageSpeed >= averageSpeedThreshold;

        effortTimeEligible = elapsedTimeSeconds != null
            && elapsedTimeSeconds >= sustainedEffortDurationSeconds
            && (slopeEligible || speedEligible || averageSpeedEligible);

        priorityContext = selectPriorityContext(effortTimeEligible, slopeEligible, speedEligible, averageSpeedEligible);
        capturedAt = System.getTimer();
        return priorityContext;
    }

    function updateFromActivity(slopePercent as Float?) as String {
        var info = Activity.getActivityInfo();
        var currentSpeed = null;
        var averageSpeed = null;
        var elapsedDistance = null;
        var timerTime = null;
        var elapsedTime = null;

        if (info != null) {
            currentSpeed = info.currentSpeed;
            averageSpeed = info.averageSpeed;
            elapsedDistance = info.elapsedDistance;
            timerTime = info.timerTime;
            elapsedTime = info.elapsedTime;
        }

        averageSpeed = resolveAverageSpeed(averageSpeed, elapsedDistance, timerTime, elapsedTime);
        var activityDuration = getActivityDurationMilliseconds(timerTime, elapsedTime);
        var elapsedSeconds = null;
        if (activityDuration instanceof Number) {
            elapsedSeconds = activityDuration / 1000;
        }

        return evaluate(slopePercent, currentSpeed, averageSpeed, elapsedSeconds);
    }

    function getCapturedAt() as Number {
        return capturedAt;
    }
}
