import QtQuick
import QtTest
import "../components"

Item {
  id: root
  width: 400
  height: 500

  DialsView {
    id: view
    width: 320
    animationDuration: 0
    accent: "#0000ff"
    warning: "#ffff00"
    urgent: "#ff0000"
  }

  TestCase {
    name: "DialsView"
    when: windowShown

    function find(name) { return findChild(view, name) }

    function test_empty_readings_show_zeroes() {
      view.readings = null
      compare(find("cpu").value, 0)
      compare(find("memory").detail, "")
      compare(find("diskSpace").detail, "")
      compare(find("network").valueText, "0 B/s")
    }

    function test_readings_fill_the_dials_and_bar() {
      view.readings = {
        cpu: 42,
        memory: { total: 16e9, used: 6.2e9, percent: 38.75 },
        diskBusy: 12,
        diskRates: { read: 1.5e6, write: 0 },
        space: { total: 478e9, used: 261e9, percent: 54.6 },
        net: { down: 2.5e6, up: 30e3 },
        netPercent: 25.3
      }
      compare(find("cpu").value, 42)
      compare(find("memory").detail, "6.20 GB of 16.0 GB")
      compare(find("diskActivity").detail, "R 1.50 MB/s · W 0.0 B/s")
      compare(find("network").valueText, "2.53 MB/s")
      compare(find("network").detail, "↓ 2.50 MB/s ↑ 30.0 KB/s")
      compare(find("diskSpace").value, 54.6)
      compare(find("diskSpace").detail, "261 GB used of 478 GB")
    }

    function test_idle_disk_shows_zero_point_zero() {
      view.readings = { diskRates: { read: 0, write: 2e6 } }
      compare(find("diskActivity").detail, "R 0.0 B/s · W 2.00 MB/s")
    }

    function test_busy_dials_change_color() {
      view.readings = { cpu: 50, memory: { total: 1, used: 0.8, percent: 80 }, diskBusy: 95, netPercent: 99 }
      compare(find("cpu").color, Qt.color("#0000ff"))
      compare(find("memory").color, Qt.color("#ffff00"))
      compare(find("diskActivity").color, Qt.color("#ff0000"))
      // Network is never a warning: a full pipe is fine.
      compare(find("network").color, Qt.color("#0000ff"))
    }

    function test_translations_are_used() {
      view.t = function(key, fallback) { return key === "dial.cpu" ? "Prozessor" : fallback }
      compare(find("cpu").label, "Prozessor")
      view.t = function(key, fallback) { return fallback }
    }

    function test_dial_details_size_apart_from_the_bar() {
      view.detailPixelSize = 11
      view.dialDetailPixelSize = 10
      for (const name of ["cpu", "memory", "diskActivity", "network"])
        compare(find(name).detailPixelSize, 10)
      compare(find("diskSpace").detailPixelSize, 11)
    }

    function test_two_dials_per_row_fit_the_width() {
      compare(find("cpu").width, 152)
      verify(view.implicitHeight > 2 * 152)
    }
  }
}
