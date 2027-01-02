#!/usr/bin/env bash
# Run from the project folder. It rebuilds webapp/examples/invoices/steps
# and the step menu. Your main invoices files are not touched.
set -e
[ -f webapp/examples/examples.json ] || { echo "Run this from the project folder."; exit 1; }

S=webapp/examples/invoices/steps
L=webapp/examples/invoiceslauncher
NS=org.saega.SAPUI5
rm -rf "$S"
mkdir -p "$S" "$L"

page() { # folder, body
    mkdir -p "$S/$1"
    cat > "$S/$1/index.html" <<EOF
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>SAP UI5 from Zero to Hero</title>
    <script id="sap-ui-bootstrap"
            src="../../../../resources/sap-ui-core.js"
            data-sap-ui-theme="sap_horizon"
            data-sap-ui-resourceroots='{"$NS": "./"}'
            data-sap-ui-compatVersion="edge"
            data-sap-ui-oninit="module:org/saega/SAPUI5/index"
            data-sap-ui-async="true">
    </script>
</head>
<body class="sapUiBody" id="content">$2</body>
</html>
EOF
}

xmlview_index() {
    cat > "$S/$1/index.js" <<EOF
sap.ui.define(["sap/ui/core/mvc/XMLView"], function (XMLView) {
    "use strict";

    XMLView.create({ viewName: "$NS.view.App" }).then(function (oView) {
        oView.placeAt("content");
    });
});
EOF
}

view() { # folder, controls, controller flag
    mkdir -p "$S/$1/view"
    local attr=""
    [ -n "$3" ] && attr=" controllerName=\"$NS.controller.App\""
    cat > "$S/$1/view/App.view.xml" <<EOF
<mvc:View$attr xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m">
$2
</mvc:View>
EOF
}

controller() { # folder, dependencies, arguments, body
    mkdir -p "$S/$1/controller"
    cat > "$S/$1/controller/App.controller.js" <<EOF
sap.ui.define([
    "sap/ui/core/mvc/Controller"$2
], function (Controller$3) {
    "use strict";

    return Controller.extend("$NS.controller.App", {
$4
    });
});
EOF
}

# 1. Plain HTML
mkdir -p "$S/01"
cat > "$S/01/index.html" <<'EOF'
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>Hello World</title></head>
<body>Hello World</body>
</html>
EOF

# 2. Bootstrap and index.js
page 02 "Hello World"
cat > "$S/02/index.js" <<'EOF'
sap.ui.define([], function () {
    "use strict";

    alert("UI5 is ready");
});
EOF

# 3. First SAPUI5 control
page 03 ""
cat > "$S/03/index.js" <<'EOF'
sap.ui.define(["sap/m/Text"], function (Text) {
    "use strict";

    new Text({ text: "Hello World" }).placeAt("content");
});
EOF

# 4. XML view
page 04 ""; xmlview_index 04
view 04 '    <Text text="Hello World" />'

BUTTON='    <Button text="Say Hello" press=".onShowHello" />'
INPUT='    <Input value="{/recipient/name}"
           description="Hello {/recipient/name}"
           valueLiveUpdate="true"
           width="60%" />'
TOAST='        onShowHello: function () {
            MessageToast.show("Hello World");
        }'

# 5. Controller with alert
page 05 ""; xmlview_index 05
view 05 "$BUTTON" yes
controller 05 "" "" '        onShowHello: function () {
            alert("Hello World");
        }'

# 6. Message toast
page 06 ""; xmlview_index 06
view 06 "$BUTTON" yes
controller 06 ', "sap/m/MessageToast"' ", MessageToast" "$TOAST"

