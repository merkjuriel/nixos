import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

Scope {
  Variants {
    model: Quickshell.screens;

    PanelWindow {
      id: root

      // The screen from the screens list will be injected into this property
      required property var modelData
      // We can then set the window's screen to the injected property
      screen: modelData

      color: "transparent"

      anchors {
        top: true
        left: true
        right: true
      }

      margins {
        top: Nums.barMargin
        left: Nums.barMargin
        right: Nums.barMargin
      }
      
      implicitHeight: wrapper.implicitHeight + (Nums.barMargin * 2)

      Rectangle {
        color: Colors.base
        radius: Nums.radius

        anchors.fill: parent

        MarginWrapperManager { margin: Nums.barMargin }

        RowLayout {
          id: wrapper
          implicitHeight: Nums.barWidgetHeight

          Layout.fillWidth: false
          Layout.alignment: Qt.AlignLeft


          BarWidget {
            Clock {
              size: Nums.barWidgetHeight
            }
          }


          BarWidget {
            Clock {
              size: Nums.barWidgetHeight
            }
          }

          Item { Layout.fillWidth: true }

        }
      }
    }
  }
}
