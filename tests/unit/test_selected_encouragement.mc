import Toybox.Lang;
import Toybox.Test;

(:test)
function testAcceptedSelectedEncouragement(logger as Test.Logger) as Boolean {
    var phrase = {
        "phraseId" => "en-effort-time-001",
        "text" => "Keep your steady rhythm.",
        "language" => "en",
        "context" => "EFFORT_TIME"
    };

    var selected = EncouragementValidator.validate(phrase, "en", "EFFORT_TIME", 48);
    if (selected == null) {
        logger.error("Valid selected phrase was rejected");
        return false;
    }

    if (!((selected["validationResult"] as String).equals("ACCEPTED"))) {
        logger.error("Valid phrase did not return ACCEPTED");
        return false;
    }

    return true;
}

(:test)
function testRejectedSelectedEncouragement(logger as Test.Logger) as Boolean {
    var empty = {
        "phraseId" => "empty",
        "text" => "",
        "language" => "en",
        "context" => "EFFORT_TIME"
    };
    if (!(((EncouragementValidator.validate(empty, "en", "EFFORT_TIME", 48)["validationResult"] as String).equals("EMPTY")))) {
        logger.error("Empty phrase was not rejected");
        return false;
    }

    var tooLong = {
        "phraseId" => "too-long",
        "text" => "This encouragement phrase is deliberately much longer than the supported display limit.",
        "language" => "en",
        "context" => "EFFORT_TIME"
    };
    if (!(((EncouragementValidator.validate(tooLong, "en", "EFFORT_TIME", 48)["validationResult"] as String).equals("TOO_LONG")))) {
        logger.error("Over-limit phrase was not rejected");
        return false;
    }

    var wrongLanguage = {
        "phraseId" => "wrong-language",
        "text" => "Gardez votre rythme.",
        "language" => "fr",
        "context" => "EFFORT_TIME"
    };
    if (!(((EncouragementValidator.validate(wrongLanguage, "en", "EFFORT_TIME", 48)["validationResult"] as String).equals("WRONG_LANGUAGE")))) {
        logger.error("Wrong-language phrase was not rejected");
        return false;
    }

    var wrongContext = {
        "phraseId" => "wrong-context",
        "text" => "Keep climbing.",
        "language" => "en",
        "context" => "SLOPE"
    };
    if (!(((EncouragementValidator.validate(wrongContext, "en", "EFFORT_TIME", 48)["validationResult"] as String).equals("WRONG_CONTEXT")))) {
        logger.error("Wrong-context phrase was not rejected");
        return false;
    }

    var shaming = {
        "phraseId" => "shaming",
        "text" => "Do not be weak.",
        "language" => "en",
        "context" => "EFFORT_TIME"
    };
    if (!(((EncouragementValidator.validate(shaming, "en", "EFFORT_TIME", 48)["validationResult"] as String).equals("SHAME")))) {
        logger.error("Shaming phrase was not rejected");
        return false;
    }

    return true;
}
