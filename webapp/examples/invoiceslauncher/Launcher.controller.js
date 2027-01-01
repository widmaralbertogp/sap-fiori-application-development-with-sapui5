sap.ui.define(["sap/ui/core/mvc/Controller", "sap/m/Button"], function (Controller, Button) {
    "use strict";

    // [folder, button text, files used in the step]
    var STEPS = [
        ["01", "Hello World", "index.html"],
        ["02", "SAPUI5 Bootstrap", "index.html, index.js"],
        ["03", "Controls", "index.html, index.js"],
        ["04", "XML Views", "index.js, view/App.view.xml"],
        ["05", "Controllers", "view, controller/App.controller.js"],
        ["06", "Modules", "view, controller"],
        ["07", "JSON Model", "view, controller (model and data binding)"],
        ["08", "Model File", "view, controller, model/Models.js"],
        ["09", "Translation (i18n)", "view, controller, model, i18n/i18n.properties"],
        ["10", "Components", "Component.js, index.js"],
        ["11", "Metadata", "Component.js (rootView)"],
        ["12", "Component Container", "index.js, Component.js"],
        ["13", "Manifest", "manifest.json, Component.js"],
        ["14", "Component Support", "index.html, manifest.json"],
        ["15", "Shell and Pages", "view/App.view.xml"],
        ["16", "Panels", "view/App.view.xml"],
        ["17", "Margins", "view (responsive margins)"],
        ["18", "Custom CSS", "css/style.css, manifest.json"],
        ["19", "Nested Views", "view/HelloPanel.view.xml, controller/HelloPanel.controller.js"]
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

        onReload: function () {
            this._showStep(this._aStep);
        },

        onSize: function (sWidth) {
            window.frames.stepFrame.frameElement.style.width = sWidth;
        },

        _showStep: function (aStep) {
            this._aStep = aStep;
            this.byId("files").setText("Files: " + aStep[2]);
            window.frames.stepFrame.location.replace(
                "examples/invoices/steps/" + aStep[0] + "/index.html?sap-ui-theme=" + this.byId("theme").getSelectedKey());
        }
    });
});
