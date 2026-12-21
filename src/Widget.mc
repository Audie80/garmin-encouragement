import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

module Widget {
    function shouldHidePhrase(now as Number, phraseShownAt as Number) as Boolean {
        return now - phraseShownAt >= 10000;
    }

    function canShowNextPhrase(now as Number, previousPhraseHiddenAt as Number?) as Boolean {
        if (previousPhraseHiddenAt == null) {
            return true;
        }
        return now - previousPhraseHiddenAt >= 60000;
    }
}

class EncouragementView extends WatchUi.View {
    private var _phrase as String?;
    private var _previousPhraseId as String?;
    private var _phraseShownAt as Number = 0;
    private var _previousPhraseHiddenAt as Number?;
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
        if (context.equals("NONE")) {
            _phrase = null;
            _phraseShownAt = 0;
            _previousPhraseHiddenAt = null;
            _phraseTimer.stop();
            return;
        }

        if (_phrase != null) {
            if (!Widget.shouldHidePhrase(now, _phraseShownAt)) {
                return;
            }

            _phrase = null;
            _phraseShownAt = 0;
            _previousPhraseHiddenAt = now;
            _phraseTimer.start(method(:onPhraseTimer), 60000, false);
            return;
        }

        if (!Widget.canShowNextPhrase(now, _previousPhraseHiddenAt)) {
            return;
        }

        var language = getConfiguredLanguage();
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
        _phraseTimer.start(method(:onPhraseTimer), 10000, false);
    }

    private function getConfiguredLanguage() as String {
        var settings = System.getDeviceSettings();
        var systemLanguage = settings.systemLanguage.toString().toLower();
        if (systemLanguage.find("fr") != null) {
            return "fr";
        }
        return "en";
    }
}
