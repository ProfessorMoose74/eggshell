import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "../themes"

// Helyxium Universal VR Platform Integration
Rectangle {
    id: helyxiumBridge
    anchors.fill: parent
    color: "transparent"
    visible: false
    z: 1100

    // Properties
    property bool helyxiumConnected: false
    property var vrHardware: ({})
    property var vrPlatforms: ({})
    property string helyxiumStatus: "disconnected" // disconnected, connecting, connected, error
    property string selectedVRDevice: ""
    property string activeVRSession: ""

    // Helyxium Process Management
    property var helyxiumProcess: null
    property int helyxiumPort: 8888
    property string helyxiumHost: "localhost"

    // Educational VR Session Data
    property var educationalSessions: [
        {
            id: "elemental_genius_math",
            name: "Elemental Genius - Math VR",
            description: "Interactive 3D mathematical concepts",
            subject: "mathematics",
            ageRange: "6-16",
            duration: "15-45 minutes",
            requires: ["6dof_tracking"],
            recommends: ["hand_tracking"],
            thumbnail: "🧮"
        },
        {
            id: "elemental_genius_science",
            name: "Elemental Genius - Science Lab",
            description: "Virtual chemistry and physics experiments",
            subject: "science",
            ageRange: "8-18",
            duration: "20-60 minutes",
            requires: ["6dof_tracking", "room_scale"],
            recommends: ["hand_tracking", "passthrough"],
            thumbnail: "🔬"
        },
        {
            id: "elemental_genius_language",
            name: "Elemental Genius - Language World",
            description: "Immersive language learning environments",
            subject: "language",
            ageRange: "6-99",
            duration: "10-30 minutes",
            requires: ["6dof_tracking"],
            recommends: ["hand_tracking", "eye_tracking"],
            thumbnail: "🗣️"
        },
        {
            id: "history_timeline_vr",
            name: "Historical Timeline VR",
            description: "Walk through historical events and civilizations",
            subject: "history",
            ageRange: "10-18",
            duration: "30-90 minutes",
            requires: ["6dof_tracking", "room_scale"],
            recommends: ["passthrough"],
            thumbnail: "🏛️"
        },
        {
            id: "art_studio_3d",
            name: "3D Art Studio VR",
            description: "Create and sculpt in virtual 3D space",
            subject: "art",
            ageRange: "6-99",
            duration: "15-120 minutes",
            requires: ["6dof_tracking", "hand_tracking"],
            recommends: ["eye_tracking"],
            thumbnail: "🎨"
        }
    ]

    // Helyxium Connection Status Display
    Rectangle {
        id: statusIndicator
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 20
        width: 200
        height: 60
        radius: 12
        color: getStatusColor()
        visible: parent.visible

        Row {
            anchors.centerIn: parent
            spacing: 10

            Rectangle {
                width: 12
                height: 12
                radius: 6
                color: helyxiumConnected ? "#4CAF50" : "#F44336"

                PropertyAnimation on opacity {
                    from: 0.3
                    to: 1.0
                    duration: 1000
                    loops: Animation.Infinite
                    running: helyxiumStatus === "connecting"
                }
            }

            Text {
                text: getStatusText()
                color: "white"
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }

    // VR Hardware Status Panel
    Rectangle {
        id: hardwarePanel
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 20
        width: 350
        height: 250
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.8)
        visible: helyxiumConnected && parent.visible

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "🥽 VR Hardware Detected"
                font.pixelSize: 18
                font.weight: Font.Bold
                color: "#00E676"
            }

            ScrollView {
                width: parent.width
                height: 160
                
                Column {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: vrHardware.devices || []

                        Rectangle {
                            width: parent.width - 20
                            height: 50
                            radius: 8
                            color: Qt.rgba(1, 1, 1, 0.1)

                            Row {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: 15
                                spacing: 15

                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: modelData.is_connected ? "#4CAF50" : "#F44336"
                                }

                                Column {
                                    Text {
                                        text: modelData.name || "Unknown VR Device"
                                        color: "white"
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        text: `${modelData.manufacturer || "Unknown"} • ${modelData.connection_type || "USB"}`
                                        color: "#BBBBBB"
                                        font.pixelSize: 10
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 15
                                    width: 60
                                    height: 25
                                    radius: 12
                                    color: selectedVRDevice === modelData.name ? "#2196F3" : "transparent"
                                    border.width: 1
                                    border.color: "#2196F3"

                                    Text {
                                        anchors.centerIn: parent
                                        text: selectedVRDevice === modelData.name ? "Selected" : "Select"
                                        color: selectedVRDevice === modelData.name ? "white" : "#2196F3"
                                        font.pixelSize: 9
                                        font.weight: Font.Medium
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            selectedVRDevice = modelData.name
                                            console.log("Selected VR device:", modelData.name)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Educational VR Sessions Panel
    Rectangle {
        id: sessionsPanel
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 100
        anchors.rightMargin: 20
        anchors.bottomMargin: 20
        width: 400
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.85)
        visible: helyxiumConnected && selectedVRDevice !== "" && parent.visible

        Column {
            anchors.fill: parent
            anchors.margins: 25
            spacing: 20

            Row {
                width: parent.width

                Text {
                    text: "📚 Educational VR Sessions"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    color: "#00E676"
                }

                Rectangle {
                    anchors.right: parent.right
                    width: 30
                    height: 30
                    radius: 15
                    color: Qt.rgba(1, 1, 1, 0.1)

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: "white"
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: hideHelyxiumInterface()
                    }
                }
            }

            Text {
                text: `Ready for: ${selectedVRDevice}`
                font.pixelSize: 14
                color: "#BBBBBB"
                width: parent.width
                wrapMode: Text.WordWrap
            }

            ScrollView {
                width: parent.width
                height: parent.height - 100

                Column {
                    width: parent.width
                    spacing: 15

                    Repeater {
                        model: getCompatibleSessions()

                        Rectangle {
                            width: parent.width - 20
                            height: 120
                            radius: 12
                            color: Qt.rgba(1, 1, 1, 0.05)
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.1)

                            Column {
                                anchors.fill: parent
                                anchors.margins: 15
                                spacing: 10

                                Row {
                                    width: parent.width
                                    spacing: 12

                                    Text {
                                        text: modelData.thumbnail
                                        font.pixelSize: 24
                                    }

                                    Column {
                                        width: parent.width - 50
                                        spacing: 4

                                        Text {
                                            text: modelData.name
                                            color: "white"
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            width: parent.width
                                            wrapMode: Text.WordWrap
                                        }

                                        Text {
                                            text: modelData.description
                                            color: "#CCCCCC"
                                            font.pixelSize: 11
                                            width: parent.width
                                            wrapMode: Text.WordWrap
                                            maximumLineCount: 2
                                        }
                                    }
                                }

                                Row {
                                    width: parent.width
                                    spacing: 10

                                    Rectangle {
                                        width: 80
                                        height: 20
                                        radius: 10
                                        color: theme.getCategoryColor(modelData.subject)

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.subject.toUpperCase()
                                            color: "white"
                                            font.pixelSize: 8
                                            font.weight: Font.Bold
                                        }
                                    }

                                    Text {
                                        text: `Ages ${modelData.ageRange}`
                                        color: "#AAAAAA"
                                        font.pixelSize: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Rectangle {
                                        anchors.right: parent.right
                                        width: 80
                                        height: 30
                                        radius: 15
                                        color: "#2196F3"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "Launch VR"
                                            color: "white"
                                            font.pixelSize: 10
                                            font.weight: Font.Bold
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: launchVRSession(modelData.id)
                                        }
                                    }
                                }
                            }

                            // Hover effect
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.NoButton

                                onEntered: parent.color = Qt.rgba(1, 1, 1, 0.08)
                                onExited: parent.color = Qt.rgba(1, 1, 1, 0.05)
                            }
                        }
                    }
                }
            }
        }
    }

    // Active VR Session Overlay
    Rectangle {
        id: activeSessionOverlay
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.95)
        visible: activeVRSession !== ""

        Column {
            anchors.centerIn: parent
            spacing: 30

            Text {
                text: "🥽 VR SESSION ACTIVE"
                font.pixelSize: 32
                font.weight: Font.Bold
                color: "#00E676"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: getActiveSessionName()
                font.pixelSize: 20
                color: "white"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: `Device: ${selectedVRDevice}`
                font.pixelSize: 16
                color: "#BBBBBB"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20

                Rectangle {
                    width: 120
                    height: 40
                    radius: 20
                    color: "#F44336"

                    Text {
                        anchors.centerIn: parent
                        text: "End Session"
                        color: "white"
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: endVRSession()
                    }
                }

                Rectangle {
                    width: 120
                    height: 40
                    radius: 20
                    color: Qt.rgba(1, 1, 1, 0.1)
                    border.width: 1
                    border.color: "white"

                    Text {
                        anchors.centerIn: parent
                        text: "Session Info"
                        color: "white"
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: showSessionInfo()
                    }
                }
            }
        }
    }

    // WebSocket connection for Helyxium communication
    property var websocket: null

    // Functions
    function connectToHelyxium() {
        console.log("Connecting to Helyxium...")
        helyxiumStatus = "connecting"

        // Try to connect to Helyxium via WebSocket or HTTP API
        // For now, simulate the connection
        Qt.callLater(function() {
            simulateHelyxiumConnection()
        })
    }

    function simulateHelyxiumConnection() {
        // Simulate Helyxium hardware detection
        vrHardware = {
            devices_detected: 2,
            devices: [
                {
                    name: "Meta Quest 3",
                    manufacturer: "Meta",
                    type: "meta_quest_3",
                    is_connected: true,
                    connection_type: "usb",
                    capabilities: {
                        has_6dof: true,
                        has_hand_tracking: true,
                        has_passthrough: true,
                        has_wireless: true,
                        max_refresh_rate: 120,
                        resolution_per_eye: [2064, 2208]
                    }
                },
                {
                    name: "Valve Index",
                    manufacturer: "Valve",
                    type: "valve_index",
                    is_connected: false,
                    connection_type: "usb",
                    capabilities: {
                        has_6dof: true,
                        has_hand_tracking: false,
                        has_passthrough: false,
                        has_wireless: false,
                        max_refresh_rate: 144,
                        resolution_per_eye: [1440, 1600]
                    }
                }
            ],
            supported_features: ["6dof_tracking", "hand_tracking", "passthrough", "wireless", "room_scale"]
        }

        helyxiumConnected = true
        helyxiumStatus = "connected"
        console.log("Connected to Helyxium VR Bridge")
    }

    function disconnectFromHelyxium() {
        helyxiumConnected = false
        helyxiumStatus = "disconnected"
        selectedVRDevice = ""
        activeVRSession = ""
        console.log("Disconnected from Helyxium")
    }

    function getStatusColor() {
        switch (helyxiumStatus) {
            case "connected": return Qt.rgba(0.3, 0.9, 0.4, 0.8)
            case "connecting": return Qt.rgba(1.0, 0.6, 0.0, 0.8)
            case "error": return Qt.rgba(0.95, 0.26, 0.21, 0.8)
            default: return Qt.rgba(0.5, 0.5, 0.5, 0.8)
        }
    }

    function getStatusText() {
        switch (helyxiumStatus) {
            case "connected": return "Helyxium Connected"
            case "connecting": return "Connecting..."
            case "error": return "Connection Error"
            default: return "Helyxium Offline"
        }
    }

    function getCompatibleSessions() {
        if (!vrHardware.supported_features) {
            return []
        }

        return educationalSessions.filter(function(session) {
            // Check if all required features are supported
            return session.requires.every(function(feature) {
                return vrHardware.supported_features.includes(feature)
            })
        })
    }

    function launchVRSession(sessionId) {
        var session = educationalSessions.find(s => s.id === sessionId)
        if (!session) {
            console.error("Session not found:", sessionId)
            return
        }

        console.log("Launching VR session:", session.name)
        activeVRSession = sessionId

        // In real implementation, communicate with Helyxium to launch the session
        // For now, simulate the launch
        showVRSessionOverlay()
    }

    function endVRSession() {
        console.log("Ending VR session:", activeVRSession)
        activeVRSession = ""
        hideVRSessionOverlay()
    }

    function getActiveSessionName() {
        var session = educationalSessions.find(s => s.id === activeVRSession)
        return session ? session.name : "Unknown Session"
    }

    function showSessionInfo() {
        var session = educationalSessions.find(s => s.id === activeVRSession)
        if (session) {
            console.log("Session Info:", JSON.stringify(session, null, 2))
        }
    }

    function showHelyxiumInterface() {
        if (!helyxiumConnected) {
            connectToHelyxium()
        }
        visible = true
    }

    function hideHelyxiumInterface() {
        visible = false
    }

    function showVRSessionOverlay() {
        // Will be shown automatically when activeVRSession is set
    }

    function hideVRSessionOverlay() {
        // Will be hidden automatically when activeVRSession is cleared
    }

    function startHelyxiumProcess() {
        // In real implementation, start the Helyxium Python process
        console.log("Starting Helyxium process...")
        
        // For now, just simulate the startup
        Qt.callLater(connectToHelyxium)
    }

    function stopHelyxiumProcess() {
        // In real implementation, stop the Helyxium Python process
        console.log("Stopping Helyxium process...")
        disconnectFromHelyxium()
    }

    function checkVRReadiness() {
        if (!helyxiumConnected) {
            return false
        }

        var connectedDevices = vrHardware.devices.filter(d => d.is_connected)
        return connectedDevices.length > 0
    }

    function getBestVRDevice() {
        if (!vrHardware.devices) {
            return null
        }

        var connectedDevices = vrHardware.devices.filter(d => d.is_connected)
        if (connectedDevices.length === 0) {
            return null
        }

        // Score devices based on capabilities
        return connectedDevices.reduce(function(best, current) {
            var bestScore = calculateDeviceScore(best)
            var currentScore = calculateDeviceScore(current)
            return currentScore > bestScore ? current : best
        })
    }

    function calculateDeviceScore(device) {
        var score = 0
        var caps = device.capabilities

        // Resolution score
        score += caps.resolution_per_eye[0] * caps.resolution_per_eye[1] / 1000

        // Refresh rate score
        score += caps.max_refresh_rate

        // Feature bonuses
        if (caps.has_hand_tracking) score += 50
        if (caps.has_eye_tracking) score += 100
        if (caps.has_passthrough) score += 75
        if (caps.has_wireless) score += 25

        return score
    }

    // Auto-start Helyxium when component is loaded
    Component.onCompleted: {
        console.log("Helyxium integration initialized")
        
        // Start Helyxium process in background
        Qt.callLater(startHelyxiumProcess)
    }

    Component.onDestruction: {
        stopHelyxiumProcess()
    }

    // Signals
    signal vrSessionLaunched(string sessionId)
    signal vrSessionEnded(string sessionId)
    signal vrDeviceSelected(string deviceName)
    signal helyxiumConnectionChanged(bool connected)

    onHelyxiumConnectedChanged: {
        helyxiumConnectionChanged(helyxiumConnected)
    }

    onSelectedVRDeviceChanged: {
        if (selectedVRDevice !== "") {
            vrDeviceSelected(selectedVRDevice)
        }
    }

    onActiveVRSessionChanged: {
        if (activeVRSession !== "") {
            vrSessionLaunched(activeVRSession)
        }
    }
}