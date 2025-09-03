import QtQuick
import QtQuick.Controls
import QtQuick.Window
import Qt5Compat.GraphicalEffects
import "components"
import "themes"

ApplicationWindow {
    id: mainWindow
    width: 1280
    height: 720
    visible: true
    title: "EGGSHELL Desktop Environment"
    
    // Modern Android-inspired desktop with VR/AR capabilities
    flags: Qt.Window | Qt.WindowFullscreenButtonHint | Qt.WindowMinimizeButtonHint | Qt.WindowCloseButtonHint

    // Global theme reference
    property alias theme: AndroidMaterialTheme

    // Current state properties
    property bool wallpaperSettingsOpen: false
    property bool vrArModeActive: false
    property string currentMode: "desktop" // desktop, vr, ar
    property real scaleFactor: 1.0

    // Load singleton theme
    AndroidMaterialTheme {
        id: AndroidMaterialTheme
    }

    // Main background with dynamic wallpapers
    WallpaperManager {
        id: wallpaperManager
        anchors.fill: parent
        currentWallpaper: "gradient_aurora" // Default to animated aurora
        animatedWallpapers: true
    }

    // Main desktop interface
    AndroidHomeScreen {
        id: homeScreen
        anchors.fill: parent
        visible: currentMode === "desktop"
        
        // Handle app launching
        onLaunchElementalGenius: {
            console.log("Launching Elemental Genius...")
            // Integration with existing backend
            Qt.createQmlObject(`
                import QtQuick
                Timer {
                    interval: 100
                    running: true
                    onTriggered: {
                        console.log("Starting Elemental Genius backend...")
                        // TODO: Launch backend process
                    }
                }
            `, mainWindow)
        }
    }

    // Accessibility visual indicators overlay
    AccessibilityVisualIndicator {
        id: accessibilityOverlay
        anchors.fill: parent
        z: 1000
    }

    // VR/AR Integration layer
    VRARIntegration {
        id: vrArIntegration
        anchors.fill: parent
        z: 900
        
        onVrModeChanged: function(enabled) {
            currentMode = enabled ? "vr" : "desktop"
            vrArModeActive = enabled
        }
        
        onArModeChanged: function(enabled) {
            currentMode = enabled ? "ar" : "desktop"
            vrArModeActive = enabled
        }
    }

    // Quick settings panel (swipe down from top)
    Rectangle {
        id: quickSettingsPanel
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: quickSettingsPanelOpen ? 300 : 0
        color: Qt.rgba(0, 0, 0, 0.9)
        z: 800
        
        property bool quickSettingsPanelOpen: false
        
        Behavior on height {
            PropertyAnimation {
                duration: 300
                easing.type: Easing.OutQuart
            }
        }
        
        // Quick settings content
        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20
            visible: parent.height > 50
            
            // Title
            Text {
                text: "Quick Settings"
                font.pixelSize: 24
                font.weight: Font.Bold
                color: "white"
            }
            
            // Settings grid
            Grid {
                width: parent.width
                columns: 3
                spacing: 15
                
                // Wallpaper settings
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "🎨"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "Wallpapers"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            wallpaperSettingsOpen = true
                            showWallpaperSelector()
                        }
                    }
                }
                
                // VR Mode toggle
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: currentMode === "vr" ? Qt.rgba(0, 0.9, 0.4, 0.3) : Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "🥽"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "VR Mode"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (currentMode === "vr") {
                                vrArIntegration.exitVRMode()
                            } else {
                                vrArIntegration.enterVRMode()
                            }
                            quickSettingsPanel.quickSettingsPanelOpen = false
                        }
                    }
                }
                
                // AR Mode toggle
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: currentMode === "ar" ? Qt.rgba(0, 0.9, 0.4, 0.3) : Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "📱"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "AR Mode"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (currentMode === "ar") {
                                vrArIntegration.exitARMode()
                            } else {
                                vrArIntegration.enterARMode()
                            }
                            quickSettingsPanel.quickSettingsPanelOpen = false
                        }
                    }
                }
                
                // Accessibility settings
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "♿"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "Accessibility"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            showAccessibilitySettings()
                            quickSettingsPanel.quickSettingsPanelOpen = false
                        }
                    }
                }
                
                // Voice Control
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "🎤"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "Voice"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            showVoiceSettings()
                            quickSettingsPanel.quickSettingsPanelOpen = false
                        }
                    }
                }
                
                // Brightness control
                Rectangle {
                    width: 100
                    height: 80
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.1)
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        
                        Text {
                            text: "☀️"
                            font.pixelSize: 24
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        Text {
                            text: "Brightness"
                            font.pixelSize: 10
                            color: "white"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            showBrightnessControl()
                            quickSettingsPanel.quickSettingsPanelOpen = false
                        }
                    }
                }
            }
        }
    }

    // Wallpaper selector dialog
    Rectangle {
        id: wallpaperDialog
        anchors.centerIn: parent
        width: 600
        height: 500
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.9)
        visible: wallpaperSettingsOpen
        z: 1200
        
        // Glassmorphism effect
        FastBlur {
            anchors.fill: parent
            source: wallpaperManager
            radius: 32
            
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.3)
                radius: parent.parent.radius
            }
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 20
            
            Row {
                width: parent.width
                
                Text {
                    text: "🎨 Choose Wallpaper"
                    font.pixelSize: 24
                    font.weight: Font.Bold
                    color: "white"
                }
                
                Rectangle {
                    anchors.right: parent.right
                    width: 40
                    height: 40
                    radius: 20
                    color: Qt.rgba(1, 1, 1, 0.2)
                    
                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: "white"
                        font.pixelSize: 18
                        font.weight: Font.Bold
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: wallpaperSettingsOpen = false
                    }
                }
            }
            
            ScrollView {
                width: parent.width
                height: parent.height - 100
                
                GridView {
                    cellWidth: 120
                    cellHeight: 100
                    model: wallpaperManager.getAllWallpapers()
                    
                    delegate: Rectangle {
                        width: 110
                        height: 90
                        radius: 12
                        color: wallpaperManager.getCurrentWallpaperColors()[0] || "#2196F3"
                        
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: wallpaperManager.getCurrentWallpaperColors()[0] || "#2196F3" }
                            GradientStop { position: 1.0; color: wallpaperManager.getCurrentWallpaperColors()[1] || "#42A5F5" }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.preview || "🎨"
                            font.pixelSize: 24
                        }
                        
                        Text {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottomMargin: 5
                            text: modelData.name || "Wallpaper"
                            color: "white"
                            font.pixelSize: 8
                            font.weight: Font.Medium
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                wallpaperManager.setWallpaper(modelData.id)
                                wallpaperSettingsOpen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // Top edge swipe detector
    MouseArea {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 10
        z: 500
        
        property real startY: 0
        
        onPressed: {
            startY = mouseY
        }
        
        onPositionChanged: {
            if (mouseY - startY > 50 && !quickSettingsPanel.quickSettingsPanelOpen) {
                quickSettingsPanel.quickSettingsPanelOpen = true
            }
        }
    }

    // Click outside to close quick settings
    MouseArea {
        anchors.fill: parent
        enabled: quickSettingsPanel.quickSettingsPanelOpen
        z: 750
        
        onClicked: {
            quickSettingsPanel.quickSettingsPanelOpen = false
        }
    }

    // Modern effects integration
    ModernUIEffects {
        id: modernEffects
    }

    // Global functions
    function showWallpaperSelector() {
        console.log("Showing wallpaper selector")
    }

    function showAccessibilitySettings() {
        console.log("Showing accessibility settings")
        
        // Demo: Show visual sound indicator
        accessibilityOverlay.showSoundVisualization({
            soundType: "notification",
            intensity: "medium", 
            visualType: "pulse",
            color: "#4CAF50",
            description: "Accessibility settings opened",
            duration: 2000
        })
    }

    function showVoiceSettings() {
        console.log("Showing voice settings")
    }

    function showBrightnessControl() {
        console.log("Showing brightness control")
        
        // Create modern brightness slider
        var slider = modernEffects.createProgressBar(mainWindow, 300, 0.7, "#FF9800")
    }

    function createNotification(message, type) {
        modernEffects.createToast(mainWindow, message, type || "info", 3000)
    }

    // Keyboard shortcuts
    Shortcut {
        sequence: "F11"
        onActivated: {
            if (mainWindow.visibility === Window.FullScreen) {
                mainWindow.showNormal()
            } else {
                mainWindow.showFullScreen()
            }
        }
    }

    Shortcut {
        sequence: "Alt+Tab"
        onActivated: {
            // Show recent apps (Android style)
            console.log("Show recent apps")
        }
    }

    Shortcut {
        sequence: "Ctrl+Shift+V"
        onActivated: {
            if (vrArIntegration.vrSupported) {
                if (currentMode === "vr") {
                    vrArIntegration.exitVRMode()
                } else {
                    vrArIntegration.enterVRMode()
                }
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+Shift+A"
        onActivated: {
            if (vrArIntegration.arSupported) {
                if (currentMode === "ar") {
                    vrArIntegration.exitARMode()
                } else {
                    vrArIntegration.enterARMode()
                }
            }
        }
    }

    // Global voice commands
    Connections {
        target: homeScreen
        
        function onVoiceCommandReceived(command) {
            console.log("Global voice command:", command)
            
            if (command.includes("wallpaper") || command.includes("background")) {
                wallpaperSettingsOpen = true
                createNotification("Opening wallpaper settings", "info")
            } else if (command.includes("vr mode")) {
                if (vrArIntegration.vrSupported) {
                    vrArIntegration.enterVRMode()
                    createNotification("Entering VR mode", "success")
                }
            } else if (command.includes("ar mode")) {
                if (vrArIntegration.arSupported) {
                    vrArIntegration.enterARMode()
                    createNotification("Entering AR mode", "success")
                }
            } else if (command.includes("settings")) {
                quickSettingsPanel.quickSettingsPanelOpen = true
                createNotification("Opening quick settings", "info")
            }
        }
    }

    Component.onCompleted: {
        console.log("EGGSHELL Desktop Environment started")
        console.log("Theme loaded:", theme ? "✓" : "✗")
        console.log("VR Support:", vrArIntegration.vrSupported ? "✓" : "✗")
        console.log("AR Support:", vrArIntegration.arSupported ? "✓" : "✗")
        
        // Welcome notification
        Qt.callLater(function() {
            createNotification("Welcome to EGGSHELL! 🥚✨", "success")
        })
        
        // Auto-adjust brightness for time of day
        wallpaperManager.adjustForTimeOfDay()
    }
}