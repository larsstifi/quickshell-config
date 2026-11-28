import Quickshell
import QtQuick
import Quickshell.Widgets
import QtQuick.Layouts

import Quickshell.Services.Notifications
import qs.components
import qs.services

WidgetBox {
  id: root
  required property Notification n
  property var cardWidth: 400
  property var cardHeight: 100
  property var contentHeight: cardHeight - root.padding * 2
  property var contentWidth: cardWidth - root.padding * 2
  implicitWidth: cardWidth
  implicitHeight: cardHeight
  signal closeClicked()

  Item {
    implicitWidth: root.contentWidth
    implicitHeight: root.contentHeight

    BarButton {
      id: content
      contentAlign: Qt.AlignLeft
      anchors.fill: parent
      onClicked: Notifs.focusSender(root.n)
      IconImage {
        implicitSize: root.contentHeight
        source: {
          if (root.n.image !== "") {
            return root.n.image;
          }
          if (root.n.appIcon !== "") {
            return Quickshell.iconPath(root.n.appIcon);
          }
          return "";
        }
      }
      ColumnLayout {
        id: textCol
        width: root.contentWidth - root.contentHeight - content.spacing * 2 - closeButton.implicitWidth
        spacing: 2

        Label {
          id: appLabel
          Layout.fillWidth: true
          text: root.n.appName
          elide: Text.ElideRight
        }
        Label {
          id: bodyLabel
          Layout.fillWidth: true
          text: root.n.body
          wrapMode: Text.Wrap
          elide: Text.ElideRight
          maximumLineCount: Math.max(1, Math.floor((root.contentHeight - appLabel.implicitHeight - textCol.spacing) / bodyMetrics.lineSpacing))

          FontMetrics {
            id: bodyMetrics
            font: bodyLabel.font
          }
        }
      }
    }
    IconButton {
      id: closeButton
      anchors.top: parent.top
      anchors.right: parent.right
      icon: "\uf00d"
      onClicked: root.closeClicked()
    }
  }
}
