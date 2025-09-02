# EGGSHELL Dependencies Guide

## System Requirements

### Supported Distributions
- **openSUSE Leap 15.6 / 16.0**
- **openSUSE Tumbleweed (latest rolling)**
- **Ubuntu 22.04 LTS (Jammy Jellyfish)**
- **Ubuntu 24.04 LTS (Noble Numbat)**

### Kernel Requirements
- **Minimum**: Linux 5.15 (LTS)
- **Recommended**: Linux 6.x series
- **Tested**: Up to Linux 6.9.x

## Core Dependencies by Distribution

### openSUSE (Leap/Tumbleweed)
```bash
# Essential build tools
zypper install -y git cmake gcc-c++ 

# Qt 6 development libraries
zypper install -y qt6-base-devel qt6-declarative-devel qt6-tools-devel

# Python development
zypper install -y python3 python3-pip python3-venv python3-devel

# Desktop environment (KDE Plasma)
zypper install -y plasma5-desktop plasma5-workspace kde-cli-tools5

# Node.js for frontend development
zypper install -y nodejs npm

# Audio/Speech processing
zypper install -y alsa-devel pulseaudio-devel portaudio-devel

# Additional libraries
zypper install -y sqlite3-devel libsqlite3-0
```

### Ubuntu (22.04/24.04)
```bash
# Essential build tools
apt-get install -y git cmake g++ build-essential

# Qt 6 development libraries
apt-get install -y qt6-base-dev qt6-declarative-dev qt6-tools-dev qt6-qmake

# Python development
apt-get install -y python3 python3-pip python3-venv python3-dev

# Desktop environment options
# For KDE Plasma:
apt-get install -y kde-plasma-desktop plasma-workspace kde-cli-tools

# For GNOME (if preferred):
apt-get install -y gnome-shell gnome-tweaks

# Node.js for frontend development
apt-get install -y nodejs npm

# Audio/Speech processing
apt-get install -y libasound2-dev libpulse-dev portaudio19-dev

# Additional libraries
apt-get install -y sqlite3 libsqlite3-dev pkg-config
```

## Python Dependencies

### Backend Requirements (Flask Application)
```bash
pip install Flask==2.3.3
pip install Flask-SQLAlchemy==3.0.5
pip install Flask-SocketIO==5.3.6
pip install python-dotenv==1.0.0
pip install SpeechRecognition==3.10.0
pip install pyttsx3==2.90
pip install requests==2.31.0
pip install cryptography==41.0.7
```

### Development Dependencies
```bash
pip install pytest==7.4.0
pip install black==23.7.0
pip install flake8==6.0.0
```

## Qt 6 Specific Requirements

### Version Compatibility
- **Minimum Qt Version**: 6.2
- **Recommended**: Qt 6.5 or later
- **Tested with**: Qt 6.6.x

### Required Qt Modules
- Qt6Core
- Qt6Widgets  
- Qt6Qml
- Qt6Quick
- Qt6QuickControls2

### CMake Configuration
```cmake
find_package(Qt6 6.2 REQUIRED COMPONENTS Core Widgets Qml Quick QuickControls2)
```

## Audio System Requirements

### ALSA (Advanced Linux Sound Architecture)
- Required for speech recognition and text-to-speech
- Should be available by default on most distributions

### PulseAudio
- Recommended for better audio management
- Usually pre-installed on modern distributions

### PortAudio (Alternative)
- Cross-platform audio I/O library
- Backup option if PulseAudio issues occur

## Desktop Environment Compatibility

### Primary Support
- **KDE Plasma 5.24+**: Full integration with native look and feel
- **GNOME 42+**: Basic compatibility with theme adaptations

### Theme Requirements
- WhiteSur GTK theme for Windows 11-like appearance
- Custom QML components for desktop shell
- Icon theme compatibility

## Development Tools

### Required
- GCC 11+ or Clang 14+ (C++20 support)
- CMake 3.16+
- Git 2.25+

### Recommended
- Qt Creator for GUI development
- Visual Studio Code with C++ extensions
- Python virtual environment tools

## Runtime Dependencies

### System Services
- D-Bus (inter-process communication)
- systemd (service management)
- NetworkManager (network connectivity)

### Optional Features
- Bluetooth support: bluez
- WiFi management: wpa_supplicant
- Multimedia codecs: gstreamer plugins

## Troubleshooting Common Issues

### Qt 6 Not Found
```bash
# openSUSE
export Qt6_DIR=/usr/lib64/cmake/Qt6

# Ubuntu
export Qt6_DIR=/usr/lib/x86_64-linux-gnu/cmake/Qt6
```

### Python Audio Issues
```bash
# Install additional audio libraries
sudo apt-get install python3-pyaudio  # Ubuntu
sudo zypper install python3-PyAudio   # openSUSE
```

### Missing Desktop Integration
```bash
# Update desktop database
update-desktop-database ~/.local/share/applications/
```

## Kernel-Specific Considerations

### Linux 5.15 LTS
- Stable base for long-term deployments
- Full compatibility with all features

### Linux 6.x Series
- Enhanced hardware support
- Improved power management
- Better security features
- Recommended for newer hardware

### Hardware Requirements
- **RAM**: Minimum 4GB, Recommended 8GB+
- **Storage**: 2GB free space for installation
- **Graphics**: OpenGL 3.3+ support
- **Audio**: ALSA-compatible sound card