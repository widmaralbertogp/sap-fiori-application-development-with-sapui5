sap.ui.define(["sap/ui/core/mvc/Controller", "sap/m/Panel", "sap/m/Text", "sap/m/Title",
	"sap/m/FlexBox", "sap/m/Button", "sap/m/Link"],
function (Controller, Panel, Text, Title, FlexBox, Button, Link) {
	"use strict";

	// [block, lesson, simple explanation, optional example]
	var TOPICS = [
		["1. Fiori and SAPUI5", "1.1 What is SAP Fiori?", "SAP's design system: how business apps should look and behave."],
		["1. Fiori and SAPUI5", "1.2 SAPUI5 technologies", "SAPUI5 is the JavaScript framework to build those apps. It uses HTML5, CSS, JavaScript, XML and JSON."],
		["1. Fiori and SAPUI5", "1.3 UI and UX", "UI is what you see. UX is how easy and pleasant it is to get the task done."],
		["2. Framework and jQuery", "2.1 What is a framework?", "A ready structure with rules and reusable parts."],
		["2. Framework and jQuery", "2.2 SAPUI5 framework", "It gives controls, views, controllers, models and themes."],
		["2. Framework and jQuery", "2.3 jQuery (important)", "A library SAPUI5 uses internally. In new code, do not use the old jQuery.sap.* functions: they are deprecated. Use SAPUI5 modules.",
			"// Old (avoid)\njQuery.sap.log.info('Hello');\n\n// Current\nsap.ui.require(['sap/base/Log'], function (Log) {\n  Log.info('Hello');\n});"],
		["3. Architecture", "3.1 Client and server", "The browser (client) asks, the server answers. Later: your app asks an OData service."],
		["3. Architecture", "3.2 MVC", "Model = data. View = screen. Controller = actions.",
			"Model:      { \"name\": \"Ana\" }\nView:       <Button text=\"{/name}\" press=\".onPress\"/>\nController: onPress: function () { /* react */ }"],
		["4. Development environment", "4.1 SAP trial account", "Free for 90 days. Log in at least every 30 days and back up your work."],
		["4. Development environment", "4.2 - 4.3 Business Application Studio", "SAP's editor in the browser. Your local equivalent: VS Code."],
		["4. Development environment", "4.4 - 4.5 Create a project", "With a wizard or with commands.", "npm install\nnpx ui5 serve"],
		["4. Development environment", "4.6 Run configuration", "Says how the app starts. Locally: the scripts in package.json and the file ui5.yaml.", "npm start"]
	];

	// Logali lesson page ids, in the same order as TOPICS
	var IDS = [33137, 33138, 33139, 33141, 33142, 33143, 33145, 33146, 33148, 33149, 33151, 33153];
	var URL = "https://academy.logaligroup.com/mod/page/view.php?id=";

	return Controller.extend("hub.sapbasics.SapBasics", {
		onInit: function () {
			this._showMenu();
		},

		_showMenu: function () {
			var oContent = this.byId("content");
			var mBlocks = {};
			oContent.destroyItems();
			TOPICS.forEach(function (a, i) {
				if (!mBlocks[a[0]]) {
					mBlocks[a[0]] = new FlexBox({ wrap: "Wrap" });
					oContent.addItem(new Panel({ headerText: a[0], expandable: true, expanded: true, content: [mBlocks[a[0]]] }));
				}
				mBlocks[a[0]].addItem(new Button({ text: a[1], press: this._showTopic.bind(this, i) }).addStyleClass("sapUiTinyMargin"));
			}, this);
		},

		_showTopic: function (i) {
			var oContent = this.byId("content");
			var a = TOPICS[i];
			oContent.destroyItems();
			oContent.addItem(new Button({ text: "Back to topics", press: this._showMenu.bind(this) }));
			oContent.addItem(new Title({ text: a[1] }).addStyleClass("sapUiSmallMarginTop"));
			oContent.addItem(new Text().setText(a[2]).addStyleClass("sapUiSmallMarginTopBottom"));
			if (a[3]) {
				oContent.addItem(new Panel({ headerText: "Example", content: [new Text({ renderWhitespace: true }).setText(a[3])] }));
			}
			oContent.addItem(new Link({ text: "Original lesson (Logali)", href: URL + IDS[i], target: "_blank" }).addStyleClass("sapUiSmallMarginTop"));
		}
	});
});
