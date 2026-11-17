// Time.qml
pragma Singleton

import Quickshell
import QtQuick

Singleton {
  id: root
  // an expression can be broken across multiple lines using {}
  readonly property string time: Qt.formatDateTime(clock.date, "hh:mm:ss")
  readonly property string date: Qt.formatDateTime(clock.date, "dd.MM")

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }
}
