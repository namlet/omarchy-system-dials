const { test } = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")

// Panel.qml can't load outside the shell, so this reads it as text. The bar
// sizes each widget from its root's implicit size: without these two lines
// the slot is zero-sized and the icon spills out of the bar, unclickable.
test("the bar widget takes its size from its button", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  assert.match(qml, /^  implicitWidth: button\.implicitWidth$/m)
  assert.match(qml, /^  implicitHeight: button\.implicitHeight$/m)
})
