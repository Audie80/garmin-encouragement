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
function testWidgetPhraseDisplayAndCooldown(logger as Test.Logger) as Boolean {
    if (Widget.shouldHidePhrase(9999, 0)) {
        logger.error("Widget hid the phrase before 10 seconds");
        return false;
    }

    if (!Widget.shouldHidePhrase(10000, 0)) {
        logger.error("Widget did not hide the phrase after 10 seconds");
        return false;
    }

    if (Widget.canShowNextPhrase(74999, 15000)) {
        logger.error("Widget showed a phrase before 60 seconds after hiding");
        return false;
    }

    if (!Widget.canShowNextPhrase(75000, 15000)) {
        logger.error("Widget did not restart the cooldown when the phrase was hidden");
        return false;
    }

    if (!Widget.canShowNextPhrase(0, null)) {
        logger.error("Widget should show the first eligible phrase immediately");
        return false;
    }

    return true;
}
