import QtQuick
import QtQuick.Shapes

// A round dial: a 270° track with an arc filled to `value` percent, the
// value in the middle and a label underneath. Plain QtQuick, so it loads headless.
Item {
  id: root

  property real value: 0
  property string valueText: Math.round(value) + "%"
  property string label: ""
  property string detail: ""
  property color color: "#7aa2f7"
  property color trackColor: "#30ffffff"
  property color textColor: "white"
  property color mutedColor: "gray"
  property string fontFamily: "monospace"
  property int valuePixelSize: 18
  property int labelPixelSize: 12
  property int detailPixelSize: 10
  property int animationDuration: 400

  readonly property real shownValue: Math.max(0, Math.min(100, value))
  readonly property real thickness: Math.max(4, dial.width * 0.09)
  property real animatedValue: shownValue
  Behavior on animatedValue { NumberAnimation { duration: root.animationDuration; easing.type: Easing.OutCubic } }

  implicitWidth: 120
  implicitHeight: dial.height + (detail ? detailText.implicitHeight + 2 : 0)

  Item {
    id: dial
    width: root.width
    height: root.width
    anchors.horizontalCenter: parent.horizontalCenter

    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        strokeColor: root.trackColor
        strokeWidth: root.thickness
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
          centerX: dial.width / 2; centerY: dial.height / 2
          radiusX: (dial.width - root.thickness) / 2; radiusY: radiusX
          startAngle: 135; sweepAngle: 270
        }
      }

      ShapePath {
        strokeColor: root.color
        strokeWidth: root.thickness
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
          centerX: dial.width / 2; centerY: dial.height / 2
          radiusX: (dial.width - root.thickness) / 2; radiusY: radiusX
          startAngle: 135; sweepAngle: 270 * root.animatedValue / 100
        }
      }
    }

    Text {
      id: valueLabel
      anchors.centerIn: parent
      width: parent.width - root.thickness * 4
      horizontalAlignment: Text.AlignHCenter
      textFormat: Text.PlainText
      text: root.valueText
      color: root.textColor
      font.family: root.fontFamily
      font.pixelSize: root.valuePixelSize
      font.bold: true
      fontSizeMode: Text.HorizontalFit
      minimumPixelSize: 8
    }
  }

  Text {
    id: labelText
    // Sits in the open gap at the bottom of the arc.
    anchors.bottom: dial.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    text: root.label
    color: root.textColor
    font.family: root.fontFamily
    font.pixelSize: root.labelPixelSize
  }

  Text {
    id: detailText
    anchors.top: dial.bottom
    anchors.topMargin: 2
    anchors.horizontalCenter: parent.horizontalCenter
    width: root.width
    horizontalAlignment: Text.AlignHCenter
    elide: Text.ElideRight
    visible: root.detail !== ""
    textFormat: Text.PlainText
    text: root.detail
    color: root.mutedColor
    font.family: root.fontFamily
    font.pixelSize: root.detailPixelSize
  }
}
