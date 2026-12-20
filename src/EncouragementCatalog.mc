import Toybox.Application;
import Toybox.Lang;

module EncouragementCatalog {
    var status = "UNLOADED";
    var catalog = null;

    function loadCatalog() as String {
        if (status == "READY") {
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
}
