cmake_minimum_required(VERSION 3.16)

project(EGGSHELL VERSION 2.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find required Qt6 components
find_package(Qt6 REQUIRED COMPONENTS
    Core
    Quick
    QuickControls2
    Multimedia
    Speech
    WebSockets
    Network
    Widgets
)

# Enable automatic UIC, MOC, RCC processing
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Define the executable
set(EGGSHELL_SOURCES
    src/main.cpp
    src/app_launcher.h
    src/app_launcher.cpp
    src/vr_integration.h
    src/vr_integration.cpp
    src/voice_manager.h
    src/voice_manager.cpp
    src/accessibility_manager.h
    src/accessibility_manager.cpp
)

# Create the main executable
add_executable(eggshell ${EGGSHELL_SOURCES})

# Link Qt6 libraries
target_link_libraries(eggshell
    Qt6::Core
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Multimedia
    Qt6::Speech
    Qt6::WebSockets
    Qt6::Network
    Qt6::Widgets
)

# Set QML import path
set(QML_IMPORT_PATH ${CMAKE_SOURCE_DIR}/qml CACHE STRING "QML import path")

# Add QML resources
qt_add_resources(eggshell "qml"
    PREFIX "/"
    FILES
        qml/main.qml
        qml/components/AndroidHomeScreen.qml
        qml/components/VoiceControl.qml
        qml/components/AccessibilityVisualIndicator.qml
        qml/components/WallpaperManager.qml
        qml/components/ModernUIEffects.qml
        qml/components/VRARIntegration.qml
        qml/components/HelyxiumIntegration.qml
        qml/themes/AndroidMaterialTheme.qml
)

# Platform specific configurations
if(WIN32)
    # Windows specific settings
    set_target_properties(eggshell PROPERTIES
        WIN32_EXECUTABLE TRUE
    )
elseif(APPLE)
    # macOS specific settings
    set_target_properties(eggshell PROPERTIES
        MACOSX_BUNDLE TRUE
        MACOSX_BUNDLE_INFO_PLIST ${CMAKE_SOURCE_DIR}/packaging/Info.plist
    )
else()
    # Linux specific settings
    find_package(PkgConfig REQUIRED)
    
    # Check for additional Linux dependencies
    pkg_check_modules(UDEV REQUIRED libudev)
    if(UDEV_FOUND)
        target_include_directories(eggshell PRIVATE ${UDEV_INCLUDE_DIRS})
        target_link_libraries(eggshell ${UDEV_LIBRARIES})
    endif()
    
    # Check for VR dependencies
    find_package(PkgConfig QUIET)
    if(PkgConfig_FOUND)
        pkg_check_modules(OPENVR openvr)
        if(OPENVR_FOUND)
            target_compile_definitions(eggshell PRIVATE HAVE_OPENVR)
            target_include_directories(eggshell PRIVATE ${OPENVR_INCLUDE_DIRS})
            target_link_libraries(eggshell ${OPENVR_LIBRARIES})
        endif()
    endif()
endif()

# Compiler-specific options
if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(eggshell PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -Wno-unused-parameter
    )
endif()

# Debug/Release configurations
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    target_compile_definitions(eggshell PRIVATE
        QT_QML_DEBUG
        EGGSHELL_DEBUG
    )
else()
    target_compile_definitions(eggshell PRIVATE
        QT_NO_DEBUG_OUTPUT
        NDEBUG
    )
endif()

# Installation rules
include(GNUInstallDirs)

# Install the executable
install(TARGETS eggshell
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    BUNDLE DESTINATION .
)

# Install desktop file (Linux only)
if(UNIX AND NOT APPLE)
    configure_file(
        "${CMAKE_SOURCE_DIR}/packaging/eggshell.desktop.in"
        "${CMAKE_BINARY_DIR}/eggshell.desktop"
        @ONLY
    )
    
    install(FILES "${CMAKE_BINARY_DIR}/eggshell.desktop"
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications
    )
    
    # Install icon
    install(FILES "${CMAKE_SOURCE_DIR}/resources/icons/eggshell.png"
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/256x256/apps
    )
    
    # Install additional resources
    install(DIRECTORY "${CMAKE_SOURCE_DIR}/resources/"
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/eggshell
        PATTERN "*.md" EXCLUDE
    )
    
    # Install Helyxium integration
    install(DIRECTORY "${CMAKE_SOURCE_DIR}/../helyxium/"
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/eggshell/helyxium
        PATTERN "__pycache__" EXCLUDE
        PATTERN "*.pyc" EXCLUDE
        PATTERN ".git" EXCLUDE
    )
endif()

# CPack configuration for packaging
set(CPACK_PACKAGE_NAME "eggshell")
set(CPACK_PACKAGE_VENDOR "EGGSHELL Project")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "EGGSHELL - Modern Educational Desktop Environment")
set(CPACK_PACKAGE_DESCRIPTION "EGGSHELL is a modern, Android-inspired desktop environment designed for educational use with VR/AR integration, voice control, and accessibility features.")
set(CPACK_PACKAGE_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
set(CPACK_PACKAGE_VERSION_MINOR ${PROJECT_VERSION_MINOR})
set(CPACK_PACKAGE_VERSION_PATCH ${PROJECT_VERSION_PATCH})
set(CPACK_PACKAGE_CONTACT "support@eggshell-desktop.org")
set(CPACK_PACKAGE_HOMEPAGE_URL "https://eggshell-desktop.org")

# Platform-specific packaging
if(WIN32)
    # Windows NSIS installer
    set(CPACK_GENERATOR "NSIS")
    set(CPACK_NSIS_DISPLAY_NAME "EGGSHELL Desktop Environment")
    set(CPACK_NSIS_PACKAGE_NAME "EGGSHELL")
    set(CPACK_NSIS_MUI_ICON "${CMAKE_SOURCE_DIR}/resources/icons/eggshell.ico")
    set(CPACK_NSIS_MUI_UNIICON "${CMAKE_SOURCE_DIR}/resources/icons/eggshell.ico")
    
elseif(APPLE)
    # macOS DMG
    set(CPACK_GENERATOR "DragNDrop")
    set(CPACK_DMG_VOLUME_NAME "EGGSHELL")
    set(CPACK_DMG_FORMAT "UDBZ")
    
else()
    # Linux packages
    if(EXISTS "/etc/os-release")
        file(READ "/etc/os-release" OS_RELEASE_CONTENT)
        if(OS_RELEASE_CONTENT MATCHES "ID=opensuse")
            set(CPACK_GENERATOR "RPM")
            set(CPACK_RPM_PACKAGE_LICENSE "MIT")
            set(CPACK_RPM_PACKAGE_GROUP "System/GUI/Desktops")
            set(CPACK_RPM_PACKAGE_REQUIRES "qt6-base >= 6.2, qt6-declarative >= 6.2, qt6-multimedia >= 6.2, qt6-speech >= 6.2, python3 >= 3.8")
            set(CPACK_RPM_PACKAGE_SUGGESTS "openvr-devel, steamvr")
            
        elseif(OS_RELEASE_CONTENT MATCHES "ID=ubuntu" OR OS_RELEASE_CONTENT MATCHES "ID_LIKE=.*debian.*")
            set(CPACK_GENERATOR "DEB")
            set(CPACK_DEBIAN_PACKAGE_SECTION "x11")
            set(CPACK_DEBIAN_PACKAGE_PRIORITY "optional")
            set(CPACK_DEBIAN_PACKAGE_DEPENDS "qt6-base-dev (>= 6.2), qt6-declarative-dev (>= 6.2), qt6-multimedia-dev (>= 6.2), qt6-speech-dev (>= 6.2), python3 (>= 3.8), python3-pip")
            set(CPACK_DEBIAN_PACKAGE_SUGGESTS "openvr-dev, steam")
            set(CPACK_DEBIAN_PACKAGE_MAINTAINER "EGGSHELL Project <support@eggshell-desktop.org>")
            
        else()
            # Generic Linux - create both DEB and RPM
            set(CPACK_GENERATOR "DEB;RPM;TGZ")
        endif()
    else()
        set(CPACK_GENERATOR "TGZ")
    endif()
endif()

# Include CPack
include(CPack)

# Custom targets for development
add_custom_target(run
    COMMAND ${CMAKE_BINARY_DIR}/eggshell
    DEPENDS eggshell
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    COMMENT "Running EGGSHELL"
)

add_custom_target(clean-all
    COMMAND ${CMAKE_BUILD_TOOL} clean
    COMMAND ${CMAKE_COMMAND} -E remove_directory ${CMAKE_BINARY_DIR}/CMakeFiles
    COMMAND ${CMAKE_COMMAND} -E remove ${CMAKE_BINARY_DIR}/CMakeCache.txt
    COMMENT "Cleaning all build files"
)

# Print configuration summary
message(STATUS "")
message(STATUS "EGGSHELL Configuration Summary:")
message(STATUS "  Version: ${PROJECT_VERSION}")
message(STATUS "  Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "  C++ standard: ${CMAKE_CXX_STANDARD}")
message(STATUS "  Install prefix: ${CMAKE_INSTALL_PREFIX}")
message(STATUS "  Qt6 version: ${Qt6_VERSION}")

if(UNIX AND NOT APPLE)
    if(UDEV_FOUND)
        message(STATUS "  USB device detection: YES")
    else()
        message(STATUS "  USB device detection: NO")
    endif()
    
    if(OPENVR_FOUND)
        message(STATUS "  OpenVR support: YES")
    else()
        message(STATUS "  OpenVR support: NO")
    endif()
endif()

message(STATUS "")