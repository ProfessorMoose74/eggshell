import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../themes"

// This component is the main promotional banner for Elemental Genius.

Rectangle {
    id: promoRoot
    implicitHeight: 120
    color: Qt.rgba(theme.accentColor.r, theme.accentColor.g, theme.accentColor.b, 0.1)
    radius: theme.borderRadius

    RowLayout {
        anchors.fill: parent
        anchors.margins: 15
        
        Label {
            Layout.fillWidth: true
            text: "<b>Launch Elemental Genius</b><br>Begin your journey into phonemic awareness with Professor Al, Ella, and Gus."
            wrapMode: Text.WordWrap
            color: theme.textColor
            font.pixelSize: 14
        }
        
        Button {
            text: "Start Trial"
            highlighted: true
            // This now calls the C++ backend to launch the application
            onClicked: {
                appLauncher.launch("elemental-genius");
            }
        }
    }
}