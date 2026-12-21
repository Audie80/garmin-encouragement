import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

module Widget {
    function shouldRefresh(now as Number, lastRefreshAt as Number, hasPhrase as Boolean) as Boolean {
        if (!hasPhrase) {
            return true;
        }
        return now - lastRefreshAt >= 60000;
    }
}

class EncouragementView extends WatchUi.View {
    private var _phrase as String?;
    private var _previousPhraseId as String?;
    private var _lastRefreshAt as Number = 0;
    private var _useSimulatedActivity as Boolean = false;

    public function initialize() {
        View.initialize();
    }

    public function setSimulatedActivity(enabled as Boolean) as Void {
        _useSimulatedActivity = enabled;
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

    private function drawActivityDiagnostics(dc as Dc) as Void {
        var currentSpeedText = "--";
        var averageSpeedText = "--";
        var elapsedTimeText = "--";

        if (_useSimulatedActivity) {
            currentSpeedText = "8.0";
            averageSpeedText = "8.0";
            elapsedTimeText = "10";
        } else {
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
        }

        var modeText = "";
        if (_useSimulatedActivity) {
            modeText = "  TEST";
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
            "Time " + elapsedTimeText + "s  Context " + EffortContext.priorityContext + modeText,
            Graphics.TEXT_JUSTIFY_LEFT
        );
    }

    private function refreshEncouragement() as Void {
        var context = "NONE";
        if (_useSimulatedActivity) {
            context = EffortContext.evaluate(null, 8.0, 8.0, 10);
        } else {
            context = EffortContext.updateFromActivity(null);
        }
        if (context.equals("NONE")) {
            _phrase = null;
            return;
        }

        var now = System.getTimer();
        if (!Widget.shouldRefresh(now, _lastRefreshAt, _phrase != null)) {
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
        _lastRefreshAt = now;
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
