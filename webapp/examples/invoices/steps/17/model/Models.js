sap.ui.define(["sap/ui/model/json/JSONModel"], function (JSONModel) {
    "use strict";

    return {
        createRecipient: function () {
            return new JSONModel({ recipient: { name: "World" } });
        }
    };
});
