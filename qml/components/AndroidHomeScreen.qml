import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../themes"

Rectangle {
    id: homeScreen
    anchors.fill: parent
    color: theme.backgroundColor

    // Properties
    property int currentPage: 0
    property int maxPages: Math.ceil(appModel.count / 20) // 20 apps per page (4x5 grid)
    property bool isSearchMode: false
    property string searchQuery: ""

    // App data model
    ListModel {
        id: appModel
        Component.onCompleted: {
            // Sample apps - replace with actual system apps
            append({
                "name": "Elemental Genius",
                "icon": "🧠",
                "description": "Educational Learning Platform",
                "category": "education",
                "color": "#2196F3"
            })
            append({
                "name": "File Manager",
                "icon": "📁", 
                "description": "Browse your files",
                "category": "system",
                "color": "#FF9800"
            })
            append({
                "name": "Settings",
                "icon": "⚙️",
                "description": "System preferences",
                "category": "system", 
                "color": "#607D8B"
            })
            append({
                "name": "Web Browser",
                "icon": "🌐",
                "description": "Browse the internet",
                "category": "internet",
                "color": "#4CAF50"
            })
            append({
                "name": "Calculator",
                "icon": "🔢",
                "description": "Perform calculations",
                "category": "utilities",
                "color": "#9C27B0"
            })
            append({
                "name": "Camera",
                "icon": "📷",
                "description": "Take photos and videos",
                "category": "media",
                "color": "#E91E63"
            })
            append({
                "name": "Music Player",
                "icon": "🎵",
                "description": "Play your music",
                "category": "media", 
                "color": "#F44336"
            })
            append({
                "name": "Text Editor",
                "icon": "📝",
                "description": "Create and edit documents",
                "category": "productivity",
                "color": "#00BCD4"
            })
            append({
                "name": "Games",
                "icon": "🎮",
                "description": "Educational games",
                "category": "games",
                "color": "#8BC34A"
            })
            append({
                "name": "Art Studio",
                "icon": "🎨",
                "description": "Create digital art",
                "category": "creativity",
                "color": "#FF5722"
            })
        }
    }

    // Background gradient
    LinearGradient {
        anchors.fill: parent
        start: Qt.point(0, 0)
        end: Qt.point(0, parent.height)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.lighter(theme.backgroundColor, 1.1) }
            GradientStop { position: 1.0; color: Qt.darker(theme.backgroundColor, 1.1) }
        }
    }

    // Status bar area
    Rectangle {
        id: statusBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 40
        color: Qt.rgba(0, 0, 0, 0.1)

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 15

            Text {
                text: Qt.formatDateTime(new Date(), "hh:mm")
                color: theme.textColor
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Text {
                text: "🔊"
                color: theme.textColor
                font.pixelSize: 14
            }

            Text {
                text: "📶"
                color: theme.textColor
                font.pixelSize: 14
            }

            Text {
                text: "🔋"
                color: theme.textColor
                font.pixelSize: 14
            }
        }
    }

    // Quick access toolbar
    Rectangle {
        id: quickAccess
        anchors.top: statusBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        color: "transparent"

        Row {
            anchors.centerIn: parent
            spacing: 20

            // Voice control button
            VoiceControl {
                width: 60
                height: 60
                onVoiceCommandReceived: function(command) {
                    handleVoiceCommand(command)
                }
            }

            // Search button
            Rectangle {
                width: 60
                height: 60
                radius: 30
                color: theme.primaryColor
                
                Text {
                    anchors.centerIn: parent
                    text: "🔍"
                    font.pixelSize: 24
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        isSearchMode = !isSearchMode
                    }
                }
            }

            // Accessibility button
            Rectangle {
                width: 60
                height: 60
                radius: 30
                color: theme.accentColor

                Text {
                    anchors.centerIn: parent
                    text: "♿"
                    font.pixelSize: 24
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        // Toggle accessibility features
                        showAccessibilityPanel()
                    }
                }
            }
        }
    }

    // Search bar (shown when search mode is active)
    Rectangle {
        id: searchBar
        anchors.top: quickAccess.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        height: isSearchMode ? 50 : 0
        radius: 25
        color: theme.surfaceColor
        border.width: 2
        border.color: theme.primaryColor
        visible: height > 0

        Behavior on height {
            PropertyAnimation {
                duration: 300
                easing.type: Easing.OutQuart
            }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 20
            spacing: 15

            Text {
                text: "🔍"
                font.pixelSize: 20
                color: theme.textSecondary
            }

            TextField {
                id: searchField
                Layout.fillWidth: true
                width: parent.width - 60
                placeholderText: "Search apps..."
                font.pixelSize: 16
                color: theme.textColor
                background: Rectangle { color: "transparent" }
                
                onTextChanged: {
                    searchQuery = text
                    filterApps()
                }
            }
        }
    }

    // Main app grid area
    SwipeView {
        id: appPages
        anchors.top: isSearchMode ? searchBar.bottom : quickAccess.bottom
        anchors.topMargin: 20
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: navigationBar.top
        anchors.bottomMargin: 20
        currentIndex: currentPage

        onCurrentIndexChanged: {
            currentPage = currentIndex
        }

        // Generate pages dynamically based on app count
        Repeater {
            model: Math.max(1, Math.ceil(filteredAppModel.count / 20))
            
            Page {
                // App grid for each page
                GridView {
                    id: appGrid
                    anchors.fill: parent
                    anchors.margins: 20
                    cellWidth: (width - 60) / 4 // 4 columns with spacing
                    cellHeight: cellWidth + 40 // Extra space for app name
                    model: filteredAppModel
                    interactive: true

                    delegate: Rectangle {
                        width: appGrid.cellWidth - 10
                        height: appGrid.cellHeight - 10
                        radius: 20
                        color: Qt.rgba(0, 0, 0, 0.02)
                        border.width: 1
                        border.color: Qt.rgba(0, 0, 0, 0.1)

                        // App icon background
                        Rectangle {
                            id: iconBackground
                            anchors.top: parent.top
                            anchors.topMargin: 15
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width - 20
                            height: width
                            radius: width / 4
                            color: model.color || theme.primaryColor

                            // Drop shadow
                            layer.enabled: true
                            layer.effect: DropShadow {
                                horizontalOffset: 0
                                verticalOffset: 4
                                radius: 8
                                samples: 17
                                color: Qt.rgba(0, 0, 0, 0.2)
                            }

                            // App icon
                            Text {
                                anchors.centerIn: parent
                                text: model.icon || "📱"
                                font.pixelSize: parent.width * 0.4
                            }
                        }

                        // App name
                        Text {
                            anchors.top: iconBackground.bottom
                            anchors.topMargin: 10
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 5
                            text: model.name || "App"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: theme.textColor
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                        }

                        // Click/touch handling
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                launchApp(model.name)
                            }

                            // Visual press feedback
                            onPressedChanged: {
                                if (pressed) {
                                    parent.scale = 0.95
                                    parent.opacity = 0.8
                                } else {
                                    parent.scale = 1.0
                                    parent.opacity = 1.0
                                }
                            }
                        }

                        Behavior on scale {
                            PropertyAnimation {
                                duration: 100
                                easing.type: Easing.OutQuart
                            }
                        }

                        Behavior on opacity {
                            PropertyAnimation {
                                duration: 100
                            }
                        }
                    }
                }
            }
        }
    }

    // Page indicator dots
    Row {
        anchors.bottom: navigationBar.top
        anchors.bottomMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10
        visible: maxPages > 1

        Repeater {
            model: maxPages
            
            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: currentPage === index ? theme.primaryColor : theme.textSecondary
                opacity: currentPage === index ? 1.0 : 0.5

                Behavior on opacity {
                    PropertyAnimation { duration: 200 }
                }

                Behavior on color {
                    PropertyAnimation { duration: 200 }
                }
            }
        }
    }

    // Bottom navigation bar (Android-style)
    Rectangle {
        id: navigationBar
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        color: Qt.rgba(0, 0, 0, 0.9)
        
        Row {
            anchors.centerIn: parent
            spacing: parent.width / 4 - 30 // Distribute evenly

            // Back button
            Rectangle {
                width: 60
                height: 60
                radius: 30
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "◁"
                    font.pixelSize: 24
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        // Handle back navigation
                        handleBackPress()
                    }
                }
            }

            // Home button  
            Rectangle {
                width: 60
                height: 60
                radius: 30
                color: theme.primaryColor
                
                Text {
                    anchors.centerIn: parent
                    text: "⚬"
                    font.pixelSize: 28
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        // Go to home screen (current screen)
                        currentPage = 0
                        isSearchMode = false
                        searchQuery = ""
                    }
                }
            }

            // Recent apps button
            Rectangle {
                width: 60
                height: 60
                radius: 30
                color: "transparent"
                
                Text {
                    anchors.centerIn: parent
                    text: "▢"
                    font.pixelSize: 24
                    color: "white"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        // Show recent apps
                        showRecentApps()
                    }
                }
            }
        }
    }

    // Filtered app model for search
    ListModel {
        id: filteredAppModel
    }

    Component.onCompleted: {
        filterApps()
    }

    // Functions
    function filterApps() {
        filteredAppModel.clear()
        
        for (var i = 0; i < appModel.count; i++) {
            var app = appModel.get(i)
            if (searchQuery === "" || 
                app.name.toLowerCase().indexOf(searchQuery.toLowerCase()) !== -1 ||
                app.category.toLowerCase().indexOf(searchQuery.toLowerCase()) !== -1) {
                filteredAppModel.append(app)
            }
        }
    }

    function launchApp(appName) {
        console.log("Launching app:", appName)
        
        // Handle special apps
        if (appName === "Elemental Genius") {
            // Launch Elemental Genius with proper integration
            Qt.createQmlObject(
                'import QtQuick; Timer { interval: 100; running: true; onTriggered: parent.parent.launchElementalGenius() }',
                homeScreen
            )
        } else {
            // Launch other apps
            // TODO: Implement actual app launching
        }
    }

    function handleVoiceCommand(command) {
        console.log("Processing voice command:", command)
        
        command = command.toLowerCase().trim()
        
        if (command.includes("open apps") || command.includes("show apps")) {
            // Already on home screen
        } else if (command.includes("settings")) {
            launchApp("Settings")
        } else if (command.includes("elemental genius")) {
            launchApp("Elemental Genius")
        } else if (command.includes("search")) {
            isSearchMode = true
            searchField.focus = true
        } else if (command.includes("home")) {
            currentPage = 0
            isSearchMode = false
        }
    }

    function handleBackPress() {
        if (isSearchMode) {
            isSearchMode = false
            searchQuery = ""
            filterApps()
        } else if (currentPage > 0) {
            currentPage = 0
        }
    }

    function showRecentApps() {
        // TODO: Implement recent apps view
        console.log("Show recent apps")
    }

    function showAccessibilityPanel() {
        // TODO: Show accessibility settings panel
        console.log("Show accessibility panel")
    }

    signal launchElementalGenius()
}