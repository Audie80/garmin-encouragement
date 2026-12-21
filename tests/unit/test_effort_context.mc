import Toybox.Activity;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testEffortContextPriority(logger as Test.Logger) as Boolean {
    var context = EffortContext.selectPriorityContext(true, true, true, true);
    if (!context.equals("EFFORT_TIME")) {
        logger.error("Effort-time priority is not first");
        return false;
    }

    context = EffortContext.selectPriorityContext(false, true, true, true);
    if (!context.equals("SLOPE")) {
        logger.error("Slope priority is not second");
        return false;
    }

    context = EffortContext.selectPriorityContext(false, false, true, false);
    if (!context.equals("SPEED")) {
        logger.error("Speed priority is not third");
        return false;
    }

    context = EffortContext.selectPriorityContext(false, false, false, true);
    if (!context.equals("SPEED")) {
        logger.error("Average-speed priority is not mapped to SPEED");
        return false;
    }

    return true;
}

(:test)
function testEffortContextBikeComputerSignals(logger as Test.Logger) as Boolean {
    EffortContext.profileName = "standard";
    EffortContext.loadProfile();

    var context = EffortContext.evaluate(6.0, 7.0, 7.0, 60);
    if (!context.equals("EFFORT_TIME") || !EffortContext.effortTimeEligible) {
        logger.error("Standard bike-computer effort did not become eligible");
        return false;
    }

    EffortContext.profileName = "high";
    EffortContext.loadProfile();
    context = EffortContext.evaluate(8.0, 9.0, 9.0, 30);
    if (context.equals("NONE")) {
        logger.error("High profile did not evaluate eligible data");
        return false;
    }

    return true;
}

(:test)
function testActivityDurationAndAverageSpeedFallbacks(logger as Test.Logger) as Boolean {
    var duration = EffortContext.getActivityDurationMilliseconds(120000, 180000);
    if (duration != 120000) {
        logger.error("Activity duration did not prefer the active timer");
        return false;
    }

    duration = EffortContext.getActivityDurationMilliseconds(0, 180000);
    if (duration != 180000) {
        logger.error("Activity duration did not fall back to elapsed time");
        return false;
    }

    var averageSpeed = EffortContext.resolveAverageSpeed(8.5, 720.0, 120000, 180000);
    if (averageSpeed != 8.5) {
        logger.error("Available SDK average speed was not preserved");
        return false;
    }

    averageSpeed = EffortContext.resolveAverageSpeed(null, 720.0, 120000, null);
    if (averageSpeed == null || averageSpeed != 6.0) {
        logger.error("Average speed was not derived from distance and active timer");
        return false;
    }

    averageSpeed = EffortContext.resolveAverageSpeed(null, null, null, null);
    if (averageSpeed != null) {
        logger.error("Average speed was invented without distance or time data");
        return false;
    }

    averageSpeed = EffortContext.resolveAverageSpeed(0.0, null, 0, 0);
    if (averageSpeed != null) {
        logger.error("Zero average speed without an active duration was treated as available");
        return false;
    }

    return true;
}

(:test)
function testActivityTimerStateLabels(logger as Test.Logger) as Boolean {
    if (!Widget.getActivityTimerStateText(Activity.TIMER_STATE_ON).equals("ON")) {
        logger.error("Running activity timer was not identified");
        return false;
    }
    if (!Widget.getActivityTimerStateText(Activity.TIMER_STATE_OFF).equals("OFF")) {
        logger.error("Inactive activity timer was not identified");
        return false;
    }
    return true;
}

(:test)
function testWidgetPhraseDisplayAndCooldown(logger as Test.Logger) as Boolean {
    if (!Widget.getPhraseAction(0, true, null, null).equals("SHOW")) {
        logger.error("Widget should show the first eligible phrase immediately");
        return false;
    }

    if (!Widget.getPhraseAction(9999, true, 0, null).equals("KEEP")) {
        logger.error("Widget hid the phrase before 10 seconds");
        return false;
    }

    if (!Widget.getPhraseAction(10000, true, 0, null).equals("HIDE")) {
        logger.error("Widget did not hide the phrase after 10 seconds");
        return false;
    }

    if (!Widget.getPhraseAction(10000, true, null, 10000).equals("WAIT")) {
        logger.error("Widget did not start its cooldown when hiding the phrase");
        return false;
    }

    if (!Widget.getPhraseAction(69999, true, null, 10000).equals("WAIT")) {
        logger.error("Widget showed a phrase before 60 seconds after hiding");
        return false;
    }

    if (!Widget.getPhraseAction(70000, true, null, 10000).equals("SHOW")) {
        logger.error("Widget did not show a new phrase after the post-hide cooldown");
        return false;
    }

    if (!Widget.getPhraseAction(10000, false, 0, null).equals("RESET")) {
        logger.error("Widget did not reset the phrase schedule when effort ended");
        return false;
    }

    return true;
}
