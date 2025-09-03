pragma Singleton
import QtQuick
import Qt5Compat.GraphicalEffects

// Modern UI effects and animations library
QtObject {
    id: modernEffects

    // Create glassmorphism effect
    function createGlassmorphism(target, blurRadius, borderRadius, opacity) {
        return Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Rectangle {
                anchors.fill: parent
                radius: ${borderRadius || 16}
                color: Qt.rgba(1, 1, 1, ${opacity || 0.1})
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.2)
                
                // Backdrop blur effect
                FastBlur {
                    anchors.fill: parent
                    source: parent.parent.parent // Background content
                    radius: ${blurRadius || 32}
                    cached: true
                    
                    Rectangle {
                        anchors.fill: parent
                        color: Qt.rgba(1, 1, 1, ${opacity || 0.05})
                        radius: parent.parent.radius
                    }
                }
            }
        `, target)
    }

    // Create neumorphism effect
    function createNeumorphism(target, width, height, pressed) {
        return Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Item {
                width: ${width}
                height: ${height}
                
                Rectangle {
                    id: neumorph
                    anchors.fill: parent
                    radius: parent.height / 8
                    color: "#E0E5EC"
                    
                    // Light shadow
                    DropShadow {
                        anchors.fill: neumorph
                        source: neumorph
                        horizontalOffset: ${pressed ? '2' : '-8'}
                        verticalOffset: ${pressed ? '2' : '-8'}
                        radius: 16
                        samples: 33
                        color: Qt.rgba(1, 1, 1, 0.8)
                        visible: !${pressed}
                    }
                    
                    // Dark shadow
                    DropShadow {
                        anchors.fill: neumorph
                        source: neumorph
                        horizontalOffset: ${pressed ? '-2' : '8'}
                        verticalOffset: ${pressed ? '-2' : '8'}
                        radius: 16
                        samples: 33
                        color: Qt.rgba(0.7, 0.7, 0.8, 0.6)
                    }
                    
                    // Inset shadow for pressed state
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: parent.radius - 4
                        color: "transparent"
                        border.width: ${pressed ? '2' : '0'}
                        border.color: Qt.rgba(0.7, 0.7, 0.8, 0.3)
                        visible: ${pressed}
                    }
                }
            }
        `, target)
    }

    // Create morphing animation
    function createMorphAnimation(target, fromPath, toPath, duration) {
        return Qt.createQmlObject(`
            import QtQuick
            
            PropertyAnimation {
                target: ${target}
                property: "path"
                from: "${fromPath}"
                to: "${toPath}"
                duration: ${duration || 800}
                easing.type: Easing.InOutQuart
            }
        `, target)
    }

    // Create particle system
    function createParticleSystem(target, count, colors, size) {
        return Qt.createQmlObject(`
            import QtQuick
            
            Item {
                anchors.fill: parent
                
                Repeater {
                    model: ${count || 20}
                    
                    Rectangle {
                        id: particle
                        width: ${size || 4} + Math.random() * ${size || 4}
                        height: width
                        radius: width / 2
                        color: ["${colors ? colors.join('","') : '#2196F3","#4CAF50","#FF9800'}"][Math.floor(Math.random() * ${colors ? colors.length : 3})]
                        opacity: Math.random() * 0.8 + 0.2
                        
                        x: Math.random() * parent.width
                        y: Math.random() * parent.height
                        
                        PropertyAnimation on y {
                            duration: (Math.random() * 8000 + 4000)
                            from: parent.height + height
                            to: -height
                            loops: Animation.Infinite
                        }
                        
                        PropertyAnimation on x {
                            duration: (Math.random() * 6000 + 3000)
                            from: x - 50
                            to: x + 50
                            loops: Animation.Infinite
                            easing.type: Easing.InOutSine
                        }
                        
                        PropertyAnimation on opacity {
                            duration: (Math.random() * 3000 + 1500)
                            from: 0.2
                            to: 1.0
                            loops: Animation.Infinite
                        }
                    }
                }
            }
        `, target)
    }

    // Create ripple effect
    function createRippleEffect(target, x, y, color, maxRadius) {
        var ripple = Qt.createQmlObject(`
            import QtQuick
            
            Rectangle {
                id: ripple
                width: 0
                height: 0
                radius: width / 2
                color: "${color || '#2196F3'}"
                opacity: 0.4
                x: ${x}
                y: ${y}
                
                ParallelAnimation {
                    id: rippleAnim
                    running: true
                    
                    PropertyAnimation {
                        target: ripple
                        property: "width"
                        from: 0
                        to: ${maxRadius || 200}
                        duration: 600
                        easing.type: Easing.OutQuart
                    }
                    
                    PropertyAnimation {
                        target: ripple
                        property: "height"
                        from: 0
                        to: ${maxRadius || 200}
                        duration: 600
                        easing.type: Easing.OutQuart
                    }
                    
                    PropertyAnimation {
                        target: ripple
                        property: "opacity"
                        from: 0.4
                        to: 0
                        duration: 600
                        easing.type: Easing.OutQuart
                    }
                    
                    onFinished: ripple.destroy()
                }
            }
        `, target)
        
        return ripple
    }

    // Create floating action button with modern effects
    function createFloatingActionButton(target, size, color, icon) {
        return Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Rectangle {
                id: fab
                width: ${size || 56}
                height: ${size || 56}
                radius: width / 2
                color: "${color || '#2196F3'}"
                
                property bool pressed: false
                
                // Elevation shadow
                DropShadow {
                    anchors.fill: fab
                    source: fab
                    horizontalOffset: 0
                    verticalOffset: fab.pressed ? 2 : 6
                    radius: fab.pressed ? 4 : 12
                    samples: 25
                    color: Qt.rgba(0, 0, 0, 0.3)
                    
                    Behavior on verticalOffset {
                        PropertyAnimation { duration: 150 }
                    }
                    
                    Behavior on radius {
                        PropertyAnimation { duration: 150 }
                    }
                }
                
                Text {
                    anchors.centerIn: parent
                    text: "${icon || '+'}"
                    font.pixelSize: ${(size || 56) * 0.4}
                    color: "white"
                }
                
                MouseArea {
                    anchors.fill: parent
                    
                    onPressedChanged: {
                        fab.pressed = pressed
                        if (pressed) {
                            var ripple = modernEffects.createRippleEffect(
                                fab, 
                                mouseX - ${(size || 56) / 2}, 
                                mouseY - ${(size || 56) / 2},
                                "white",
                                ${size || 56}
                            )
                        }
                    }
                }
                
                Behavior on scale {
                    PropertyAnimation {
                        duration: 150
                        easing.type: Easing.OutQuart
                    }
                }
                
                scale: pressed ? 0.95 : 1.0
            }
        `, target)
    }

    // Create modern loading spinner
    function createLoadingSpinner(target, size, color) {
        return Qt.createQmlObject(`
            import QtQuick
            
            Rectangle {
                width: ${size || 40}
                height: ${size || 40}
                color: "transparent"
                
                Repeater {
                    model: 12
                    
                    Rectangle {
                        width: parent.width * 0.05
                        height: parent.height * 0.3
                        radius: width / 2
                        color: "${color || '#2196F3'}"
                        opacity: 1.0 - (index * 0.08)
                        
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: parent.height * 0.05
                        
                        transform: Rotation {
                            origin.x: parent.width / 2
                            origin.y: parent.height / 2 - parent.anchors.topMargin
                            angle: index * 30
                        }
                    }
                }
                
                PropertyAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 1200
                    loops: Animation.Infinite
                    running: true
                }
            }
        `, target)
    }

    // Create modern progress bar
    function createProgressBar(target, width, progress, color) {
        return Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Rectangle {
                width: ${width || 300}
                height: 8
                radius: 4
                color: Qt.rgba(0.7, 0.7, 0.7, 0.3)
                
                Rectangle {
                    id: progressFill
                    height: parent.height
                    radius: parent.radius
                    color: "${color || '#2196F3'}"
                    width: parent.width * ${progress || 0}
                    
                    // Shimmer effect
                    LinearGradient {
                        anchors.fill: parent
                        start: Qt.point(-parent.width, 0)
                        end: Qt.point(0, 0)
                        
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "transparent" }
                            GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.3) }
                            GradientStop { position: 1.0; color: "transparent" }
                        }
                        
                        PropertyAnimation on start {
                            from: Qt.point(-parent.width, 0)
                            to: Qt.point(parent.width * 2, 0)
                            duration: 2000
                            loops: Animation.Infinite
                            running: ${progress || 0} > 0 && ${progress || 0} < 1
                        }
                        
                        PropertyAnimation on end {
                            from: Qt.point(0, 0)
                            to: Qt.point(parent.width * 3, 0)
                            duration: 2000
                            loops: Animation.Infinite
                            running: ${progress || 0} > 0 && ${progress || 0} < 1
                        }
                    }
                    
                    Behavior on width {
                        PropertyAnimation {
                            duration: 300
                            easing.type: Easing.OutQuart
                        }
                    }
                }
            }
        `, target)
    }

    // Create modern card with hover effects
    function createModernCard(target, width, height, elevated) {
        return Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Rectangle {
                id: card
                width: ${width || 300}
                height: ${height || 200}
                radius: 16
                color: "#FFFFFF"
                
                property bool hovered: false
                property bool elevated: ${elevated || false}
                
                // Base shadow
                DropShadow {
                    anchors.fill: card
                    source: card
                    horizontalOffset: 0
                    verticalOffset: card.elevated ? 8 : 4
                    radius: card.elevated ? 16 : 8
                    samples: 33
                    color: Qt.rgba(0, 0, 0, card.elevated ? 0.15 : 0.1)
                    
                    Behavior on verticalOffset {
                        PropertyAnimation { duration: 200 }
                    }
                    
                    Behavior on radius {
                        PropertyAnimation { duration: 200 }
                    }
                }
                
                // Hover glow
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "transparent"
                    border.width: card.hovered ? 2 : 0
                    border.color: Qt.rgba(0.13, 0.59, 0.95, 0.3)
                    
                    Behavior on border.width {
                        PropertyAnimation { duration: 200 }
                    }
                }
                
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    
                    onEntered: card.hovered = true
                    onExited: card.hovered = false
                    
                    onClicked: {
                        // Create ripple effect
                        modernEffects.createRippleEffect(
                            card,
                            mouseX - 100,
                            mouseY - 100,
                            "#2196F3",
                            200
                        )
                    }
                }
                
                Behavior on scale {
                    PropertyAnimation {
                        duration: 200
                        easing.type: Easing.OutQuart
                    }
                }
                
                scale: hovered ? 1.02 : 1.0
            }
        `, target)
    }

    // Create modern notification toast
    function createToast(target, message, type, duration) {
        var toast = Qt.createQmlObject(`
            import QtQuick
            import Qt5Compat.GraphicalEffects
            
            Rectangle {
                id: toast
                width: Math.min(400, message.length * 8 + 80)
                height: 60
                radius: 30
                color: "${type === 'error' ? '#F44336' : type === 'warning' ? '#FF9800' : type === 'success' ? '#4CAF50' : '#2196F3'}"
                opacity: 0
                
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 100
                
                Text {
                    anchors.centerIn: parent
                    text: "${message || 'Notification'}"
                    color: "white"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }
                
                // Drop shadow
                DropShadow {
                    anchors.fill: toast
                    source: toast
                    horizontalOffset: 0
                    verticalOffset: 4
                    radius: 8
                    samples: 17
                    color: Qt.rgba(0, 0, 0, 0.3)
                }
                
                // Show animation
                SequentialAnimation {
                    running: true
                    
                    // Slide up and fade in
                    ParallelAnimation {
                        PropertyAnimation {
                            target: toast
                            property: "anchors.bottomMargin"
                            from: 50
                            to: 100
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        
                        PropertyAnimation {
                            target: toast
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: 300
                        }
                    }
                    
                    // Hold
                    PauseAnimation {
                        duration: ${duration || 3000}
                    }
                    
                    // Fade out
                    ParallelAnimation {
                        PropertyAnimation {
                            target: toast
                            property: "opacity"
                            from: 1
                            to: 0
                            duration: 300
                        }
                        
                        PropertyAnimation {
                            target: toast
                            property: "anchors.bottomMargin"
                            from: 100
                            to: 50
                            duration: 300
                        }
                        
                        onFinished: toast.destroy()
                    }
                }
            }
        `, target)
        
        return toast
    }

    // Animation easing curves
    readonly property var easingCurves: {
        "smooth": Easing.OutQuart,
        "bounce": Easing.OutBounce,
        "elastic": Easing.OutElastic,
        "back": Easing.OutBack,
        "cubic": Easing.OutCubic,
        "expo": Easing.OutExpo
    }

    // Common animation durations
    readonly property var durations: {
        "instant": 0,
        "fast": 150,
        "normal": 300,
        "slow": 500,
        "slower": 800
    }

    // Color utilities for effects
    function hexToRgba(hex, alpha) {
        var r = parseInt(hex.slice(1, 3), 16) / 255
        var g = parseInt(hex.slice(3, 5), 16) / 255
        var b = parseInt(hex.slice(5, 7), 16) / 255
        return Qt.rgba(r, g, b, alpha || 1.0)
    }

    function lightenColor(color, amount) {
        return Qt.lighter(color, 1 + amount)
    }

    function darkenColor(color, amount) {
        return Qt.darker(color, 1 + amount)
    }
}