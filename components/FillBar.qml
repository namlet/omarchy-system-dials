import QtQuick

// A labelled horizontal bar filled to `value` percent: how full something is.
Item {
  id: root

  property real value: 0
  property string label: ""
  property string valueText: Math.round(value) + "%"
  property string detail: ""
  property color color: "#7aa2f7"
  property color trackColor: "#30ffffff"
  property color textColor: "white"
  property color mutedColor: "gray"
  property string fontFamily: "monospace"
  property int labelPixelSize: 12
  property int detailPixelSize: 10
  property int barHeight: 10
  property int animationDuration: 400

  readonly property real shownValue: Math.max(0, Math.min(100, value))
  property real animatedValue: shownValue
  Behavior on animatedValue { NumberAnimation { duration: root.animationDuration; easing.type: Easing.OutCubic } }

  implicitWidth: 240
  implicitHeight: header.implicitHeight + 6 + barHeight + (detail ? 4 + detailText.implicitHeight : 0)

  Item {
    id: header
    width: parent.width
    implicitHeight: Math.max(labelText.implicitHeight, valueLabel.implicitHeight)

    Text {
      id: labelText
      anchors.left: parent.left
      textFormat: Text.PlainText
      text: root.label
      color: root.textColor
      font.family: root.fontFamily
      font.pixelSize: root.labelPixelSize
    }

    Text {
      id: valueLabel
      anchors.right: parent.right
      textFormat: Text.PlainText
      text: root.valueText
      color: root.textColor
      font.family: root.fontFamily
      font.pixelSize: root.labelPixelSize
      font.bold: true
    }
  }

  Rectangle {
    id: track
    anchors.top: header.bottom
    anchors.topMargin: 6
    width: parent.width
    height: root.barHeight
    radius: height / 2
    color: root.trackColor

    Rectangle {
      id: fill
      width: parent.width * root.animatedValue / 100
      height: parent.height
      radius: parent.radius
      color: root.color
    }
  }

  Text {
    id: detailText
    anchors.top: track.bottom
    anchors.topMargin: 4
    width: parent.width
    elide: Text.ElideRight
    visible: root.detail !== ""
    textFormat: Text.PlainText
    text: root.detail
    color: root.mutedColor
    font.family: root.fontFamily
    font.pixelSize: root.detailPixelSize
  }
}
