import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testOfflineHighEffortPhraseSelection(logger as Test.Logger) as Boolean {
    var catalogStatus = EncouragementCatalog.loadCatalog();
    if (!catalogStatus.equals("READY") || !EncouragementCatalog.getStatus().equals("READY")) {
        logger.error("Catalog loader state mismatch: load=" + catalogStatus + ", status=" + EncouragementCatalog.getStatus());
        return false;
    }

    var catalog = EncouragementCatalog.getCatalog();
    if (catalog == null) {
        logger.error("Catalog loader returned no catalog data");
        return false;
    }
    if (catalog == null) {
        logger.error("Offline phrase catalog is unavailable");
        return false;
    }

    var phrases = catalog["phrases"] as Array<Dictionary<String, Object>>;
    if (!(phrases instanceof Array)) {
        logger.error("Offline phrase catalog has no phrase array");
        return false;
    }

    if (phrases.size() < 151) {
        logger.error("French effort-time phrase section is missing");
        return false;
    }

    var selected = phrases[150] as Dictionary<String, Object>;
    var text = selected["text"] as String;
    if (text == null || text.length() == 0) {
        logger.error("Offline selected phrase is empty");
        return false;
    }

    if (text.length() > 48) {
        logger.error("Offline selected phrase exceeds the display limit");
        return false;
    }

    return true;
}

(:test)
function testPhraseLifecycleWithPackagedCatalog(logger as Test.Logger) as Boolean {
    var context = EffortContext.evaluate(null, 8.0, 8.0, 10);
    if (!context.equals("SPEED")) {
        logger.error("Simulated high speed did not produce the SPEED context");
        return false;
    }

    var initialAction = Widget.getPhraseAction(1000, true, null, null);
    if (!initialAction.equals("SHOW")) {
        logger.error("First eligible phrase was not immediately due");
        return false;
    }

    EncouragementCatalog.createSelectionRequest("integration-cycle", context, "en", 48);
    var selected = EncouragementCatalog.selectPhrase("en", context, null, 48);
    if (selected == null) {
        logger.error("No packaged phrase was selected for the simulated effort");
        return false;
    }

    var validated = EncouragementValidator.validate(selected, "en", context, 48);
    if (validated == null || !(validated["validationResult"] as String).equals("ACCEPTED")) {
        logger.error("Packaged phrase was not accepted for display");
        return false;
    }

    if (!Widget.getPhraseAction(10999, true, 1000, null).equals("KEEP")) {
        logger.error("Accepted phrase did not remain visible during its 10-second period");
        return false;
    }

    if (!Widget.getPhraseAction(11000, true, 1000, null).equals("HIDE")) {
        logger.error("Accepted phrase did not expire after 10 seconds");
        return false;
    }

    if (!Widget.getPhraseAction(70999, true, null, 11000).equals("WAIT")) {
        logger.error("Next phrase was due before the post-hide cooldown elapsed");
        return false;
    }

    if (!Widget.getPhraseAction(71000, true, null, 11000).equals("SHOW")) {
        logger.error("Next phrase was not due after the post-hide cooldown elapsed");
        return false;
    }

    return true;
}
