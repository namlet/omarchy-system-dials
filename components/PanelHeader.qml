import QtQuick

// The panel's hero, laid out like Omarchy's Display and Sound panels: a large
// glyph, the bold title beside it, and a small dimmed specs line under the title.
Item {
  id: root

  property string glyph: ""
  property string title: ""
  property string subtitle: ""
  property color color: "white"
  property string fontFamily: "monospace"
  property int glyphPixelSize: 24
  property int titlePixelSize: 14
  property int subtitlePixelSize: 10
  // Style.heroTitleInset(glyph width) in the shell; a plain gap here.
  property real titleInset: 10

  implicitWidth: 320
  implicitHeight: Math.max(glyphText.implicitHeight, labels.implicitHeight)

  Text {
    id: glyphText
    objectName: "glyph"
    textFormat: Text.PlainText
    text: root.glyph
    color: root.color
    font.family: root.fontFamily
    font.pixelSize: root.glyphPixelSize
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
  }

  Column {
    id: labels
    anchors.left: glyphText.right
    anchors.leftMargin: root.titleInset
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: 2

    Text {
      objectName: "title"
      width: parent.width
      textFormat: Text.PlainText
      text: root.title
      color: root.color
      font.family: root.fontFamily
      font.pixelSize: root.titlePixelSize
      font.bold: true
      elide: Text.ElideRight
    }

    Text {
      objectName: "subtitle"
      width: parent.width
      visible: text !== ""
      textFormat: Text.PlainText
      text: root.subtitle
      color: Qt.darker(root.color, 1.4)
      font.family: root.fontFamily
      font.pixelSize: root.subtitlePixelSize
      font.bold: true
      font.letterSpacing: 1.2
      elide: Text.ElideRight
    }
  }
}
