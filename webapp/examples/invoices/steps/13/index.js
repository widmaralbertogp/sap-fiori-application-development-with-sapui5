sap.ui.define(["sap/ui/core/ComponentContainer"], function (ComponentContainer) {
    "use strict";

    new ComponentContainer({
        name: "org.saega.SAPUI5",
        settings: { id: "SAPUI5" },
        async: true
    }).placeAt("content");
});
