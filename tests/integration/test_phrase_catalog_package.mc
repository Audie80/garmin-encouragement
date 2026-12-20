import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testPhraseCatalogPackage(logger as Test.Logger) as Boolean {
    var catalog = Application.loadResource($.Rez.JsonData.PhraseCatalog);

    if (catalog == null) {
        logger.error("Phrase catalog resource is missing");
        return false;
    }

    if (!(catalog instanceof Dictionary)) {
        logger.error("Phrase catalog is not a dictionary");
        return false;
    }

    if (catalog["catalogVersion"] != 1) {
        logger.error("Phrase catalog version is incompatible");
        return false;
    }

    var phrases = catalog["phrases"];
    if (!(phrases instanceof Array) || phrases.size() != 300) {
        logger.error("Phrase catalog does not contain 300 entries");
        return false;
    }

    return true;
}
