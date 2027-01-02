sap.ui.define([
    "sap/ui/core/UIComponent",
    "org/saega/SAPUI5/model/Models"
], function (UIComponent, Models) {
    "use strict";

    return UIComponent.extend("org.saega.SAPUI5.Component", {
        metadata: {
            interfaces: ["sap.ui.core.IAsyncContentCreation"],
            manifest: "json"
        },

        init: function () {
            UIComponent.prototype.init.apply(this, arguments);
            this.setModel(Models.createRecipient());
        }
    });
});
