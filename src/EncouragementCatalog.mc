import Toybox.Application;
import Toybox.Lang;
import Toybox.System;

module EncouragementCatalog {
    var status = "UNLOADED";
    var catalog = null;

    function loadCatalog() as String {
        if (status.equals("READY")) {
            return status;
        }

        var loaded = Application.loadResource($.Rez.JsonData.PhraseCatalog);
        if (loaded == null) {
            status = "UNAVAILABLE";
            catalog = null;
            return status;
        }

        var data = loaded as Dictionary<String, Object>;
        var version = data["catalogVersion"];
        if (version == null || version != 1) {
            status = "INCOMPATIBLE";
            catalog = null;
            return status;
        }

        var phrases = data["phrases"];
        if (!(phrases instanceof Array) || phrases.size() == 0) {
            status = "UNAVAILABLE";
            catalog = null;
            return status;
        }

        catalog = data;
        status = "READY";
        return status;
    }

    function getStatus() as String {
        return status;
    }

    function getCatalog() as Dictionary<String, Object>? {
        return catalog as Dictionary<String, Object>?;
    }

    function createSelectionRequest(requestId as String, effortContext as String, language as String, displayLimit as Number) as Dictionary<String, Object> {
        return {
            "requestId" => requestId,
            "effortContext" => effortContext,
            "language" => language,
            "displayLimit" => displayLimit,
            "startedAt" => System.getTimer()
        };
    }

    function selectPhrase(language as String, effortContext as String, previousPhraseId as String?, displayLimit as Number) as Dictionary<String, Object>? {
        if (!loadCatalog().equals("READY")) {
            return null;
        }

        var data = catalog as Dictionary<String, Object>;
        var phrases = data["phrases"] as Array<Dictionary<String, Object>>;
        var matches = new [0] as Array<Dictionary<String, Object>>;

        for (var i = 0; i < phrases.size(); i++) {
            var phrase = phrases[i] as Dictionary<String, Object>;
            var phraseLanguage = phrase["language"] as String;
            var phraseContext = phrase["context"] as String;
            var text = phrase["text"] as String;

            if (!phraseLanguage.equals(language) || !phraseContext.equals(effortContext)) {
                continue;
            }

            if (text == null || text.length() == 0 || text.length() > displayLimit) {
                continue;
            }

            var phraseId = phrase["phraseId"] as String;
            if (previousPhraseId != null && phraseId.equals(previousPhraseId) && matches.size() == 0) {
                continue;
            }

            matches.add(phrase);
        }

        if (matches.size() == 0) {
            return null;
        }

        var first = matches[0] as Dictionary<String, Object>;
        if (previousPhraseId != null) {
            for (var j = 0; j < matches.size(); j++) {
                var candidate = matches[j] as Dictionary<String, Object>;
                var candidateId = candidate["phraseId"] as String;
                if (!candidateId.equals(previousPhraseId)) {
                    return candidate;
                }
            }
        }

        return first;
    }
}
