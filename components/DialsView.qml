import QtQuick
import "../Model.js" as Model

// The panel's content: CPU, memory, disk activity and network dials in a 2×2
// grid, with how full the disk is as a bar underneath. Takes Model.readings()
// and already-themed colors; `t` translates (the panel passes its strings.t).
Item {
  id: root

  property var readings: null
  property var t: function(key, fallback) { return fallback }

  property color accent: "#7aa2f7"
  property color warning: "#e0af68"
  property color urgent: "#f7768e"
  property color trackColor: "#30ffffff"
  property color textColor: "white"
  property color mutedColor: "gray"
  property string fontFamily: "monospace"
  property int spacing: 16
  property int valuePixelSize: 18
  property int labelPixelSize: 12
  property int detailPixelSize: 10
  // The dials' details are long ("R 1.50 MB/s · W 0 B/s") in a narrow column,
  // so they can sit smaller than the disk bar's.
  property int dialDetailPixelSize: detailPixelSize
  property int animationDuration: 400

  readonly property real dialSize: Math.floor((width - spacing) / 2)
  readonly property var r: readings || ({})
  readonly property var mem: r.memory || null
  readonly property var space: r.space || null
  readonly property var rates: r.diskRates || ({ read: 0, write: 0 })
  readonly property var net: r.net || ({ down: 0, up: 0 })

  function levelColor(percent) {
    var level = Model.level(percent)
    return level === "urgent" ? urgent : level === "warning" ? warning : accent
  }

  implicitWidth: 320
  implicitHeight: grid.height + spacing + spaceBar.implicitHeight

  Grid {
    id: grid
    objectName: "grid"
    columns: 2
    columnSpacing: root.spacing
    rowSpacing: root.spacing

    Gauge {
      objectName: "cpu"
      width: root.dialSize
      value: root.r.cpu || 0
      label: root.t("dial.cpu", "CPU")
      color: root.levelColor(value)
      trackColor: root.trackColor; textColor: root.textColor; mutedColor: root.mutedColor
      fontFamily: root.fontFamily; animationDuration: root.animationDuration
      valuePixelSize: root.valuePixelSize; labelPixelSize: root.labelPixelSize; detailPixelSize: root.dialDetailPixelSize
    }

    Gauge {
      objectName: "memory"
      width: root.dialSize
      value: root.mem ? root.mem.percent : 0
      label: root.t("dial.memory", "Memory")
      detail: root.mem ? root.t("detail.ofTotal", "%1 of %2").arg(Model.formatBytes(root.mem.used)).arg(Model.formatBytes(root.mem.total)) : ""
      color: root.levelColor(value)
      trackColor: root.trackColor; textColor: root.textColor; mutedColor: root.mutedColor
      fontFamily: root.fontFamily; animationDuration: root.animationDuration
      valuePixelSize: root.valuePixelSize; labelPixelSize: root.labelPixelSize; detailPixelSize: root.dialDetailPixelSize
    }

    Gauge {
      objectName: "diskActivity"
      width: root.dialSize
      value: root.r.diskBusy || 0
      label: root.t("dial.diskActivity", "Disk activity")
      detail: root.t("detail.readWrite", "R %1 · W %2").arg(Model.formatDiskRate(root.rates.read)).arg(Model.formatDiskRate(root.rates.write))
      color: root.levelColor(value)
      trackColor: root.trackColor; textColor: root.textColor; mutedColor: root.mutedColor
      fontFamily: root.fontFamily; animationDuration: root.animationDuration
      valuePixelSize: root.valuePixelSize; labelPixelSize: root.labelPixelSize; detailPixelSize: root.dialDetailPixelSize
    }

    Gauge {
      objectName: "network"
      width: root.dialSize
      value: root.r.netPercent || 0
      // Network has no natural 100%: the middle shows the total rate, the
      // detail the two directions, and the arc fills against an auto scale.
      valueText: Model.formatRate(root.net.down + root.net.up)
      label: root.t("dial.network", "Network")
      detail: root.t("detail.downUp", "↓ %1 ↑ %2").arg(Model.formatRate(root.net.down)).arg(Model.formatRate(root.net.up))
      color: root.accent
      trackColor: root.trackColor; textColor: root.textColor; mutedColor: root.mutedColor
      fontFamily: root.fontFamily; animationDuration: root.animationDuration
      valuePixelSize: root.valuePixelSize; labelPixelSize: root.labelPixelSize; detailPixelSize: root.dialDetailPixelSize
    }
  }

  FillBar {
    id: spaceBar
    objectName: "diskSpace"
    anchors.top: grid.bottom
    anchors.topMargin: root.spacing
    width: root.width
    value: root.space ? root.space.percent : 0
    label: root.t("bar.diskSpace", "Disk space")
    detail: root.space ? root.t("detail.usedOfTotal", "%1 used of %2").arg(Model.formatBytes(root.space.used)).arg(Model.formatBytes(root.space.total)) : ""
    color: root.levelColor(value)
    trackColor: root.trackColor; textColor: root.textColor; mutedColor: root.mutedColor
    fontFamily: root.fontFamily; animationDuration: root.animationDuration
    labelPixelSize: root.labelPixelSize; detailPixelSize: root.detailPixelSize
  }
}
