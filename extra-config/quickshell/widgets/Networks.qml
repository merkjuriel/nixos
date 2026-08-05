import QtQuick
import Quickshell.Networking

import qs
import qs.singletons

Text {
  required property int size

  // Directly access the time property from the Time singleton
  text: Time.time

  color: Colors.text
  font.pixelSize: size
}
