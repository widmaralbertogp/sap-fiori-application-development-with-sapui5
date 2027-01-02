#!/usr/bin/env bash
# Run from the project folder, after invoices-steps.sh
set -e
L=webapp/examples/invoiceslauncher/Launcher.controller.js
[ -f "$L" ] || { echo "Run invoices-steps.sh first."; exit 1; }
NAME="SAP Fiori Desarrollo de Aplicaciones SAPUI5 de Cero a Avanzado (SAP BAS)"
mkdir -p webapp/course
grep -rl "SAPUI5 Course" webapp 2>/dev/null | xargs -r sed -i "s|SAPUI5 Course|$NAME|g"

cat > webapp/course.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>$NAME</title>
    <style>
        .tile0 { border-top: 6px solid #0a5ad4 !important; }
        .tile1 { border-top: 6px solid #d91f77 !important; }
        .tile2 { border-top: 6px solid #c35500 !important; }
        .tile3 { border-top: 6px solid #188118 !important; }
        /* classic Launchpad look: gray top bar, blue background */
        .classic .sapMPageBgStandard {
            background: #d9ebf8 !important;
        }
        .classic .sapMPage > header .sapMBar {
            background: #ececec !important;
            border-top: 3px solid #0a8fd4;
        }
    </style>
    <script id="sap-ui-bootstrap" src="resources/sap-ui-core.js"
            data-sap-ui-theme="sap_horizon"
            data-sap-ui-resourceroots='{"hub": "./"}'
            data-sap-ui-compatVersion="edge"
            data-sap-ui-oninit="module:hub/course/Home"
            data-sap-ui-async="true"></script>
</head>
<body class="sapUiBody classic" id="content"></body>
</html>
EOF

cat > webapp/course/Home.js <<'EOF'
sap.ui.define(["sap/m/App", "sap/m/Page", "sap/m/Bar", "sap/m/Title", "sap/m/Select", "sap/ui/core/Item",
    "sap/m/FlexBox", "sap/m/HBox", "sap/m/VBox", "sap/m/GenericTile", "sap/m/TileContent", "sap/m/Text",
    "sap/m/IconTabBar", "sap/m/IconTabFilter", "sap/m/List", "sap/m/StandardListItem",
    "sap/ui/core/mvc/XMLView", "sap/ui/core/Theming", "sap/m/Button", "sap/m/MessagePage", "sap/ui/core/Icon",
    "sap/m/Panel", "sap/m/Link", "sap/ui/core/HTML"],
function (App, Page, Bar, Title, Select, Item, FlexBox, HBox, VBox, GenericTile, TileContent, Text,
    IconTabBar, IconTabFilter, List, StandardListItem, XMLView, Theming, Button, MessagePage, Icon, Panel, Link, HTML) {
    "use strict";

    var NAME = document.title;
    // knowledge base for chapters 1 to 4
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
    var TOPIC_OF = { 1: [0, 1, 2], 2: [3, 4, 5], 3: [6, 7], 4: [8, 9, 9, 10, 10, 11] };
    var DEMOS = { "1.1": "Fiori", "1.3": "UI vs UX", "2.3": "jQuery", "3.1": "AJAX", "3.2": "MVC", "4.1": "Environment", "4.2": "Environment" };

    // [chapter title, lessons separated by |, first example step]
    var CHAPTERS = [
        ["HTML, CSS and JavaScript", "HTML: Introduction|HTML: Multimedia and Embedding|HTML: Tables|CSS: Introduction|JavaScript: First Steps|JavaScript: Building Blocks|JavaScript: Objects"],
        ["Fiori and SAPUI5 Concepts", "What is SAP Fiori?|SAPUI5 Technologies and Languages|UI and UX"],
        ["SAPUI5 Framework and jQuery", "What is a Framework?|SAPUI5 Framework|jQuery"],
        ["Architecture", "Client - Server|MVC"],
        ["Development Environment", "SAP Trial Account|SAP Business Application Studio|SAP BAS Exploration|Project with the Wizard|Project with Commands|Run Configuration"],
        ["SAPUI5 Project Structure", "Hello World|Bootstrapping|SAPUI5 Controls|XML Views|View Controllers|Modules|JSON Model|Organizing Models|Internationalization (i18n)|Component Configuration|Metadata|Component Container|Manifest|Component Support|Git Setup and Use", 1],
        ["Application Look", "Pages|Panels|Shell Control|Margins and Paddings|Custom CSS|Themes", 15],
        ["User Interface Objects", "Nested Views|Fragments|Dialogs|Fragment Callbacks|Icons|Managed Objects|Dialog Reuse", 21],
        ["Binding and Formatters", "Aggregation Binding|Standard Formatters|Expression Binding|Custom Formatter|Filters|Sorting|Grouping"],
        ["OData", "Destination in Cloud Foundry|Link Destination to Project|Run Configuration with Destination|OData Model in Views"],
        ["Mock Server", "HTML|Initialization and Dependencies|Instance|Testing with Mock Server"],
        ["Unit Tests", "QUnit Test Page|QUnit Functionality|Unit Test Creation|Unit Test Execution|OPA5 Test Page|OPA5 Navigation Test|QUnit with OPA5|OPA5 Execution"],
        ["Routing and Navigation", "Page Structure|Routing Configuration|Routing in the Component|Navigation|Sending Parameters|Receiving Parameters|Back Navigation|Routing History"],
        ["Custom Controls", "Creation|Metadata|Initialization|Renderer|Styles|Usage"],
        ["Adaptations", "Responsive|System Device|Device Adaptation with CSS|Built-in Functions|Content Density|Accessibility"],
        ["Debugging Tools", "Log Level Debug|UI5 Inspector|DOM Elements|Console|Sources|Breakpoints|Network|Technical Information Dialog|Performance"],
        ["Final Test and Certificate", "Final Test|Certificate"]
    ];
    // only the chapters that have examples; steps follow the lesson order
    var EXAMPLES = { 5: 14, 6: 6, 7: 1 };

    var oApp = new App(), sLayout = "tiles", iCurrent = 0, oExample, oBye;
    var oHome = new Page(), oLessons = new Page({ showNavButton: true, navButtonPress: back });
    var oLesson = new Page({ showNavButton: true, navButtonPress: function () { oApp.to(oLessons); } });
    var oRun = new Page({ title: "Example", showNavButton: true, navButtonPress: function () { oApp.to(oLessons); } });

    function back() { oApp.to(oHome); }

    // one icon per chapter, 0 to 16
    var ICONS = ["source-code", "learning-assistant", "puzzle", "org-chart", "wrench", "folder", "palette",
        "ui-notifications", "chain-link", "database", "simulate", "lab", "map", "customize",
        "iphone", "inspect", "education"];

    // card body: text on the left, icon on the right
    function face(sText, i) {
        return new HBox({
            width: "100%", height: "100%", justifyContent: "SpaceBetween", alignItems: "End",
            items: [
                new Text({ text: sText }),
                new Icon({ src: "sap-icon://" + ICONS[i], size: "2rem", color: "#0a6ed1" })
            ]
        }).addStyleClass("sapUiTinyMarginBeginEnd");
    }

    function tile(oChapter, i, bColor) {
        var oTile = new GenericTile({
            header: i + ". " + oChapter[0],
            tileContent: [new TileContent({
                content: face(oChapter[1].split("|").length + " lessons", i)
            })],
            press: function () { iCurrent = i; showLessons(oLessons); oApp.to(oLessons); }
        }).addStyleClass("sapUiTinyMargin");
        return bColor ? oTile.addStyleClass("tile" + (i % 4)) : oTile;
    }

    function detail(sNumber, sName, iTopic) {
        var aTopic = TOPICS[iTopic];
        function panel(sTitle, oBody) {
            return new Panel({ headerText: sTitle, content: [oBody] }).addStyleClass("sapUiSmallMarginBottom");
        }
        oLesson.setTitle(sNumber + " " + sName).destroyContent();
        oLesson.addContent(panel("Explanation", new Text({ text: "" }).setText(aTopic[2])));
        if (aTopic[3]) {
            oLesson.addContent(panel("Example", new Text({ renderWhitespace: true }).setText(aTopic[3])));
        }
        if (DEMOS[sNumber]) {
            oLesson.addContent(panel("Try it", new HTML({
                content: "<iframe title='Demo' src='course/demos.html?s=" + encodeURIComponent(DEMOS[sNumber]) +
                    "' style='width:100%;height:65vh;border:0'></iframe>"
            })));
        }
        oLesson.addContent(new Link({ text: "Original lesson (Logali)", href: URL + IDS[iTopic], target: "_blank" })
            .addStyleClass("sapUiSmallMargin"));
        oApp.to(oLesson);
    }

    function lessons(i) {
        var oChapter = CHAPTERS[i];
        return new FlexBox({
            wrap: "Wrap",
            items: oChapter[1].split("|").map(function (sName, j) {
                var bRun = j < (EXAMPLES[i] || 0);
                var bLesson = !!TOPIC_OF[i];
                var sNumber = i ? i + "." + (j + 1) : "0";
                return new GenericTile({
                    header: sNumber + " " + sName,
                    tileContent: [new TileContent({
                        content: face("", i)
                    })],
                    state: bRun || !EXAMPLES[i] ? "Loaded" : "Disabled",
                    press: function () {
                        if (bRun) {
                            run(oChapter[2] + j, sNumber + " " + sName);
                        } else if (bLesson) {
                            detail(sNumber, sName, TOPIC_OF[i][j]);
                        }
                    }
                }).addStyleClass("sapUiTinyMargin tile" + (i % 4));
            })
        }).addStyleClass("sapUiSmallMargin");
    }

    function menuButtons() {
        return [
            new Button({ text: "Main Menu", icon: "sap-icon://home", press: back }),
            exitButton()
        ];
    }

    function exitButton() {
        return new Button({
            text: "Exit", icon: "sap-icon://log",
            press: function () {
                window.close();
                // browsers only close tabs opened by a script
                oBye = oBye || new Page({
                    showHeader: false,
                    content: [new MessagePage({
                        showHeader: false, icon: "sap-icon://log", text: "You have left the course",
                        description: "You can close this tab.",
                        buttons: [new Button({ text: "Return to menu", press: back })]
                    })]
                });
                oApp.addPage(oBye).to(oBye);
            }
        });
    }

    function showLessons(oPage) {
        oPage.setTitle(CHAPTERS[iCurrent][0]).destroyContent().addContent(lessons(iCurrent));
    }

    function run(iStep, sTitle) {
        var sFolder = (iStep < 10 ? "0" : "") + iStep;
        var pView = oExample || (oExample = XMLView.create({ viewName: "hub.examples.invoiceslauncher.Launcher" })
            .then(function (oView) { oRun.addContent(oView); return oView; }));
        oRun.setTitle(sTitle);
        oApp.to(oRun);
        pView.then(function (oView) { oView.getController().openStep(sFolder); });
    }

    function render() {
        var oContent;
        oHome.destroyContent();
        if (sLayout === "tiles" || sLayout === "color") {
            oContent = new FlexBox({ wrap: "Wrap", items: CHAPTERS.map(function (a, i) { return tile(a, i, sLayout === "color"); }) })
                .addStyleClass("sapUiSmallMargin");
        } else if (sLayout === "tabs") {
            oContent = new IconTabBar({
                selectedKey: String(iCurrent),
                items: CHAPTERS.map(function (a, i) {
                    return new IconTabFilter({ key: String(i), text: i + ". " + a[0], content: [lessons(i)] });
                })
            });
        } else {
            var oDetail = new VBox({ width: "70%", items: [lessons(iCurrent)] });
            oContent = new HBox({ items: [new List({
                width: "18rem", mode: "SingleSelectMaster",
                items: CHAPTERS.map(function (a, i) {
                    return new StandardListItem({ title: i + ". " + a[0], selected: i === iCurrent });
                }),
                selectionChange: function (oEvent) {
                    iCurrent = oEvent.getSource().indexOfItem(oEvent.getParameter("listItem"));
                    oDetail.destroyItems().addItem(lessons(iCurrent));
                }
            }), oDetail] });
        }
        oHome.addContent(oContent);
    }

    function select(aOptions, fnChange) {
        return new Select({
            items: aOptions.map(function (a) { return new Item({ key: a[0], text: a[1] }); }),
            change: function (oEvent) { fnChange(oEvent.getSource().getSelectedKey()); }
        });
    }

    menuButtons().forEach(function (oButton) { oLessons.addHeaderContent(oButton); });
    menuButtons().forEach(function (oButton) { oRun.addHeaderContent(oButton); });
    menuButtons().forEach(function (oButton) { oLesson.addHeaderContent(oButton); });

    oHome.setCustomHeader(new Bar({
        contentLeft: [new Title({ text: NAME })],
        contentRight: [
            select([["tiles", "Launchpad Tiles"], ["color", "Color Cards"], ["tabs", "Spaces (Tabs)"], ["side", "Side Menu"]],
                function (sKey) { sLayout = sKey; render(); }),
            select([["sap_horizon", "Horizon"], ["sap_horizon_dark", "Horizon Dark"], ["sap_fiori_3", "Fiori 3"], ["sap_fiori_3_dark", "Fiori 3 Dark"]],
                function (sKey) {
                Theming.setTheme(sKey);
                document.body.classList.toggle("classic", sKey.indexOf("_dark") < 0);
            }),
            exitButton()
        ]
    }));
    render();
    oApp.addPage(oHome).addPage(oLessons).addPage(oLesson).addPage(oRun).placeAt("content");
});
EOF

node - <<'EOF'
const fs = require("fs");
const demo = "webapp/sapbasics/lessons.html";
if (fs.existsSync(demo)) {
    // same demos, showing only the section of the lesson
    const only = '<script>document.getElementById("nav").style.display="none";' +
        'const w=new URLSearchParams(location.search).get("s");' +
        'document.querySelectorAll("section").forEach(e=>e.style.display=e.dataset.title===w?"block":"none")</scr' + 'ipt></body>';
    fs.writeFileSync("webapp/course/demos.html", fs.readFileSync(demo, "utf8").replace("</body>", () => only));
    fs.copyFileSync("webapp/sapbasics/products.json", "webapp/course/products.json");
} else {
    console.log("webapp/sapbasics/lessons.html not found: unzip sap-lessons.zip and run again.");
}
const f = "webapp/examples/invoiceslauncher/Launcher.controller.js";
let s = fs.readFileSync(f, "utf8");
if (!s.includes("openStep")) {
    s = s.replace("this._showStep(STEPS[0]);", "this._showStep(STEPS[this._iStart || 0]);");
    s = s.replace("        onReload: function () {", `        openStep: function (sFolder) {
            this._iStart = Number(sFolder) - 1;
            this.byId("steps").setVisible(false);
            if (this._bStarted) {
                this._showStep(STEPS[this._iStart]);
            }
        },

        onReload: function () {`);
    fs.writeFileSync(f, s);
}
const p = JSON.parse(fs.readFileSync("package.json", "utf8"));
p.scripts.start = "ui5 serve --open course.html";
fs.writeFileSync("package.json", JSON.stringify(p, null, 2) + "\n");
EOF
echo "Done. Run: npm start"
