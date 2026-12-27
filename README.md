# SAP Fiori Application Development with SAPUI5: From Zero to Advanced (SAP BAS)

My examples and labs from the SAPUI5 / SAP Fiori course, kept in one project:
a hub with a menu where every example lives in its own folder.

## Goals

- Learn SAPUI5 and SAP Fiori application development step by step.
- Keep my own evidence of progress, one example per concept.
- Run the examples on my own computer with OpenUI5 and the UI5 CLI.
- The labs of the course are done in SAP Business Application Studio (SAP BAS).

## Structure

```text
hub/        Local hub app: a menu and one folder per example
labs-bas/   Labs copied from SAP BAS, one folder per lab
```

## How to run the hub

Requirements: Node.js 22 (or 20.11+) and npm.

```bash
cd hub
npm install
npm start
```

`npm start` runs `ui5 serve` and opens the hub in the browser
(by default at http://localhost:8080/index.html).

## How to add an example

1. Create a folder in `hub/webapp/examples/`, named after the concept
   (for example `data-binding/`).
2. Put the view inside it (`DataBinding.view.xml`) and, if it needs one,
   its controller (`DataBinding.controller.js`).
3. Add one entry to `hub/webapp/examples/examples.json`:

```json
{
	"name": "Data Binding",
	"viewName": "hub.examples.databinding.DataBinding"
}
```

The button appears in the menu by itself.

## Progress

| Lab | Status |
|-----|--------|
| Welcome Message (hub starter) | Done |
| (first lab) | Pending |

## Notes

- Code, comments and interface texts are written in English.
- Passwords, tokens and keys are never committed to this repository.
