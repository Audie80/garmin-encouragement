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
function testWidgetRefreshInterval(logger as Test.Logger) as Boolean {
    if (!Widget.shouldRefresh(60000, 0, true)) {
        logger.error("Widget should refresh after 60 seconds");
        return false;
    }

    if (Widget.shouldRefresh(59999, 0, true)) {
        logger.error("Widget refreshed before 60 seconds");
        return false;
    }

    if (!Widget.shouldRefresh(0, 0, false)) {
        logger.error("Widget should select a first phrase");
        return false;
    }

    return true;
}