# 7. JSON model inside the controller
page 07 ""; xmlview_index 07
view 07 "$BUTTON
$INPUT" yes
controller 07 ', "sap/m/MessageToast", "sap/ui/model/json/JSONModel"' ", MessageToast, JSONModel" "        onInit: function () {
            var oData = { recipient: { name: \"World\" } };
            this.getView().setModel(new JSONModel(oData));
        },

$TOAST"

# 8. Model in its own file
models() {
    mkdir -p "$S/$1/model"
    cat > "$S/$1/model/Models.js" <<'EOF'
sap.ui.define(["sap/ui/model/json/JSONModel"], function (JSONModel) {
    "use strict";

    return {
        createRecipient: function () {
            return new JSONModel({ recipient: { name: "World" } });
        }
    };
});
EOF
}
page 08 ""; xmlview_index 08; models 08
view 08 "$BUTTON
$INPUT" yes
controller 08 ', "sap/m/MessageToast", "org/saega/SAPUI5/model/Models"' ", MessageToast, Models" "        onInit: function () {
            this.getView().setModel(Models.createRecipient());
        },

$TOAST"

# 9. Translatable texts (i18n)
page 09 ""; xmlview_index 09; models 09
mkdir -p "$S/09/i18n"
printf 'showHelloButtonText=Say Hello\nhelloMsg=Hello {0}\n' > "$S/09/i18n/i18n.properties"
view 09 "    <Button text=\"{i18n>showHelloButtonText}\" press=\".onShowHello\" />
$INPUT" yes
controller 09 ', "sap/m/MessageToast", "org/saega/SAPUI5/model/Models", "sap/ui/model/resource/ResourceModel"' ", MessageToast, Models, ResourceModel" "        onInit: function () {
            this.getView().setModel(Models.createRecipient());

            var oI18n = new ResourceModel({ bundleName: \"$NS.i18n.i18n\" });
            this.getView().setModel(oI18n, \"i18n\");
        },

        onShowHello: function () {
            var oBundle = this.getView().getModel(\"i18n\").getResourceBundle();
            var sName = this.getView().getModel().getProperty(\"/recipient/name\");
            MessageToast.show(oBundle.getText(\"helloMsg\", [sName]));
        }"

# 10-14. Components
VIEW9="    <Button text=\"{i18n>showHelloButtonText}\" press=\".onShowHello\" />
$INPUT"
HELLO='        onShowHello: function () {
            var oBundle = this.getView().getModel("i18n").getResourceBundle();
            var sName = this.getView().getModel().getProperty("/recipient/name");
            MessageToast.show(oBundle.getText("helloMsg", [sName]));
        }'
ASYNC='interfaces: ["sap.ui.core.IAsyncContentCreation"]'
ROOT="rootView: { viewName: \"$NS.view.App\", type: \"XML\", id: \"app\" }"
I18N="
            var oI18n = new ResourceModel({ bundleName: \"$NS.i18n.i18n\" });
            this.setModel(oI18n, \"i18n\");"

base() { # folder: view, controller, model, texts
    page "$1" ""; models "$1"
    mkdir -p "$S/$1/i18n"
    cp "$S/09/i18n/i18n.properties" "$S/$1/i18n/"
    view "$1" "$VIEW9" yes
    controller "$1" ', "sap/m/MessageToast"' ", MessageToast" "$HELLO"
}

component() { # folder, metadata, extra methods, i18n code, extra deps, extra args
    cat > "$S/$1/Component.js" <<EOF
sap.ui.define([
    "sap/ui/core/UIComponent",
    "org/saega/SAPUI5/model/Models"$5
], function (UIComponent, Models$6) {
    "use strict";

    return UIComponent.extend("$NS.Component", {
        metadata: {
            $2
        },

        init: function () {
            UIComponent.prototype.init.apply(this, arguments);
            this.setModel(Models.createRecipient());$4
        }$3
    });
});
EOF
}

RM=', "sap/ui/model/resource/ResourceModel"'

create_index() {
    cat > "$S/$1/index.js" <<EOF
sap.ui.define(["sap/ui/core/Component", "sap/ui/core/ComponentContainer"],
function (Component, ComponentContainer) {
    "use strict";

    Component.create({ name: "$NS", manifest: false }).then(function (oComponent) {
        new ComponentContainer({ component: oComponent }).placeAt("content");
    });
});
EOF
}

base 10; create_index 10
component 10 "$ASYNC" ",

        createContent: function () {
            return XMLView.create({ viewName: \"$NS.view.App\" });
        }" "$I18N" "$RM, \"sap/ui/core/mvc/XMLView\"" ", ResourceModel, XMLView"

base 11; create_index 11
component 11 "$ASYNC,
            $ROOT" "" "$I18N" "$RM" ", ResourceModel"

base 12
component 12 "$ASYNC,
            $ROOT" "" "$I18N" "$RM" ", ResourceModel"
cat > "$S/12/index.js" <<EOF
sap.ui.define(["sap/ui/core/ComponentContainer"], function (ComponentContainer) {
    "use strict";

    new ComponentContainer({
        name: "$NS",
        settings: { id: "SAPUI5" },
        async: true
    }).placeAt("content");
});
EOF

manifest() {
    cat > "$S/$1/manifest.json" <<EOF
{
  "_version": "1.12.0",
  "sap.app": { "id": "$NS", "type": "application" },
  "sap.ui5": {
    "rootView": { "viewName": "$NS.view.App", "type": "XML", "id": "app" },
    "models": {
      "i18n": {
        "type": "sap.ui.model.resource.ResourceModel",
        "settings": { "bundleName": "$NS.i18n.i18n" }
      }
    }
  }
}
EOF
}

base 13; manifest 13; cp "$S/12/index.js" "$S/13/"
component 13 "$ASYNC,
            manifest: \"json\""

base 14; manifest 14; component 14 "$ASYNC,
            manifest: \"json\""
sed -i 's#module:org/saega/SAPUI5/index#module:sap/ui/core/ComponentSupport#; s#<body \(.*\)></body>#<body \1>\n    <div data-sap-ui-component data-name="org.saega.SAPUI5" data-id="container"\n         data-settings='\''{"id":"SAPUI5"}'\''></div>\n</body>#' "$S/14/index.html"

# 15-19. Application look
look() { # folder, panel attributes, button class, text class
    cp -r "$S/14/." "$S/$1/"
    printf 'appTitle=Invoices\nhelloPanel=Hello Panel\n' >> "$S/$1/i18n/i18n.properties"
}
shell() { # folder, content
    view "$1" "<Shell><App><pages><Page title=\"{i18n>appTitle}\"><content>
$2
</content></Page></pages></App></Shell>" yes
}
panel() { # margin class, button class, text class
    echo "<Panel headerText=\"{i18n>helloPanel}\" width=\"auto\"$1><content>
    <Button text=\"{i18n>showHelloButtonText}\" press=\".onShowHello\"$2 />
    <Input value=\"{/recipient/name}\" valueLiveUpdate=\"true\" width=\"60%\" />
    <Text text=\"Hello {/recipient/name}\"$3 />
</content></Panel>"
}
M=' class="sapUiResponsiveMargin"'
B=' class="sapUiSmallMarginEnd"'
T=' class="sapUiSmallMargin"'

page_only() { # folder, content
    view "$1" "<App><pages><Page title=\"{i18n>appTitle}\"><content>
$2
</content></Page></pages></App>" yes
}
CSSTEXT=' class="sapUiSmallMargin helloText"'
css() { # folder
    mkdir -p "$S/$1/css"
    echo '.helloText { font-weight: bold; font-size: 1.25rem; }' > "$S/$1/css/style.css"
    sed -i 's#"rootView":#"resources": { "css": [{ "uri": "css/style.css" }] },\n    "rootView":#' "$S/$1/manifest.json"
}

look 15; page_only 15 "$VIEW9"
look 16; page_only 16 "$(panel "" "" "")"
look 17; shell 17 "$(panel "" "" "")"
look 18; shell 18 "$(panel "$M" "$B" "$T")"
look 19; shell 19 "$(panel "$M" "$B" "$CSSTEXT")"; css 19
look 20; shell 20 "$(panel "$M" "$B" "$CSSTEXT")"; css 20
sed -i 's/data-sap-ui-theme="sap_horizon"/data-sap-ui-theme="sap_fiori_3"/' "$S/20/index.html"

look 21; css 21
shell 21 "<mvc:XMLView viewName=\"$NS.view.HelloPanel\" />"
cat > "$S/21/view/HelloPanel.view.xml" <<EOF
<mvc:View controllerName="$NS.controller.HelloPanel" xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m">
$(panel "$M" "$B" "$CSSTEXT")
</mvc:View>
EOF
sed "s/controller\.App/controller.HelloPanel/" "$S/21/controller/App.controller.js" > "$S/21/controller/HelloPanel.controller.js"
controller 21 "" "" ""
sed -i '/^$/d' "$S/21/controller/App.controller.js"

grep -q themelib_sap_fiori_3 ui5.yaml 2>/dev/null || { [ -f ui5.yaml ] && sed -i 's/^\( *\)- name: themelib_sap_horizon/&\n\1- name: themelib_sap_fiori_3/' ui5.yaml; }

# Step menu
cat > "$L/Launcher.view.xml" <<'EOF'
<mvc:View controllerName="hub.examples.invoiceslauncher.Launcher"
          xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m" xmlns:core="sap.ui.core"
          xmlns:html="http://www.w3.org/1999/xhtml">
    <VBox id="steps" />
    <HBox wrap="Wrap" alignItems="Center">
        <Label text="Theme" class="sapUiTinyMarginEnd" />
        <Select id="theme" change=".onReload">
            <core:Item key="sap_horizon" text="Horizon" />
            <core:Item key="sap_horizon_dark" text="Horizon Dark" />
            <core:Item key="sap_fiori_3" text="Fiori 3" />
            <core:Item key="sap_fiori_3_dark" text="Fiori 3 Dark" />
        </Select>
        <Button text="Phone" press=".onSize('360px')" class="sapUiTinyMarginBegin" />
        <Button text="Tablet" press=".onSize('768px')" />
        <Button text="Desktop" press=".onSize('100%')" />
        <Button text="Open in new tab" press=".onOpen" class="sapUiTinyMarginBegin" />
    </HBox>
    <html:div style="display: flex; flex-wrap: wrap; gap: 1rem; padding: 0.5rem;">
        <html:div style="flex: 1 1 28rem; min-width: 0;">
            <Title text="Result" />
            <html:iframe name="stepFrame" title="Step"
                         style="width: 100%; height: 65vh; border: 1px solid #ccc;" />
        </html:div>
        <html:div style="flex: 1 1 28rem; min-width: 0;">
            <Title text="Files (in working order)" />
            <List id="files" mode="SingleSelectMaster" selectionChange=".onFile" />
            <html:pre id="code" style="height: 45vh; overflow: auto; margin: 0; padding: 0.75rem; background: #1e1e1e; color: #e6e6e6; font: 13px/1.5 monospace; tab-size: 4;"></html:pre>
        </html:div>
    </html:div>
</mvc:View>
EOF

cat > "$L/Launcher.controller.js" <<'EOF'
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
                this._showStep(STEPS[0]);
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
EOF

node -e '
const fs = require("fs"), f = "webapp/examples/examples.json";
const d = JSON.parse(fs.readFileSync(f, "utf8"));
let e = d.examples.find(x => x.name === "Invoices");
if (!e) { e = { name: "Invoices", icon: "sap-icon://sales-quote" }; d.examples.push(e); }
e.viewName = "hub.examples.invoiceslauncher.Launcher";
fs.writeFileSync(f, JSON.stringify(d, null, 2));
'
echo "Done: 21 steps created. Restart npm start. Reload the hub with Ctrl+Shift+R."
