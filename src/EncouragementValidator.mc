import Toybox.Lang;
import Toybox.System;

module EncouragementValidator {
    function validate(phrase as Dictionary<String, Object>, language as String, effortContext as String, displayLimit as Number) as Dictionary<String, Object>? {
        var phraseId = phrase["phraseId"];
        var text = phrase["text"];
        var phraseLanguage = phrase["language"];
        var phraseContext = phrase["context"];

        if (!(phraseId instanceof String) || phraseId.length() == 0) {
            return buildRejected("INVALID", language, effortContext, null);
        }

        if (!(text instanceof String) || text.length() == 0) {
            return buildRejected("EMPTY", language, effortContext, phraseId);
        }

        if (text.length() > displayLimit) {
            return buildRejected("TOO_LONG", language, effortContext, phraseId);
        }

        if (!(phraseLanguage instanceof String) || !phraseLanguage.equals(language)) {
            return buildRejected("WRONG_LANGUAGE", language, effortContext, phraseId);
        }

        if (!(phraseContext instanceof String) || !phraseContext.equals(effortContext)) {
            return buildRejected("WRONG_CONTEXT", language, effortContext, phraseId);
        }

        var unsupportedClaim = containsUnsupportedClaim(text);
        if (unsupportedClaim) {
            return buildRejected("UNSUPPORTED_CLAIM", language, effortContext, phraseId);
        }

        if (containsShaming(text)) {
            return buildRejected("SHAME", language, effortContext, phraseId);
        }

        return {
            "phraseId" => phraseId,
            "text" => text,
            "language" => phraseLanguage,
            "context" => phraseContext,
            "validationResult" => "ACCEPTED",
            "selectedAt" => System.getTimer()
        };
    }

    function buildRejected(result as String, language as String, effortContext as String, phraseId as String?) as Dictionary<String, Object> {
        return {
            "phraseId" => phraseId,
            "text" => null,
            "language" => language,
            "context" => effortContext,
            "validationResult" => result,
            "selectedAt" => System.getTimer()
        };
    }

    function containsUnsupportedClaim(text as String) as Boolean {
        var lower = text.toLower();
        var claims = ["guarantees", "medical", "burns fat", "improves health"];
        for (var i = 0; i < claims.size(); i++) {
            if (lower.find(claims[i]) != null) {
                return true;
            }
        }
        return false;
    }

    function containsShaming(text as String) as Boolean {
        var lower = text.toLower();
        var shaming = ["slow", "weak", "lazy", "failure", "pathetic"];
        for (var i = 0; i < shaming.size(); i++) {
            if (lower.find(shaming[i]) != null) {
                return true;
            }
        }
        return false;
    }
}
