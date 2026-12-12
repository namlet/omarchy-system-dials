import QtQuick
import QtTest
import "../components"

Item {
  width: 400
  height: 100

  PanelHeader {
    id: header
    width: 320
    glyph: "G"
    title: "System Performance"
    subtitle: "Ryzen 5 5500U · Radeon Graphics"
    color: "#ffffff"
  }

  TestCase {
    name: "PanelHeader"
    when: windowShown

    function test_title_and_subtitle_sit_beside_the_glyph() {
      var glyph = findChild(header, "glyph")
      var title = findChild(header, "title")
      var subtitle = findChild(header, "subtitle")
      compare(title.text, "System Performance")
      compare(subtitle.text, "Ryzen 5 5500U · Radeon Graphics")
      verify(title.mapToItem(header, 0, 0).x > glyph.width)
      verify(subtitle.mapToItem(header, 0, 0).y > title.mapToItem(header, 0, 0).y)
    }

    function test_subtitle_is_dimmer_and_hidden_when_empty() {
      var subtitle = findChild(header, "subtitle")
      verify(subtitle.color.hslLightness < findChild(header, "title").color.hslLightness)
      header.subtitle = ""
      verify(!subtitle.visible)
      header.subtitle = "Ryzen 5 5500U · Radeon Graphics"
    }

    function test_markup_shows_as_text() {
      header.subtitle = "<b>bold</b>"
      compare(findChild(header, "subtitle").textFormat, Text.PlainText)
      header.subtitle = "Ryzen 5 5500U · Radeon Graphics"
    }
  }
}
