sap.ui.define(["sap/ui/core/mvc/XMLView"], function (XMLView) {
    "use strict";

    XMLView.create({ viewName: "org.saega.SAPUI5.view.App" }).then(function (oView) {
        oView.placeAt("content");
    });
});
