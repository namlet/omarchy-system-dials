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

test("the panel is titled System Performance, with the bar's gauge beside it", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  const en = JSON.parse(fs.readFileSync(path.join(__dirname, "..", "i18n", "en.json"), "utf8"))
  assert.equal(en["panel.title"], "System Performance")
  // The button and the hero both draw root.glyph, so they can't drift apart.
  assert.match(qml, /text: root\.glyph/)
  assert.match(qml, /glyph: root\.glyph/)
})

test("the hero's subtitle is the processor and graphics from the model", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  assert.match(qml, /Model\.hardwareSubtitle\(Model\.cpuName\(parts\[0\]\), Model\.gpuName\(parts\[1\], parts\[0\]\)\)/)
  assert.match(qml, /subtitle: root\.hardware/)
})

test("the bar button's tooltip matches the panel title", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  const en = JSON.parse(fs.readFileSync(path.join(__dirname, "..", "i18n", "en.json"), "utf8"))
  assert.equal(en["bar.tooltip"], en["panel.title"])
  assert.match(qml, /strings\.t\("bar\.tooltip", "System Performance"\)/)
})

test("the dials' gray details sit a step below the disk bar's", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  assert.match(qml, /^ +detailPixelSize: Style\.font\.bodySmall$/m)
  assert.match(qml, /^ +dialDetailPixelSize: Style\.font\.caption$/m)
})

test("the disk space section sits 4px into the panel's bottom padding", () => {
  const qml = fs.readFileSync(path.join(__dirname, "..", "Panel.qml"), "utf8")
  assert.match(qml, /^ +implicitHeight: column\.implicitHeight - Style\.space\(4\)$/m)
  // The gap between the dials and the section stays the dials' own spacing.
  assert.doesNotMatch(qml, /barGap|barDrop/)
})
