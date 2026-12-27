sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/core/mvc/XMLView"
], function (Controller, XMLView) {
	"use strict";

	return Controller.extend("hub.controller.App", {

		onInit: function () {
			// Number the buttons: "1 - Welcome Message", "2 - ..."
			var oModel = this.getOwnerComponent().getModel("hub");
			oModel.dataLoaded().then(function () {
				var aExamples = oModel.getProperty("/examples");
				aExamples.forEach(function (oExample, iIndex) {
					oExample.label = (iIndex + 1) + " - " + oExample.name;
				});
				oModel.refresh(true);
			});
		},

		onSelectExample: function (oEvent) {
			var oExample = oEvent.getSource().getBindingContext("hub").getObject();
			var oApp = this.byId("app");
			var oContainer = this.byId("exampleContainer");

			this.byId("examplePage").setTitle(oExample.name);

			XMLView.create({ viewName: oExample.viewName }).then(function (oView) {
				oContainer.destroyItems();
				oContainer.addItem(oView);
				oApp.to(this.byId("examplePage"));
			}.bind(this));
		},

		onBackToMenu: function () {
			this.byId("app").to(this.byId("menuPage"));
		},

		onExit: function () {
			this.byId("app").to(this.byId("exitPage"));
		}
	});
});
