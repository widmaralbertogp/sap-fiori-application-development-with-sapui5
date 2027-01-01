sap.ui.define(["sap/ui/core/Component", "sap/ui/core/ComponentContainer"],
function (Component, ComponentContainer) {
    "use strict";

    Component.create({ name: "org.saega.SAPUI5", manifest: false }).then(function (oComponent) {
        new ComponentContainer({ component: oComponent }).placeAt("content");
    });
});
