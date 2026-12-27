sap.ui.define(["sap/ui/core/mvc/Controller", "sap/ui/core/HTML"], function (Controller, HTML) {
	"use strict";
	return Controller.extend("hub.sapbasics.SapBasics", {
		onInit: function () {
			var sUrl = sap.ui.require.toUrl("hub/sapbasics/lessons.html");
			this.byId("content").addItem(new HTML().setContent(
				'<iframe src="' + sUrl + '" style="width:100%;height:75vh;border:0"></iframe>'));
		}
	});
});
