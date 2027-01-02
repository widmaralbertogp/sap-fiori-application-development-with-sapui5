sap.ui.define([
    "sap/ui/core/mvc/Controller", "sap/m/MessageToast"
], function (Controller, MessageToast) {
    "use strict";

    return Controller.extend("org.saega.SAPUI5.controller.HelloPanel", {
        onShowHello: function () {
            var oBundle = this.getView().getModel("i18n").getResourceBundle();
            var sName = this.getView().getModel().getProperty("/recipient/name");
            MessageToast.show(oBundle.getText("helloMsg", [sName]));
        }
    });
});
