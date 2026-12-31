// @ts-nocheck
sap.ui.define([
    "sap/ui/core/mvc/Controller",
    "sap/m/MessageToast",
    "hub/examples/invoices/model/Models",
    "sap/ui/model/resource/ResourceModel"
],
    /**
     * @param {typeof sap.ui.core.mvc.Controller} Controller
     * @param {typeof sap.m.MessageToast} MessageToast
     * @param {typeof sap.ui.model.resource.ResourceModel} ResourceModel
     */
    function (Controller, MessageToast, Models, ResourceModel) {
        "use strict";

        return Controller.extend("hub.examples.invoices.controller.App", {
            
            onInit: function () {
                alert("Hello World!");
                
                var button = this.getView().byId("helloButton");
                button.setText("Hello World!");

                // set data model on the view
                this.getView().setModel(Models.createRecipient());

                //set i18n model on the view
                var i18nModel = new ResourceModel({ bundleName : "hub.examples.invoices.i18n.i18n"});
                this.getView().setModel(i18nModel, "i18n");
            },

            onShowHello: function () {                
                //read text from i18n model
                var oBundle = this.getView().getModel("i18n").getResourceBundle();
                //read property from data model
                var sRecipient = this.getView().getModel().getProperty("/recipient/name");
                var sMsg = oBundle.getText("helloMsg", [sRecipient]);
                MessageToast.show(sMsg);
                 MessageToast.show("Hello World");
            }
        });
    });