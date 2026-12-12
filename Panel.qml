import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "components"
import "Model.js" as Model

// Bar icon that opens CPU, memory, disk and network dials. Thin shell adapter:
// sampling and drawing live in Model.js and components/.
Panel {
  id: root
  moduleName: "io.github.namlet.system-dials"
  ipcTarget: "io.github.namlet.system-dials"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property var previous: null
  property real previousAt: 0
  property real netPeak: 0
  property var readings: null
  // Gauge glyph, shared by the bar button and the panel's hero.
  readonly property string glyph: "\u{F029A}"
  // "Ryzen 5 5500U · Radeon Graphics", read once at startup: it never changes.
  property string hardware: ""

  function takeSample(text) {
    var now = Date.now()
    var current = Model.parseSample(text)
    var next = Model.readings(previous, current, now - previousAt, netPeak)
    netPeak = next.netPeak
    previous = current
    previousAt = now
    readings = next
  }

  onOpenedChanged: if (!opened) previous = null

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: sampler
    command: ["sh", "-c", Model.SAMPLE_COMMAND]
    stdout: StdioCollector { waitForEnd: true; onStreamFinished: root.takeSample(text) }
  }

  Process {
    id: hardwareReader
    command: ["sh", "-c", Model.HARDWARE_COMMAND]
    running: true
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var parts = text.split(Model.SECTION)
        root.hardware = Model.hardwareSubtitle(Model.cpuName(parts[0]), Model.gpuName(parts[1], parts[0]))
      }
    }
  }

  // Polls only while the panel is open: there is no event for CPU load or
  // traffic, and a rate needs two readings a second apart. Closed, nothing runs.
  Timer {
    interval: 1000
    running: root.opened
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!sampler.running) sampler.running = true
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.glyph
    tooltipText: root.opened ? "" : strings.t("bar.tooltip", "System Performance")
    onPressed: root.toggle()
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(340))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      anchors.fill: parent
      // 4px short of what's drawn: the disk space section sits that much into
      // the bottom padding, closer to the panel's edge.
      implicitHeight: column.implicitHeight - Style.space(4)
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(14)

        // Hero: the bar icon, large, with the title and the hardware beside it,
        // as Display and Sound do.
        PanelHeader {
          width: parent.width
          glyph: root.glyph
          title: strings.t("panel.title", "System Performance")
          subtitle: root.hardware
          color: root.bar.foreground
          fontFamily: root.bar.fontFamily
          glyphPixelSize: Style.font.display
          titlePixelSize: Style.font.title
          subtitlePixelSize: Style.font.caption
          titleInset: Style.heroTitleInset(Style.font.display)
        }

        DialsView {
          width: parent.width
          readings: root.readings
          t: strings.t
          accent: Commons.Color.accent
          warning: Commons.Color.warning
          urgent: Commons.Color.urgent
          textColor: root.bar.foreground
          mutedColor: Commons.Color.muted
          trackColor: Qt.alpha(root.bar.foreground, 0.12)
          fontFamily: root.bar.fontFamily
          spacing: Style.space(16)
          valuePixelSize: Style.font.heading
          labelPixelSize: Style.font.body
          detailPixelSize: Style.font.bodySmall
          dialDetailPixelSize: Style.font.caption
          animationDuration: Style.duration(400)
        }
      }
    }
  }
}
