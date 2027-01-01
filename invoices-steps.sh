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
    printf 'appTitle=Invoices\nhelloPanel=Hello World\n' >> "$S/$1/i18n/i18n.properties"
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

look 15; shell 15 "$VIEW9"
look 16; shell 16 "$(panel "" "" "")"
look 17; shell 17 "$(panel "$M" "$B" "$T")"

look 18; shell 18 "$(panel "$M" "$B" ' class="sapUiSmallMargin helloText"')"
mkdir -p "$S/18/css"
echo '.helloText { font-weight: bold; font-size: 1.25rem; }' > "$S/18/css/style.css"
sed -i 's#"rootView":#"resources": { "css": [{ "uri": "css/style.css" }] },\n    "rootView":#' "$S/18/manifest.json"

look 19; cp -r "$S/18/css" "$S/19/"; cp "$S/18/manifest.json" "$S/19/"
shell 19 "<mvc:XMLView viewName=\"$NS.view.HelloPanel\" />"
cat > "$S/19/view/HelloPanel.view.xml" <<EOF
<mvc:View controllerName="$NS.controller.HelloPanel" xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m">
$(panel "$M" "$B" ' class="sapUiSmallMargin helloText"')
</mvc:View>
EOF
sed "s/controller\.App/controller.HelloPanel/" "$S/19/controller/App.controller.js" > "$S/19/controller/HelloPanel.controller.js"
controller 19 "" "" ""
sed -i '/^$/d' "$S/19/controller/App.controller.js"

grep -q themelib_sap_fiori_3 ui5.yaml 2>/dev/null || { [ -f ui5.yaml ] && sed -i 's/^\( *\)- name: themelib_sap_horizon/&\n\1- name: themelib_sap_fiori_3/' ui5.yaml; }

# Step menu
cat > "$L/Launcher.view.xml" <<'EOF'
<mvc:View controllerName="hub.examples.invoiceslauncher.Launcher"
          xmlns:mvc="sap.ui.core.mvc" xmlns="sap.m" xmlns:core="sap.ui.core"
          xmlns:html="http://www.w3.org/1999/xhtml">
    <FlexBox id="steps" wrap="Wrap" />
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
    </HBox>
    <Text id="files" class="sapUiTinyMargin" />
    <html:iframe name="stepFrame" title="Step"
                 style="width: 100%; height: 55vh; border: 1px solid #ccc;" />
</mvc:View>
EOF

cat > "$L/Launcher.controller.js" <<'EOF'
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
EOF

node -e '
const fs = require("fs"), f = "webapp/examples/examples.json";
const d = JSON.parse(fs.readFileSync(f, "utf8"));
let e = d.examples.find(x => x.name === "Invoices");
if (!e) { e = { name: "Invoices", icon: "sap-icon://sales-quote" }; d.examples.push(e); }
e.viewName = "hub.examples.invoiceslauncher.Launcher";
fs.writeFileSync(f, JSON.stringify(d, null, 2));
'
echo "Done: 19 steps created. Restart npm start. Reload the hub with Ctrl+Shift+R."
