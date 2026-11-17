import QtQuick
import QtQuick.Controls
import qs.components
import qs.services

BarButton {
  id: root
  property Item bar

  Label { text: Time.time }

  BarPopup {
    trigger: root
    bar: root.bar ?? trigger.QsWindow.window?.contentItem ?? null

    Column {
      spacing: 6
      readonly property date now: new Date()

      Label {
        anchors.horizontalCenter: parent.horizontalCenter
        text: parent.now.toLocaleDateString(Qt.locale(), "MMMM yyyy")
        bold: true
      }

      DayOfWeekRow {
        width: grid.width
        locale: grid.locale
        delegate: Label {
          required property string shortName
          text: shortName
          color: Theme.muted
          horizontalAlignment: Text.AlignHCenter
        }
      }

      MonthGrid {
        id: grid
        width: 7 * 30
        month: parent.now.getMonth()
        year: parent.now.getFullYear()
        locale: Qt.locale()
        delegate: Label {
          required property var model
          text: model.day
          horizontalAlignment: Text.AlignHCenter
          bold: model.today
          color: model.today ? Theme.accent : Theme.foreground
          opacity: model.month === grid.month ? 1 : 0.3
        }
      }
    }
  }
}
