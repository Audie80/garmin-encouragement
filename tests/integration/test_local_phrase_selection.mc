import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testOfflineHighEffortPhraseSelection(logger as Test.Logger) as Boolean {
    var catalog = Application.loadResource($.Rez.JsonData.PhraseCatalog) as Dictionary<String, Object>;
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
