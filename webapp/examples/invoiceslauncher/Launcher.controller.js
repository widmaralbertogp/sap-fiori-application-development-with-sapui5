sap.ui.define(["sap/ui/core/mvc/Controller", "sap/m/Button", "sap/m/StandardListItem",
    "sap/m/Panel", "sap/m/FlexBox"],
function (Controller, Button, StandardListItem, Panel, FlexBox) {
    "use strict";

    // [folder, button text, files in working order]
    var STEPS = [
        ["01", "Hello World", ["index.html"]],
        ["02", "Bootstrapping", ["index.html", "index.js"]],
        ["03", "SAPUI5 Controls", ["index.html", "index.js"]],
        ["04", "XML Views", ["view/App.view.xml", "index.js", "index.html"]],
        ["05", "View Controllers", ["view/App.view.xml", "controller/App.controller.js", "index.js", "index.html"]],
        ["06", "Modules", ["controller/App.controller.js", "view/App.view.xml", "index.js", "index.html"]],
        ["07", "JSON Model", ["controller/App.controller.js", "view/App.view.xml", "index.js", "index.html"]],
        ["08", "Organizing Models", ["model/Models.js", "controller/App.controller.js", "view/App.view.xml", "index.js", "index.html"]],
        ["09", "Internationalization (i18n)", ["i18n/i18n.properties", "view/App.view.xml", "controller/App.controller.js", "model/Models.js", "index.js", "index.html"]],
        ["10", "Component Configuration", ["Component.js", "index.js", "controller/App.controller.js", "view/App.view.xml", "model/Models.js", "i18n/i18n.properties", "index.html"]],
        ["11", "Metadata", ["Component.js", "index.js", "controller/App.controller.js", "view/App.view.xml", "model/Models.js", "i18n/i18n.properties", "index.html"]],
        ["12", "Component Container", ["index.js", "Component.js", "controller/App.controller.js", "view/App.view.xml", "model/Models.js", "i18n/i18n.properties", "index.html"]],
        ["13", "Manifest", ["manifest.json", "Component.js", "index.js", "controller/App.controller.js", "view/App.view.xml", "model/Models.js", "i18n/i18n.properties", "index.html"]],
        ["14", "Component Support", ["index.html", "manifest.json", "Component.js", "controller/App.controller.js", "view/App.view.xml", "model/Models.js", "i18n/i18n.properties"]],
        ["15", "Pages", ["view/App.view.xml", "i18n/i18n.properties", "controller/App.controller.js", "Component.js", "model/Models.js", "manifest.json", "index.html"]],
        ["16", "Panels", ["view/App.view.xml", "i18n/i18n.properties", "controller/App.controller.js", "Component.js", "model/Models.js", "manifest.json", "index.html"]],
        ["17", "Shell Control", ["view/App.view.xml", "i18n/i18n.properties", "controller/App.controller.js", "Component.js", "model/Models.js", "manifest.json", "index.html"]],
        ["18", "Margins and Paddings", ["view/App.view.xml", "controller/App.controller.js", "i18n/i18n.properties", "Component.js", "model/Models.js", "manifest.json", "index.html"]],
        ["19", "Custom CSS", ["css/style.css", "manifest.json", "view/App.view.xml", "controller/App.controller.js", "i18n/i18n.properties", "Component.js", "model/Models.js", "index.html"]],
        ["20", "Themes", ["index.html", "css/style.css", "manifest.json", "view/App.view.xml", "controller/App.controller.js", "i18n/i18n.properties", "Component.js", "model/Models.js"]],
        ["21", "Nested Views", ["view/HelloPanel.view.xml", "controller/HelloPanel.controller.js", "view/App.view.xml", "controller/App.controller.js", "css/style.css", "manifest.json", "i18n/i18n.properties", "Component.js", "model/Models.js", "index.html"]]
    ];
    // [chapter title, first step index, end step index]
    var CHAPTERS = [
        ["Chapter 5 - SAPUI5 Project Structure", 0, 14],
        ["Chapter 6 - Application Look", 14, 20],
        ["Chapter 7 - User Interface Objects", 20, 21]
    ];
    var ROOT = "examples/invoices/steps/";

    function read(sPath) {
        return fetch(ROOT + sPath, { cache: "no-store" }).then(function (oResponse) {
            return oResponse.ok ? oResponse.text() : null;
        });
    }

    return Controller.extend("hub.examples.invoiceslauncher.Launcher", {
        onInit: function () {
            CHAPTERS.forEach(function (aChapter) {
                var oBox = new FlexBox({ wrap: "Wrap" });
                STEPS.slice(aChapter[1], aChapter[2]).forEach(function (aStep) {
                    oBox.addItem(new Button({
                        text: aStep[1],
                        press: this._showStep.bind(this, aStep)
                    }).addStyleClass("sapUiTinyMargin"));
                }, this);
                this.byId("steps").addItem(new Panel({
                    headerText: aChapter[0], expandable: true, expanded: true, content: [oBox]
                }));
            }, this);
        },

        onAfterRendering: function () {
            if (!this._bStarted) {
                this._bStarted = true;
                this._showStep(STEPS[this._iStart || 0]);
            }
        },

        openStep: function (sFolder) {
            this._iStart = Number(sFolder) - 1;
            this.byId("steps").setVisible(false);
            if (this._bStarted) {
                this._showStep(STEPS[this._iStart]);
            }
        },

        onReload: function () {
            window.frames.stepFrame.location.replace(this._url());
        },

        onSize: function (sWidth) {
            window.frames.stepFrame.frameElement.style.width = sWidth;
        },

        onOpen: function () {
            window.open(this._url(), "_blank");
        },

        onFile: function (oEvent) {
            this._showFile(oEvent.getParameter("listItem").getTitle());
        },

        _url: function () {
            return ROOT + this._aStep[0] + "/index.html?sap-ui-theme=" +
                this.byId("theme").getSelectedKey();
        },

        _showStep: function (aStep) {
            var oList = this.byId("files");
            var iStep = STEPS.indexOf(aStep);
            this._aStep = aStep;
            if (aStep[1] === "Themes") {
                this.byId("theme").setSelectedKey("sap_fiori_3");
            }
            oList.destroyItems();
            aStep[2].forEach(function (sFile, i) {
                var oItem = new StandardListItem({ title: sFile, type: "Active" });
                var pPrevious = iStep ? read(STEPS[iStep - 1][0] + "/" + sFile) : Promise.resolve(null);
                Promise.all([read(aStep[0] + "/" + sFile), pPrevious]).then(function (aText) {
                    if (!oItem.bIsDestroyed) {
                        oItem.setInfo(aText[1] === null ? "New" : aText[0] === aText[1] ? "Same" : "Changed");
                    }
                });
                oList.addItem(oItem);
                if (!i) {
                    oList.setSelectedItem(oItem);
                }
            });
            this._showFile(aStep[2][0]);
            this.onReload();
        },

        _showFile: function (sFile) {
            var sPath = this._aStep[0] + "/" + sFile;
            this._sPath = sPath;
            read(sPath).then(function (sText) {
                if (this._sPath === sPath) {
                    document.getElementById(this.createId("code")).textContent =
                        sText === null ? "File not found." : sText;
                }
            }.bind(this));
        }
    });
});
