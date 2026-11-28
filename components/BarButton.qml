import QtQuick
import QtQuick.Layouts
import qs.services

// Chrome only: background, hover tint, click, padding. Put any children inside.
Rectangle {
  id: root
  default property alias content: inner.data
  property alias spacing: inner.spacing
  property int hPadding: 6
  property color baseColor: "transparent"
  readonly property alias hovered: mouse.containsMouse
  property int contentAlign: Qt.AlignHCenter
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

  RowLayout {
    id: inner
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: root.contentAlign === Qt.AlignLeft ? parent.left : undefined
    anchors.right: root.contentAlign === Qt.AlignRight ? parent.right : undefined
    anchors.horizontalCenter: root.contentAlign === Qt.AlignHCenter ? parent.horizontalCenter : undefined
    anchors.leftMargin: root.hPadding
    anchors.rightMargin: root.hPadding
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
