import QtQuick
import QtQuick.Window
import "../components"

// The panel as it pops up from the bar, with made-up readings, outside the shell.
// Colors are Omarchy's Tokyo Night theme. Also makes the README's preview.png:
//   make preview              opens it in a window
//   make preview PNG=out.png  saves a picture instead
Window {
  id: root
  width: card.width + 48
  height: card.height + 48
  visible: true
  color: "#16161e"

  readonly property string pngPath: {
    const args = Qt.application.arguments
    const i = args.indexOf("--png")
    return i >= 0 && i + 1 < args.length ? args[i + 1] : ""
  }

  Item {
    id: shot
    anchors.fill: parent

    Rectangle {
      id: card
      anchors.centerIn: parent
      width: 372
      // Panel.qml lets the disk section sit 4px into the bottom padding.
      height: content.implicitHeight + 32 - 4
      color: "#1a1b26"
      border.color: "#7aa2f7"
      border.width: 2

      Column {
        id: content
        x: 16
        y: 16
        width: card.width - 32
        spacing: 14

        PanelHeader {
          width: parent.width
          glyph: "\u{F029A}"
          title: "System Performance"
          subtitle: "Ryzen 5 5500U · Radeon Graphics"
          color: "#c0caf5"
          fontFamily: "JetBrainsMono Nerd Font"
        }

        DialsView {
          width: parent.width
          animationDuration: 0
          fontFamily: "JetBrainsMono Nerd Font"
          accent: "#7aa2f7"
          warning: "#e0af68"
          urgent: "#f7768e"
          textColor: "#c0caf5"
          mutedColor: "#565f89"
          trackColor: "#24283b"
          // Panel.qml's Style.font tokens at the default 12px base size.
          valuePixelSize: 16
          labelPixelSize: 12
          detailPixelSize: 11
          dialDetailPixelSize: 10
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
      }
    }
  }

  Timer {
    interval: 300
    running: root.pngPath !== ""
    onTriggered: shot.grabToImage(function(result) {
      result.saveToFile(root.pngPath)
      Qt.quit()
    })
  }
}
