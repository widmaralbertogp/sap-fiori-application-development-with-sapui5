sap.ui.define([
    "sap/ui/core/mvc/Controller", "sap/m/MessageToast", "org/saega/SAPUI5/model/Models"
], function (Controller, MessageToast, Models) {
    "use strict";

    return Controller.extend("org.saega.SAPUI5.controller.App", {
        onInit: function () {
            this.getView().setModel(Models.createRecipient());
        },

        onShowHello: function () {
            MessageToast.show("Hello World");
        }
    });
});
