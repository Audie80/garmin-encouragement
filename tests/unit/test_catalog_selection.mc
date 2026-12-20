import Toybox.Lang;
import Toybox.Test;

(:test)
function testCatalogSelectionAndPriority(logger as Test.Logger) as Boolean {
    var context = EffortContext.selectPriorityContext(true, false, false, false);
    if (!context.equals("EFFORT_TIME")) {
        logger.error("Effort-time context does not have priority");
        return false;
    }

    var selected = EncouragementCatalog.selectPhrase("en", "EFFORT_TIME", null, 48);
    if (selected == null) {
        logger.error("English effort-time catalog entry is unavailable");
        return false;
    }

    if (!(selected["language"] as String).equals("en") || !(selected["context"] as String).equals("EFFORT_TIME")) {
        logger.error("Catalog selection did not match language and context");
        return false;
    }

    var previousId = selected["phraseId"];
    var refreshed = EncouragementCatalog.selectPhrase("en", "EFFORT_TIME", previousId, 48);
    if (refreshed == null) {
        logger.error("Non-repeating refresh returned no entry");
        return false;
    }

    if ((refreshed["phraseId"] as String).equals(previousId)) {
        logger.error("Catalog repeated the immediately preceding phrase");
        return false;
    }

    var wrongLanguage = EncouragementCatalog.selectPhrase("de", "EFFORT_TIME", null, 48);
    if (wrongLanguage != null) {
        logger.error("Catalog fell back to an unsupported language");
        return false;
    }

    return true;
}
