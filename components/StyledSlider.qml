import QtQuick
import qs.services

Item {
  id: root
  property real value: 0          // 0..1, bind this
  property color fillColor: Theme.accent
  property color trackColor: Theme.muted
  property color knobColor: Theme.foreground
  property int trackHeight: 4
  property int knobSize: 10
  readonly property alias dragging: area.pressed
  signal moved(real value)
  signal released(real value)

  implicitWidth: 100
  implicitHeight: 26

  Rectangle {
    id: track
    x: root.knobSize / 2
    width: parent.width - root.knobSize
    height: root.trackHeight
    radius: height / 2
    anchors.verticalCenter: parent.verticalCenter
    color: root.trackColor

    Rectangle {
      id: fill
      width: parent.width * Math.max(0, Math.min(1, root.value))
      height: parent.height
      radius: parent.radius
      color: root.fillColor
    }

    Rectangle {
      x: fill.width - width / 2
      anchors.verticalCenter: parent.verticalCenter
      width: root.dragging ? root.knobSize + 2 : root.knobSize
      height: width
      radius: width / 2
      color: root.knobColor

      Behavior on width {
        NumberAnimation {
          duration: 100
        }
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor

    function emitFrom(mx) {
      root.moved(Math.max(0, Math.min(1, (mx - track.x) / track.width)));
    }

    onPressed: event => emitFrom(event.x)
    onPositionChanged: event => {
      if (pressed) {
        emitFrom(event.x);
      }
    }
    onReleased: event => root.released(Math.max(0, Math.min(1, (event.x - track.x) / track.width)))
  }
}
