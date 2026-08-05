pragma Singleton

import Quickshell
import QtQuick

Singleton {
  id: root
  readonly property string time: {
    Qt.formatDateTime(clock.date, "ddd yyyy-MM-dd hh:mm AP")
  }

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
}
