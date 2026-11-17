import QtQuick
import qs.services

// Chrome only: background, hover tint, click, padding. Put any children inside.
Rectangle {
  id: root
  default property alias content: inner.data
  property alias spacing: inner.spacing
  property int hPadding: 6
  property color baseColor: "transparent"
  readonly property alias hovered: mouse.containsMouse
  signal clicked(int button)

  implicitHeight: 26
  implicitWidth: Math.max(implicitHeight, inner.implicitWidth + hPadding * 2)
  radius: Theme.boxRadius

  color: {
    if (!mouse.containsMouse) {
      return baseColor;
    }
    if (baseColor.a === 0) {
      return Qt.alpha(Theme.accent, 0.2);
    }
    return Qt.tint(baseColor, Qt.alpha("white", 0.15));  // brighten whatever is set
  }

  Behavior on color {
    ColorAnimation {
      duration: 120
    }
  }

  Row {
    id: inner
    anchors.centerIn: parent
    spacing: 4
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onClicked: event => root.clicked(event.button)
  }
}
