import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

module Widget {
    const PHRASE_DISPLAY_DURATION_MS = 10000;
    const PHRASE_COOLDOWN_MS = 60000;

    function shouldHidePhrase(now as Number, phraseShownAt as Number) as Boolean {
        return now - phraseShownAt >= PHRASE_DISPLAY_DURATION_MS;
    }

    function canShowNextPhrase(now as Number, previousPhraseHiddenAt as Number?) as Boolean {
        if (previousPhraseHiddenAt == null) {
            return true;
        }
        return now - previousPhraseHiddenAt >= PHRASE_COOLDOWN_MS;
    }

    function getPhraseAction(now as Number, effortEligible as Boolean, phraseShownAt as Number?, previousPhraseHiddenAt as Number?) as String {
        if (!effortEligible) {
            return "RESET";
        }
        if (phraseShownAt != null) {
            if (shouldHidePhrase(now, phraseShownAt)) {
                return "HIDE";
            }
            return "KEEP";
        }
        if (!canShowNextPhrase(now, previousPhraseHiddenAt)) {
            return "WAIT";
        }
        return "SHOW";
    }

    function getCatalogLanguage(systemLanguage) as String? {
        if (systemLanguage == System.LANGUAGE_FRE) {
            return "fr";
        }
        if (systemLanguage == System.LANGUAGE_ENG) {
            return "en";
        }
        return "en";
    }
}

class EncouragementView extends WatchUi.View {
    private var _phrase as String?;
    private var _previousPhraseId as String?;
    private var _phraseShownAt as Number? = null;
    private var _previousPhraseHiddenAt as Number? = null;
    private var _phraseTimer as Timer.Timer;

    public function initialize() {
        View.initialize();
        _phraseTimer = new Timer.Timer();
    }

    public function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        refreshEncouragement();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());

        if (_phrase != null) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
            dc.drawText(
                dc.getWidth() / 2,
                dc.getHeight() / 2,
                Graphics.FONT_SMALL,
                _phrase,
                Graphics.TEXT_JUSTIFY_CENTER
            );
        }

        drawActivityDiagnostics(dc);
    }

    public function onPhraseTimer() as Void {
        WatchUi.requestUpdate();
    }

    private function drawActivityDiagnostics(dc as Dc) as Void {
        var currentSpeedText = "--";
        var averageSpeedText = "--";
        var elapsedTimeText = "--";

        var info = Activity.getActivityInfo();
        if (info != null) {
            if (info.currentSpeed != null) {
                currentSpeedText = info.currentSpeed.toString();
            }
            if (info.averageSpeed != null) {
                averageSpeedText = info.averageSpeed.toString();
            }
            if (info.elapsedTime instanceof Number) {
                elapsedTimeText = (info.elapsedTime / 1000).toString();
            }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
        dc.drawText(
            4,
            dc.getHeight() - 24,
            Graphics.FONT_XTINY,
            "Now " + currentSpeedText + " m/s  Avg " + averageSpeedText + " m/s",
            Graphics.TEXT_JUSTIFY_LEFT
        );
        dc.drawText(
            4,
            dc.getHeight() - 12,
            Graphics.FONT_XTINY,
            "Time " + elapsedTimeText + "s  Context " + EffortContext.priorityContext,
            Graphics.TEXT_JUSTIFY_LEFT
        );
    }

    private function refreshEncouragement() as Void {
        var context = EffortContext.updateFromActivity(null);
        var now = System.getTimer();
        var action = Widget.getPhraseAction(
            now,
            !context.equals("NONE"),
            _phraseShownAt,
            _previousPhraseHiddenAt
        );

        if (action.equals("RESET")) {
            _phrase = null;
            _phraseShownAt = null;
            _previousPhraseHiddenAt = null;
            _phraseTimer.stop();
            return;
        }

        if (action.equals("HIDE")) {
            _phrase = null;
            _phraseShownAt = null;
            _previousPhraseHiddenAt = now;
            _phraseTimer.start(method(:onPhraseTimer), Widget.PHRASE_COOLDOWN_MS, false);
            return;
        }

        if (action.equals("KEEP") || action.equals("WAIT")) {
            return;
        }

        var language = getConfiguredLanguage();
        if (language == null) {
            _phrase = null;
            return;
        }

        var requestId = now.toString();
        EncouragementCatalog.createSelectionRequest(requestId, context, language, 48);

        var selected = EncouragementCatalog.selectPhrase(language, context, _previousPhraseId, 48);
        if (selected == null) {
            _phrase = null;
            return;
        }

        var validated = EncouragementValidator.validate(selected, language, context, 48);
        if (validated == null) {
            _phrase = null;
            return;
        }

        var validationResult = validated["validationResult"] as String;
        if (!validationResult.equals("ACCEPTED") || validated["text"] == null) {
            _phrase = null;
            return;
        }

        var text = validated["text"] as String;
        var phraseId = validated["phraseId"] as String;
        _phrase = text;
        _previousPhraseId = phraseId;
        _phraseShownAt = now;
        _phraseTimer.start(method(:onPhraseTimer), Widget.PHRASE_DISPLAY_DURATION_MS, false);
    }

    private function getConfiguredLanguage() as String? {
        return Widget.getCatalogLanguage(System.getDeviceSettings().systemLanguage);
    }
}
