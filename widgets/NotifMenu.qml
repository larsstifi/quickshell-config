import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.components
import qs.services

IconButton {
  id: root

  property bool unread: Notifs.count > 0

  icon: {
    if (root.unread){
      if(Notifs.dnd){
        return "\uec09";
      } else {
        return "\ueb9a";
      }
    } else {
      if (Notifs.dnd){
        return "\uec08";
      } else {
        return "\ueaa2";
      }
    }
    root.unread ? "\udb83\ude81" : "\udb80\udc9c"
  }

  iconColor: root.unread ? Theme.info : Theme.accent

  onClicked: Notifs.dnd = !Notifs.dnd

  BarPopup {
    trigger: root

    ColumnLayout {
      spacing: 2
      Repeater {
        model: Notifs.list

        delegate: NotifCard {
          required property Notification modelData
          n: modelData
          onCloseClicked: Notifs.dismiss(modelData)
        }
      }
    }
  }
}
