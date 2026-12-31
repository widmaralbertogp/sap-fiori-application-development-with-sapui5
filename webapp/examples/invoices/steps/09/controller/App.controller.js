sap.ui.define([
    "sap/ui/core/mvc/Controller", "sap/m/MessageToast", "org/saega/SAPUI5/model/Models", "sap/ui/model/resource/ResourceModel"
], function (Controller, MessageToast, Models, ResourceModel) {
    "use strict";

    return Controller.extend("org.saega.SAPUI5.controller.App", {
        onInit: function () {
            this.getView().setModel(Models.createRecipient());

            var oI18n = new ResourceModel({ bundleName: "org.saega.SAPUI5.i18n.i18n" });
            this.getView().setModel(oI18n, "i18n");
        },

        onShowHello: function () {
            var oBundle = this.getView().getModel("i18n").getResourceBundle();
            var sName = this.getView().getModel().getProperty("/recipient/name");
            MessageToast.show(oBundle.getText("helloMsg", [sName]));
        }
    });
});
