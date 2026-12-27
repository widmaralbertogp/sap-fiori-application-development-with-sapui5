sap.ui.define([
	"sap/ui/core/mvc/Controller", "sap/ui/core/HTML", "sap/m/Panel", "sap/m/FlexBox",
	"sap/m/Button", "sap/m/Text", "sap/m/Title", "sap/m/Link"
], function (Controller, HTML, Panel, FlexBox, Button, Text, Title, Link) {
	"use strict";

	return Controller.extend("hub.knowledge.Knowledge", {

		onInit: function () {
			fetch(sap.ui.require.toUrl("hub/knowledge/examples.json"))
				.then(function (oResponse) { return oResponse.json(); })
				.then(function (aTopics) {
					this._topics = aTopics;
					this._showMenu();
				}.bind(this));
		},

		// Numbered topic buttons, grouped by section
		_showMenu: function () {
			var oContent = this.byId("content");
			var mSections = {};
			oContent.destroyItems();
			this._topics.forEach(function (oTopic, i) {
				if (!mSections[oTopic.section]) {
					mSections[oTopic.section] = new FlexBox({ wrap: "Wrap" });
					oContent.addItem(new Panel({ headerText: oTopic.section, expandable: true, content: [mSections[oTopic.section]] }));
				}
				mSections[oTopic.section].addItem(new Button({
					text: (i + 1) + " - " + oTopic.name,
					press: this._showTopic.bind(this, oTopic)
				}).addStyleClass("sapUiTinyMargin"));
			}, this);
		},

		_showTopic: function (oTopic) {
			var oContent = this.byId("content");
			oContent.destroyItems();
			oContent.addItem(new Button({ text: "Back to topics", press: this._showMenu.bind(this) }));
			oContent.addItem(new Title({ text: oTopic.name }));
			oContent.addItem(new Text({ text: "What is it for? " + oTopic.why }));
			oContent.addItem(new Link({ text: "Original MDN page", href: oTopic.url, target: "_blank" }));
			oTopic.examples.forEach(function (oExample, i) {
				var sCode = ["html", "css", "js"].filter(function (k) { return oExample[k]; })
					.map(function (k) { return "/* " + k.toUpperCase() + " */\n" + oExample[k]; }).join("\n");
				oContent.addItem(new Panel({
					headerText: (i + 1) + ". " + oExample.title,
					expandable: true, expanded: true,
					width: "100%",
					content: [new Text({ renderWhitespace: true }).setText(sCode), this._run(oExample)]
				}));
			}, this);
		},

		// Runs the example in an isolated frame
		_run: function (oExample) {
			var sLog = "<script>console.log=(...a)=>document.body.append(Object.assign(document.createElement('pre'),{textContent:a.join(' ')}))<\/script>";
			var sPage = '<base href="https://developer.mozilla.org/"><style>' + (oExample.css || "") + "</style><body>" +
				(oExample.html || "") + sLog + "<script>" + (oExample.js || "") + "<\/script></body>";
			var sSafe = sPage.replace(/&/g, "&amp;").replace(/"/g, "&quot;");
			return new HTML().setContent('<iframe sandbox="allow-scripts allow-modals" style="width:100%;height:220px;border:1px solid #ccc" srcdoc="' + sSafe + '"></iframe>');
		}
	});
});
