import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.components
import qs.services

Item {
  id: root
  implicitHeight: row.implicitHeight
  implicitWidth: row.implicitWidth

  Row {
    id: row
    spacing: 2
    Repeater {
      model: SystemTray.items

      delegate: ImageButton {
        id: btn
        required property var modelData
        source: modelData.icon

        QsMenuAnchor {
          id: menu
          menu: btn.modelData.menu
          anchor.item: btn
          anchor.edges: Edges.Bottom
          anchor.gravity: Edges.Bottom
        }

        onClicked: button => {
          if (button === Qt.RightButton || modelData.onlyMenu) {
            if (modelData.hasMenu) {
              menu.open();
            }
            return;
          }
          if (button === Qt.MiddleButton) {
            modelData.secondaryActivate();
            return;
          }
          modelData.activate();
        }
      }
    }
  }
}
