import QtQuick
import QtQuick.Window
import "../components"

// The panel's content with made-up readings, outside the shell:
//   make preview              opens it in a window
//   make preview PNG=out.png  saves a picture instead
Window {
  id: root
  width: 372
  height: 470
  visible: true
  color: "#1a1b26"

  readonly property string pngPath: {
    const args = Qt.application.arguments
    const i = args.indexOf("--png")
    return i >= 0 && i + 1 < args.length ? args[i + 1] : ""
  }

  DialsView {
    id: view
    x: 16
    y: 16
    width: root.width - 32
    animationDuration: 0
    textColor: "#c0caf5"
    mutedColor: "#565f89"
    trackColor: "#24283b"
    readings: ({
      cpu: 23,
      memory: { total: 16.4e9, used: 13.4e9, percent: 81.7 },
      diskBusy: 6,
      diskRates: { read: 1.2e6, write: 340e3 },
      space: { total: 478e9, used: 261e9, percent: 54.6 },
      net: { down: 4.8e6, up: 210e3 },
      netPercent: 50.1
    })
  }

  Timer {
    interval: 300
    running: root.pngPath !== ""
    onTriggered: view.grabToImage(function(result) {
      result.saveToFile(root.pngPath)
      Qt.quit()
    })
  }
}
