import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.services

Item {
  id: root
  default property alias content: row.data
  property int padding: 4
  property int depth: 3            // shadow offset
  property real radius: Theme.boxRadius
  property var color: Theme.backgroundDark

  implicitWidth: row.implicitWidth + padding * 2
  implicitHeight: row.implicitHeight + padding * 2

  // sunken background, slightly darker than the bar
  Rectangle {
    id: bg
    anchors.fill: parent
    radius: root.radius
    color: root.color
  }

  // inner shadow: blurred ring outside the edge, masked to the box
  Item {
    anchors.fill: bg
    layer.enabled: true
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: shapeMask
    }

    Rectangle {
      anchors.fill: parent
      anchors.margins: -8
      anchors.topMargin: -8 + root.depth
      anchors.bottomMargin: -8 - root.depth
      radius: root.radius + 8
      color: "transparent"
      border.width: 8 + root.depth
      border.color: Qt.alpha("black", 0.6)

      layer.enabled: true
      layer.effect: MultiEffect {
        blurEnabled: true
        blur: 1.0
        blurMax: 8
      }
    }
  }

  Rectangle {
    id: shapeMask
    anchors.fill: bg
    radius: root.radius
    visible: false
    layer.enabled: true
  }

  // faint lit bottom edge to sell the depth
  Rectangle {
    anchors.fill: bg
    radius: root.radius
    color: "transparent"
    border.width: 1
    border.color: Qt.alpha(Theme.foreground, 0.06)
  }

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 4
  }
}
