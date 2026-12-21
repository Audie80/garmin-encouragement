import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

(:test)
function testConfiguredCatalogLanguage(logger as Test.Logger) as Boolean {
    var french = Widget.getCatalogLanguage(System.LANGUAGE_FRE);
    if (french == null || !french.equals("fr")) {
        logger.error("French system language was not mapped to the French catalog");
        return false;
    }

    var english = Widget.getCatalogLanguage(System.LANGUAGE_ENG);
    if (english == null || !english.equals("en")) {
        logger.error("English system language was not mapped to the English catalog");
        return false;
    }

    var fallbackLanguage = Widget.getCatalogLanguage(System.LANGUAGE_DEU);
    if (fallbackLanguage == null || !fallbackLanguage.equals("en")) {
        logger.error("Unsupported system language did not fall back to the English catalog");
        return false;
    }

    var fallbackPhrase = EncouragementCatalog.selectPhrase(fallbackLanguage, "EFFORT_TIME", null, 48);
    if (fallbackPhrase == null || !(fallbackPhrase["language"] as String).equals("en")) {
        logger.error("Unsupported system language did not select an English phrase");
        return false;
    }

    return true;
}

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

(:test)
function testInitialPhraseSelectionIsNotFixed(logger as Test.Logger) as Boolean {
    var firstPhraseId = null;
    var foundDifferentPhrase = false;

    for (var i = 0; i < 20; i++) {
        var selected = EncouragementCatalog.selectPhrase("en", "SPEED", null, 48);
        if (selected == null) {
            logger.error("No English SPEED phrase was selected");
            return false;
        }

        var phraseId = selected["phraseId"] as String;
        if (firstPhraseId == null) {
            firstPhraseId = phraseId;
        } else if (!phraseId.equals(firstPhraseId)) {
            foundDifferentPhrase = true;
        }
    }

    if (!foundDifferentPhrase) {
        logger.error("Initial phrase selection always returned the same SPEED phrase");
        return false;
    }

    return true;
}
