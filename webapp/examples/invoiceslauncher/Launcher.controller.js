sap.ui.define(["sap/ui/core/mvc/Controller", "sap/m/Button"], function (Controller, Button) {
    "use strict";

    // [folder, button text, files used in the step]
    var STEPS = [
        ["01", "1 - Hello World (HTML)", "index.html"],
        ["02", "2 - Start SAPUI5", "index.html, index.js"],
        ["03", "3 - Text Control", "index.html, index.js"],
        ["04", "4 - View", "index.js, view/App.view.xml"],
        ["05", "5 - Controller with Alert", "view, controller/App.controller.js"],
        ["06", "6 - Message Toast", "view, controller"],
        ["07", "7 - JSON Model", "view, controller (model and data binding)"],
        ["08", "8 - Model File", "view, controller, model/Models.js"],
        ["09", "9 - Translations (i18n)", "view, controller, model, i18n/i18n.properties"]
    ];

    return Controller.extend("hub.examples.invoiceslauncher.Launcher", {
        onInit: function () {
            STEPS.forEach(function (aStep) {
                var oButton = new Button({
                    text: aStep[1],
                    press: this._showStep.bind(this, aStep)
                }).addStyleClass("sapUiTinyMargin");
                this.byId("steps").addItem(oButton);
            }, this);
        },

        onAfterRendering: function () {
            if (!this._bStarted) {
                this._bStarted = true;
                this._showStep(STEPS[0]);
            }
        },

        _showStep: function (aStep) {
            this.byId("files").setText("Files: " + aStep[2]);
            window.frames.stepFrame.location.replace(
                "examples/invoices/steps/" + aStep[0] + "/index.html");
        }
    });
});
