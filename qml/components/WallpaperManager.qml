import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "../themes"

// Dynamic wallpaper system with modern effects
Rectangle {
    id: wallpaperManager
    anchors.fill: parent
    color: "#000000"

    // Properties
    property string currentWallpaper: "gradient_aurora"
    property bool animatedWallpapers: true
    property real parallaxIntensity: 0.3
    property bool blurBackground: false
    property real blurRadius: 32
    property string timeOfDay: "day" // day, evening, night
    property real brightnessLevel: 1.0

    // Wallpaper categories
    property var staticWallpapers: [
        {
            name: "Material Blue",
            id: "material_blue",
            type: "gradient",
            colors: ["#1976D2", "#42A5F5", "#90CAF9"],
            preview: "🔵"
        },
        {
            name: "Nature Green",
            id: "nature_green", 
            type: "gradient",
            colors: ["#388E3C", "#66BB6A", "#A5D6A7"],
            preview: "🌿"
        },
        {
            name: "Sunset Orange",
            id: "sunset_orange",
            type: "gradient", 
            colors: ["#F57C00", "#FF9800", "#FFB74D"],
            preview: "🧡"
        },
        {
            name: "Purple Dream",
            id: "purple_dream",
            type: "gradient",
            colors: ["#7B1FA2", "#AB47BC", "#CE93D8"],
            preview: "💜"
        },
        {
            name: "Ocean Depths",
            id: "ocean_depths",
            type: "gradient",
            colors: ["#0277BD", "#0288D1", "#29B6F6"],
            preview: "🌊"
        }
    ]

    property var animatedWallpapers: [
        {
            name: "Aurora Borealis",
            id: "gradient_aurora",
            type: "animated_gradient",
            colors: ["#00BCD4", "#2196F3", "#9C27B0", "#E91E63"],
            preview: "🌌"
        },
        {
            name: "Floating Particles",
            id: "particles",
            type: "particles",
            colors: ["#2196F3", "#4CAF50", "#FF9800"],
            preview: "✨"
        },
        {
            name: "Wave Motion",
            id: "waves",
            type: "waves",
            colors: ["#00BCD4", "#0097A7", "#00695C"],
            preview: "🌊"
        },
        {
            name: "Geometric Flow",
            id: "geometric",
            type: "geometric",
            colors: ["#673AB7", "#9C27B0", "#E91E63"],
            preview: "📐"
        }
    ]

    property var vrArWallpapers: [
        {
            name: "VR Space",
            id: "vr_space",
            type: "vr_environment",
            colors: ["#1A237E", "#3F51B5", "#7986CB"],
            preview: "🚀"
        },
        {
            name: "AR Grid",
            id: "ar_grid", 
            type: "ar_grid",
            colors: ["#00E676", "#4CAF50", "#388E3C"],
            preview: "📱"
        }
    ]

    // Dynamic background container
    Item {
        id: backgroundContainer
        anchors.fill: parent
        
        // Static gradient wallpaper
        Rectangle {
            id: staticWallpaper
            anchors.fill: parent
            visible: getCurrentWallpaperType() === "gradient"
            
            gradient: Gradient {
                GradientStop { position: 0.0; color: getCurrentWallpaperColors()[0] || "#2196F3" }
                GradientStop { position: 0.5; color: getCurrentWallpaperColors()[1] || "#42A5F5" }
                GradientStop { position: 1.0; color: getCurrentWallpaperColors()[2] || "#90CAF9" }
                
                orientation: Gradient.Vertical
            }
        }

        // Animated aurora wallpaper
        Rectangle {
            id: auroraWallpaper
            anchors.fill: parent
            visible: currentWallpaper === "gradient_aurora"
            
            LinearGradient {
                anchors.fill: parent
                start: Qt.point(0, 0)
                end: Qt.point(parent.width, parent.height)
                
                gradient: Gradient {
                    GradientStop { 
                        position: 0.0
                        color: auroraAnimation.color1
                    }
                    GradientStop { 
                        position: 0.3
                        color: auroraAnimation.color2
                    }
                    GradientStop { 
                        position: 0.7
                        color: auroraAnimation.color3
                    }
                    GradientStop { 
                        position: 1.0
                        color: auroraAnimation.color4
                    }
                }
            }

            // Aurora animation controller
            QtObject {
                id: auroraAnimation
                property color color1: "#00BCD4"
                property color color2: "#2196F3"
                property color color3: "#9C27B0"
                property color color4: "#E91E63"

                PropertyAnimation on color1 {
                    duration: 8000
                    loops: Animation.Infinite
                    from: "#00BCD4"
                    to: "#4CAF50"
                    onFinished: {
                        from = to
                        to = Qt.rgba(Math.random(), Math.random(), Math.random(), 1.0)
                    }
                }

                PropertyAnimation on color2 {
                    duration: 6000
                    loops: Animation.Infinite
                    from: "#2196F3"
                    to: "#FF9800"
                    onFinished: {
                        from = to
                        to = Qt.rgba(Math.random(), Math.random(), Math.random(), 1.0)
                    }
                }

                PropertyAnimation on color3 {
                    duration: 10000
                    loops: Animation.Infinite
                    from: "#9C27B0"
                    to: "#00BCD4"
                    onFinished: {
                        from = to
                        to = Qt.rgba(Math.random(), Math.random(), Math.random(), 1.0)
                    }
                }

                PropertyAnimation on color4 {
                    duration: 7000
                    loops: Animation.Infinite
                    from: "#E91E63"
                    to: "#673AB7"
                    onFinished: {
                        from = to
                        to = Qt.rgba(Math.random(), Math.random(), Math.random(), 1.0)
                    }
                }
            }
        }

        // Particle system wallpaper
        Rectangle {
            id: particleWallpaper
            anchors.fill: parent
            visible: currentWallpaper === "particles"
            color: "#0D1B2A"

            Repeater {
                model: 50
                
                Rectangle {
                    id: particle
                    width: Math.random() * 6 + 2
                    height: width
                    radius: width / 2
                    color: getCurrentWallpaperColors()[Math.floor(Math.random() * getCurrentWallpaperColors().length)]
                    opacity: Math.random() * 0.8 + 0.2
                    
                    x: Math.random() * parent.width
                    y: Math.random() * parent.height

                    PropertyAnimation on y {
                        duration: (Math.random() * 10000 + 5000)
                        from: parent.height + height
                        to: -height
                        loops: Animation.Infinite
                        running: animatedWallpapers && currentWallpaper === "particles"
                    }

                    PropertyAnimation on x {
                        duration: (Math.random() * 8000 + 4000)
                        from: x - 100
                        to: x + 100
                        loops: Animation.Infinite
                        easing.type: Easing.InOutSine
                        running: animatedWallpapers && currentWallpaper === "particles"
                    }

                    PropertyAnimation on opacity {
                        duration: (Math.random() * 3000 + 2000)
                        from: 0.2
                        to: 1.0
                        loops: Animation.Infinite
                        easing.type: Easing.InOutQuad
                        running: animatedWallpapers && currentWallpaper === "particles"
                    }
                }
            }
        }

        // Wave motion wallpaper
        Canvas {
            id: waveCanvas
            anchors.fill: parent
            visible: currentWallpaper === "waves"
            
            property real phase: 0
            property color waveColor1: "#00BCD4"
            property color waveColor2: "#0097A7"
            property color waveColor3: "#00695C"

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                
                var gradient = ctx.createLinearGradient(0, 0, 0, height)
                gradient.addColorStop(0, waveColor1)
                gradient.addColorStop(0.5, waveColor2)
                gradient.addColorStop(1, waveColor3)
                
                ctx.fillStyle = gradient
                ctx.fillRect(0, 0, width, height)

                // Draw waves
                ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.3)
                ctx.lineWidth = 2
                
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath()
                    ctx.moveTo(0, height / 2 + i * 60)
                    
                    for (var x = 0; x <= width; x += 10) {
                        var y = height / 2 + i * 60 + Math.sin((x / 100) + phase + i * Math.PI / 3) * 40
                        ctx.lineTo(x, y)
                    }
                    
                    ctx.stroke()
                }
            }

            Timer {
                interval: 50
                running: animatedWallpapers && currentWallpaper === "waves"
                repeat: true
                onTriggered: {
                    parent.phase += 0.1
                    parent.requestPaint()
                }
            }
        }

        // Geometric flow wallpaper
        Rectangle {
            id: geometricWallpaper
            anchors.fill: parent
            visible: currentWallpaper === "geometric"
            
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#673AB7" }
                GradientStop { position: 1.0; color: "#1A237E" }
                orientation: Gradient.Vertical
            }

            Repeater {
                model: 20
                
                Rectangle {
                    width: 100 + Math.random() * 100
                    height: 100 + Math.random() * 100
                    color: "transparent"
                    border.width: 2
                    border.color: Qt.rgba(Math.random(), Math.random(), 1.0, 0.3)
                    radius: Math.random() > 0.5 ? 0 : width / 2
                    
                    x: Math.random() * (parent.width - width)
                    y: Math.random() * (parent.height - height)
                    
                    rotation: Math.random() * 360

                    PropertyAnimation on rotation {
                        duration: Math.random() * 20000 + 10000
                        from: 0
                        to: 360
                        loops: Animation.Infinite
                        running: animatedWallpapers && currentWallpaper === "geometric"
                    }

                    PropertyAnimation on x {
                        duration: Math.random() * 15000 + 8000
                        from: -width
                        to: parent.width + width
                        loops: Animation.Infinite
                        running: animatedWallpapers && currentWallpaper === "geometric"
                    }
                }
            }
        }

        // VR Space environment
        Rectangle {
            id: vrSpaceWallpaper
            anchors.fill: parent
            visible: currentWallpaper === "vr_space"
            
            RadialGradient {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#7986CB" }
                    GradientStop { position: 0.7; color: "#3F51B5" }
                    GradientStop { position: 1.0; color: "#1A237E" }
                }
            }

            // VR grid overlay
            Canvas {
                anchors.fill: parent
                opacity: 0.3
                
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#00E676"
                    ctx.lineWidth = 1
                    
                    // Draw grid
                    var gridSize = 50
                    for (var x = 0; x < width; x += gridSize) {
                        ctx.beginPath()
                        ctx.moveTo(x, 0)
                        ctx.lineTo(x, height)
                        ctx.stroke()
                    }
                    
                    for (var y = 0; y < height; y += gridSize) {
                        ctx.beginPath()
                        ctx.moveTo(0, y)
                        ctx.lineTo(width, y)
                        ctx.stroke()
                    }
                }
            }

            // Floating VR elements
            Repeater {
                model: 15
                
                Rectangle {
                    width: 20
                    height: 20
                    color: "#00E676"
                    radius: 10
                    opacity: Math.random() * 0.8 + 0.2
                    
                    x: Math.random() * parent.width
                    y: Math.random() * parent.height

                    PropertyAnimation on scale {
                        duration: Math.random() * 4000 + 2000
                        from: 0.5
                        to: 1.5
                        loops: Animation.Infinite
                        easing.type: Easing.InOutSine
                        running: currentWallpaper === "vr_space"
                    }
                }
            }
        }

        // AR Grid wallpaper
        Rectangle {
            id: arGridWallpaper
            anchors.fill: parent
            visible: currentWallpaper === "ar_grid"
            color: "#000000"

            // AR scan line effect
            Rectangle {
                id: scanLine
                width: parent.width
                height: 3
                color: "#00E676"
                opacity: 0.8
                y: -height

                LinearGradient {
                    anchors.fill: parent
                    start: Qt.point(0, 0)
                    end: Qt.point(parent.width, 0)
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: "#00E676" }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                PropertyAnimation on y {
                    duration: 4000
                    from: -height
                    to: parent.height
                    loops: Animation.Infinite
                    running: currentWallpaper === "ar_grid"
                }
            }

            // AR interface elements
            Repeater {
                model: 8
                
                Rectangle {
                    width: 60 + Math.random() * 40
                    height: 60 + Math.random() * 40
                    color: "transparent"
                    border.width: 2
                    border.color: "#00E676"
                    radius: 8
                    
                    x: Math.random() * (parent.width - width)
                    y: Math.random() * (parent.height - height)
                    
                    opacity: Math.random() * 0.6 + 0.4

                    // Corner markers
                    Repeater {
                        model: 4
                        Rectangle {
                            width: 10
                            height: 2
                            color: "#00E676"
                            
                            x: index === 0 || index === 3 ? 0 : parent.width - width
                            y: index < 2 ? 0 : parent.height - height
                            
                            Rectangle {
                                width: 2
                                height: 10
                                color: "#00E676"
                                x: index === 0 || index === 3 ? 0 : parent.width - width
                            }
                        }
                    }
                }
            }
        }
    }

    // Blur effect overlay
    FastBlur {
        anchors.fill: backgroundContainer
        source: backgroundContainer
        radius: blurBackground ? blurRadius : 0
        visible: blurBackground
        
        Behavior on radius {
            PropertyAnimation { 
                duration: 300
                easing.type: Easing.OutQuart
            }
        }
    }

    // Time-based brightness adjustment
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 1.0 - brightnessLevel
        
        Behavior on opacity {
            PropertyAnimation {
                duration: 1000
                easing.type: Easing.InOutQuad
            }
        }
    }

    // Utility functions
    function getCurrentWallpaperType() {
        var allWallpapers = staticWallpapers.concat(animatedWallpapers).concat(vrArWallpapers)
        for (var i = 0; i < allWallpapers.length; i++) {
            if (allWallpapers[i].id === currentWallpaper) {
                return allWallpapers[i].type
            }
        }
        return "gradient"
    }

    function getCurrentWallpaperColors() {
        var allWallpapers = staticWallpapers.concat(animatedWallpapers).concat(vrArWallpapers)
        for (var i = 0; i < allWallpapers.length; i++) {
            if (allWallpapers[i].id === currentWallpaper) {
                return allWallpapers[i].colors
            }
        }
        return ["#2196F3", "#42A5F5", "#90CAF9"]
    }

    function setWallpaper(wallpaperId) {
        currentWallpaper = wallpaperId
        console.log("Wallpaper changed to:", wallpaperId)
    }

    function toggleBlur() {
        blurBackground = !blurBackground
    }

    function setBrightness(level) {
        brightnessLevel = Math.max(0.1, Math.min(1.0, level))
    }

    function adjustForTimeOfDay() {
        var currentHour = new Date().getHours()
        
        if (currentHour >= 6 && currentHour < 18) {
            timeOfDay = "day"
            setBrightness(1.0)
        } else if (currentHour >= 18 && currentHour < 22) {
            timeOfDay = "evening"
            setBrightness(0.8)
        } else {
            timeOfDay = "night"
            setBrightness(0.6)
        }
    }

    function getAllWallpapers() {
        return {
            "static": staticWallpapers,
            "animated": animatedWallpapers,
            "vr_ar": vrArWallpapers
        }
    }

    // Auto-adjust brightness based on time
    Timer {
        interval: 300000 // Check every 5 minutes
        running: true
        repeat: true
        onTriggered: adjustForTimeOfDay()
    }

    Component.onCompleted: {
        adjustForTimeOfDay()
        console.log("WallpaperManager initialized with wallpaper:", currentWallpaper)
    }
}