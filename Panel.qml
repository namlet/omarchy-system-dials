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
  moduleName: "namlet.dials"
  ipcTarget: "namlet.dials"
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
    tooltipText: root.opened ? "" : strings.t("bar.tooltip", "System dials")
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
      implicitHeight: column.implicitHeight
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(14)

        // Hero: the bar icon, large, with the title beside it, as Display and Sound do.
        Item {
          width: parent.width
          implicitHeight: Math.max(heroIcon.implicitHeight, heroLabels.implicitHeight)

          Text {
            id: heroIcon
            textFormat: Text.PlainText
            text: root.glyph
            color: root.bar.foreground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.display
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
          }

          Column {
            id: heroLabels
            anchors.left: heroIcon.right
            anchors.leftMargin: Style.heroTitleInset(heroIcon.width)
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            Text {
              width: parent.width
              textFormat: Text.PlainText
              text: strings.t("panel.title", "System Performance")
              color: root.bar.foreground
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.title
              font.bold: true
              elide: Text.ElideRight
            }

            // Processor and graphics, styled like the Display panel's specs line.
            Text {
              width: parent.width
              visible: text !== ""
              textFormat: Text.PlainText
              text: root.hardware
              color: Qt.darker(root.bar.foreground, 1.4)
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              font.letterSpacing: 1.2
              elide: Text.ElideRight
            }
          }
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
          animationDuration: Style.duration(400)
        }
      }
    }
  }
}
