#!/bin/bash

# EGGSHELL Web Installer
# One-line installation script for website integration
# Usage: curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/eggshell/main/web_installer.sh | bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Installation directory
INSTALL_DIR="$HOME/eggshell"
REPO_URL="https://github.com/YOUR_USERNAME/eggshell.git"

# Banner
echo -e "${BLUE}"
echo "╔══════════════════════════════════════════╗"
echo "║        EGGSHELL INSTALLER v1.0           ║"
echo "║   Desktop Environment for Linux Users    ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

# Function to print colored messages
print_msg() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
   print_error "Please do not run this installer as root"
   exit 1
fi

# Detect Linux distribution
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
        PRETTY=$PRETTY_NAME
    elif type lsb_release >/dev/null 2>&1; then
        OS=$(lsb_release -si)
        VER=$(lsb_release -sr)
        PRETTY=$(lsb_release -sd)
    else
        OS=$(uname -s)
        VER=$(uname -r)
        PRETTY="$OS $VER"
    fi
    
    # Normalize distribution names
    case "${OS,,}" in
        *ubuntu*)
            DISTRO="ubuntu"
            PKG_MANAGER="apt"
            PKG_UPDATE="apt update"
            PKG_INSTALL="apt install -y"
            ;;
        *debian*)
            DISTRO="debian"
            PKG_MANAGER="apt"
            PKG_UPDATE="apt update"
            PKG_INSTALL="apt install -y"
            ;;
        *suse*)
            DISTRO="opensuse"
            PKG_MANAGER="zypper"
            PKG_UPDATE="zypper refresh"
            PKG_INSTALL="zypper install -y"
            ;;
        *fedora*)
            DISTRO="fedora"
            PKG_MANAGER="dnf"
            PKG_UPDATE="dnf check-update"
            PKG_INSTALL="dnf install -y"
            ;;
        *arch*)
            DISTRO="arch"
            PKG_MANAGER="pacman"
            PKG_UPDATE="pacman -Sy"
            PKG_INSTALL="pacman -S --noconfirm"
            ;;
        *)
            DISTRO="unknown"
            ;;
    esac
}

# Check system requirements
check_requirements() {
    print_info "Checking system requirements..."
    
    # Check kernel version
    KERNEL_VERSION=$(uname -r | cut -d'.' -f1,2)
    KERNEL_MAJOR=$(echo $KERNEL_VERSION | cut -d'.' -f1)
    KERNEL_MINOR=$(echo $KERNEL_VERSION | cut -d'.' -f2)
    
    if [ "$KERNEL_MAJOR" -lt 5 ] || ([ "$KERNEL_MAJOR" -eq 5 ] && [ "$KERNEL_MINOR" -lt 15 ]); then
        print_error "Kernel version 5.15 or higher is required. Current: $KERNEL_VERSION"
        exit 1
    fi
    
    # Check available disk space (need at least 2GB)
    AVAILABLE_SPACE=$(df "$HOME" | awk 'NR==2 {print $4}')
    if [ "$AVAILABLE_SPACE" -lt 2097152 ]; then
        print_error "Insufficient disk space. At least 2GB required."
        exit 1
    fi
    
    print_msg "System requirements met"
}

# Install dependencies
install_dependencies() {
    print_info "Installing system dependencies..."
    
    # Common dependencies
    DEPS="git curl wget python3 python3-pip nodejs npm cmake gcc g++ make"
    
    case "$DISTRO" in
        ubuntu|debian)
            sudo $PKG_UPDATE
            sudo $PKG_INSTALL $DEPS python3-venv qt6-base-dev build-essential
            ;;
        opensuse)
            sudo $PKG_UPDATE
            sudo $PKG_INSTALL $DEPS python3-venv qt6-base-devel gcc-c++
            ;;
        fedora)
            sudo $PKG_UPDATE || true
            sudo $PKG_INSTALL $DEPS python3-virtualenv qt6-qtbase-devel
            ;;
        arch)
            sudo $PKG_UPDATE
            sudo $PKG_INSTALL $DEPS python-virtualenv qt6-base base-devel
            ;;
        *)
            print_error "Unsupported distribution: $DISTRO"
            print_info "Please manually install: git, python3, nodejs, npm, qt6, cmake"
            exit 1
            ;;
    esac
    
    print_msg "Dependencies installed"
}

# Clone and setup EGGSHELL
setup_eggshell() {
    print_info "Setting up EGGSHELL..."
    
    # Remove existing installation if present
    if [ -d "$INSTALL_DIR" ]; then
        print_info "Existing installation found. Backing up..."
        mv "$INSTALL_DIR" "$INSTALL_DIR.backup.$(date +%Y%m%d_%H%M%S)"
    fi
    
    # Clone repository
    print_info "Downloading EGGSHELL..."
    git clone "$REPO_URL" "$INSTALL_DIR"
    cd "$INSTALL_DIR"
    
    # Make scripts executable
    chmod +x detect_distro.sh install_eggshell.sh setup_and_run.sh makeover.sh
    
    print_msg "EGGSHELL downloaded successfully"
}

# Run the main installation
run_installation() {
    print_info "Running EGGSHELL installation..."
    cd "$INSTALL_DIR"
    
    # Execute the main installer
    ./install_eggshell.sh
    
    # Setup Python backend
    print_info "Setting up backend services..."
    if [ ! -d "backend/venv" ]; then
        python3 -m venv backend/venv
    fi
    source backend/venv/bin/activate
    pip install --upgrade pip
    pip install Flask Flask-SQLAlchemy Flask-SocketIO python-dotenv SpeechRecognition pyttsx3
    deactivate
    
    print_msg "Installation completed"
}

# Create desktop launcher
create_launcher() {
    print_info "Creating desktop launcher..."
    
    # Create launcher script
    cat > "$HOME/.local/bin/eggshell" << EOF
#!/bin/bash
cd "$INSTALL_DIR"
./setup_and_run.sh
EOF
    chmod +x "$HOME/.local/bin/eggshell"
    
    # Create desktop entry
    cat > "$HOME/.local/share/applications/eggshell.desktop" << EOF
[Desktop Entry]
Name=EGGSHELL
Comment=Modern Desktop Environment
Exec=$HOME/.local/bin/eggshell
Icon=$INSTALL_DIR/assets/eggshell-icon.png
Terminal=false
Type=Application
Categories=System;
EOF
    
    print_msg "Desktop launcher created"
}

# Post-installation message
post_install_message() {
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║     EGGSHELL Installation Complete!      ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
    echo ""
    print_info "System: $PRETTY"
    print_info "Installation directory: $INSTALL_DIR"
    echo ""
    echo "To start EGGSHELL, you can:"
    echo "  1. Type 'eggshell' in terminal"
    echo "  2. Find EGGSHELL in your application menu"
    echo "  3. Run: cd $INSTALL_DIR && ./setup_and_run.sh"
    echo ""
    echo "Please log out and log back in for all changes to take effect."
    echo ""
    echo "For support, visit: https://your-website.com/support"
    echo "Documentation: https://your-website.com/docs"
    echo ""
}

# Error handler
handle_error() {
    print_error "Installation failed at line $1"
    print_info "Please check the error messages above"
    print_info "For help, visit: https://your-website.com/support"
    exit 1
}

# Set error trap
trap 'handle_error $LINENO' ERR

# Main installation flow
main() {
    detect_distro
    check_requirements
    install_dependencies
    setup_eggshell
    run_installation
    create_launcher
    post_install_message
}

# Run main function
main