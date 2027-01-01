sap.ui.define([
    "sap/ui/core/UIComponent",
    "org/saega/SAPUI5/model/Models", "sap/ui/model/resource/ResourceModel", "sap/ui/core/mvc/XMLView"
], function (UIComponent, Models, ResourceModel, XMLView) {
    "use strict";

    return UIComponent.extend("org.saega.SAPUI5.Component", {
        metadata: {
            interfaces: ["sap.ui.core.IAsyncContentCreation"]
        },

        init: function () {
            UIComponent.prototype.init.apply(this, arguments);
            this.setModel(Models.createRecipient());
            var oI18n = new ResourceModel({ bundleName: "org.saega.SAPUI5.i18n.i18n" });
            this.setModel(oI18n, "i18n");
        },

        createContent: function () {
            return XMLView.create({ viewName: "org.saega.SAPUI5.view.App" });
        }
    });
});
