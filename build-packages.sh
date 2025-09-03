#!/bin/bash

#############################################################################
# EGGSHELL Desktop Environment - Package Builder
# Creates distributable packages for OpenSUSE and Ubuntu
#############################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Configuration
EGGSHELL_VERSION="2.0.0"
BUILD_DIR="build"
PACKAGE_DIR="packages"
SOURCE_DIR="$(pwd)"
ICON_SOURCE="C:/Users/rober/CrossDevice/Elemental Genius/storage/Pictures/file_0000000065d861f997b65fcae1559ce5.png"

echo -e "${CYAN}🏗️  EGGSHELL Package Builder v${EGGSHELL_VERSION}${NC}"
echo -e "${BLUE}Building packages for OpenSUSE and Ubuntu...${NC}"
echo ""

# Create directories
create_directories() {
    echo -e "${BLUE}📁 Creating build directories...${NC}"
    mkdir -p "$BUILD_DIR"
    mkdir -p "$PACKAGE_DIR"
    mkdir -p "resources/icons"
    
    # Copy icon if available
    if [[ -f "$ICON_SOURCE" ]]; then
        echo -e "${GREEN}📎 Copying EGGSHELL icon...${NC}"
        cp "$ICON_SOURCE" "resources/icons/eggshell.png"
    else
        echo -e "${YELLOW}⚠️  Icon not found at: $ICON_SOURCE${NC}"
        echo -e "${BLUE}Creating placeholder icon...${NC}"
        # Create a simple placeholder PNG (this would need actual image data)
        touch "resources/icons/eggshell.png"
    fi
}

# Build EGGSHELL from source
build_eggshell() {
    echo -e "${BLUE}🔨 Building EGGSHELL from source...${NC}"
    
    cd "$BUILD_DIR"
    
    # Configure with CMake
    cmake .. \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_INSTALL_BINDIR=/usr/bin \
        -DCMAKE_INSTALL_DATAROOTDIR=/usr/share
    
    # Build
    make -j$(nproc)
    
    # Install to staging area
    make DESTDIR="$SOURCE_DIR/$PACKAGE_DIR/staging" install
    
    cd "$SOURCE_DIR"
    echo -e "${GREEN}✅ Build complete${NC}"
}

# Create source tarball
create_source_tarball() {
    echo -e "${BLUE}📦 Creating source tarball...${NC}"
    
    cd "$PACKAGE_DIR"
    
    # Create source archive
    tar --exclude='.git' \
        --exclude='build' \
        --exclude='packages' \
        --exclude='*.o' \
        --exclude='*.so' \
        --exclude='CMakeCache.txt' \
        --exclude='CMakeFiles' \
        -czf "eggshell-${EGGSHELL_VERSION}.tar.gz" \
        -C .. .
    
    cd "$SOURCE_DIR"
    echo -e "${GREEN}✅ Source tarball created${NC}"
}

# Build RPM package for OpenSUSE
build_rpm_package() {
    echo -e "${BLUE}📦 Building RPM package for OpenSUSE...${NC}"
    
    # Check if rpmbuild is available
    if ! command -v rpmbuild >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  rpmbuild not found. Installing rpm build tools...${NC}"
        if command -v zypper >/dev/null 2>&1; then
            sudo zypper install -y rpm-build rpmdevtools
        elif command -v dnf >/dev/null 2>&1; then
            sudo dnf install -y rpm-build rpmdevtools
        else
            echo -e "${RED}❌ Cannot install rpm-build tools${NC}"
            return 1
        fi
    fi
    
    # Setup RPM build environment
    rpmdev-setuptree 2>/dev/null || true
    
    # Copy spec file and source
    cp "packaging/opensuse/eggshell.spec" "$HOME/rpmbuild/SPECS/"
    cp "$PACKAGE_DIR/eggshell-${EGGSHELL_VERSION}.tar.gz" "$HOME/rpmbuild/SOURCES/"
    
    # Build RPM
    rpmbuild -ba "$HOME/rpmbuild/SPECS/eggshell.spec"
    
    # Copy built packages
    cp "$HOME/rpmbuild/RPMS/"*"/eggshell-${EGGSHELL_VERSION}-"*.rpm "$PACKAGE_DIR/" 2>/dev/null || true
    cp "$HOME/rpmbuild/SRPMS/eggshell-${EGGSHELL_VERSION}-"*.src.rpm "$PACKAGE_DIR/" 2>/dev/null || true
    
    echo -e "${GREEN}✅ RPM package built${NC}"
}

# Build DEB package for Ubuntu
build_deb_package() {
    echo -e "${BLUE}📦 Building DEB package for Ubuntu...${NC}"
    
    # Check if build tools are available
    if ! command -v debuild >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  debuild not found. Installing Debian build tools...${NC}"
        sudo apt update
        sudo apt install -y devscripts build-essential debhelper
    fi
    
    # Create Debian package directory
    DEB_BUILD_DIR="$PACKAGE_DIR/eggshell-${EGGSHELL_VERSION}"
    mkdir -p "$DEB_BUILD_DIR"
    
    # Extract source
    cd "$PACKAGE_DIR"
    tar -xzf "eggshell-${EGGSHELL_VERSION}.tar.gz" -C "$DEB_BUILD_DIR" --strip-components=1
    
    # Copy Debian packaging files
    cp -r "$SOURCE_DIR/packaging/ubuntu/debian" "$DEB_BUILD_DIR/"
    
    # Ensure debian/rules is executable
    chmod +x "$DEB_BUILD_DIR/debian/rules"
    
    # Build package
    cd "$DEB_BUILD_DIR"
    debuild -us -uc -b
    
    # Copy built packages to package directory
    cd "$PACKAGE_DIR"
    cp *.deb . 2>/dev/null || true
    cp *.changes . 2>/dev/null || true
    
    # Clean up build directory
    rm -rf "$DEB_BUILD_DIR"
    
    cd "$SOURCE_DIR"
    echo -e "${GREEN}✅ DEB package built${NC}"
}

# Create AppImage (universal Linux package)
build_appimage() {
    echo -e "${BLUE}📦 Building AppImage (universal Linux package)...${NC}"
    
    APPDIR="$PACKAGE_DIR/EGGSHELL.AppDir"
    mkdir -p "$APPDIR"
    
    # Copy installed files from staging
    cp -r "$PACKAGE_DIR/staging/usr" "$APPDIR/"
    
    # Create AppRun script
    cat > "$APPDIR/AppRun" << 'EOF'
#!/bin/bash
APPDIR="$(dirname "$(readlink -f "${0}")")"
export PATH="${APPDIR}/usr/bin:${PATH}"
export LD_LIBRARY_PATH="${APPDIR}/usr/lib:${LD_LIBRARY_PATH}"
export QML_IMPORT_PATH="${APPDIR}/usr/share/eggshell/qml:${QML_IMPORT_PATH}"
exec "${APPDIR}/usr/bin/eggshell" "$@"
EOF
    chmod +x "$APPDIR/AppRun"
    
    # Copy desktop file and icon
    cp "$APPDIR/usr/share/applications/eggshell.desktop" "$APPDIR/"
    cp "$APPDIR/usr/share/icons/hicolor/256x256/apps/eggshell.png" "$APPDIR/"
    
    # Download appimagetool if not available
    if [[ ! -f "$PACKAGE_DIR/appimagetool" ]]; then
        echo -e "${BLUE}⬇️  Downloading appimagetool...${NC}"
        wget -q "https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage" \
            -O "$PACKAGE_DIR/appimagetool"
        chmod +x "$PACKAGE_DIR/appimagetool"
    fi
    
    # Build AppImage
    cd "$PACKAGE_DIR"
    ARCH=x86_64 ./appimagetool EGGSHELL.AppDir "EGGSHELL-${EGGSHELL_VERSION}-x86_64.AppImage"
    
    cd "$SOURCE_DIR"
    echo -e "${GREEN}✅ AppImage built${NC}"
}

# Create Windows installer (if running on Windows or with Wine)
build_windows_installer() {
    echo -e "${BLUE}📦 Building Windows installer...${NC}"
    
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || command -v wine >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Windows build support not implemented yet${NC}"
        echo -e "${BLUE}This would create an NSIS installer for Windows${NC}"
    else
        echo -e "${YELLOW}⚠️  Skipping Windows build (not on Windows)${NC}"
    fi
}

# Generate checksums
generate_checksums() {
    echo -e "${BLUE}🔐 Generating checksums...${NC}"
    
    cd "$PACKAGE_DIR"
    
    # Create checksums file
    cat > "eggshell-${EGGSHELL_VERSION}-checksums.txt" << EOF
# EGGSHELL Desktop Environment v${EGGSHELL_VERSION}
# SHA256 Checksums
# Generated on: $(date -u)

EOF
    
    # Calculate checksums for all packages
    for file in *.rpm *.deb *.tar.gz *.AppImage 2>/dev/null; do
        if [[ -f "$file" ]]; then
            sha256sum "$file" >> "eggshell-${EGGSHELL_VERSION}-checksums.txt"
        fi
    done
    
    cd "$SOURCE_DIR"
    echo -e "${GREEN}✅ Checksums generated${NC}"
}

# Create release notes
create_release_notes() {
    echo -e "${BLUE}📝 Creating release notes...${NC}"
    
    cat > "$PACKAGE_DIR/RELEASE_NOTES.md" << EOF
# EGGSHELL Desktop Environment v${EGGSHELL_VERSION}

**Release Date:** $(date -u '+%Y-%m-%d')

## 🌟 What's New in EGGSHELL 2.0

### 🎯 Complete Redesign
- **Android-inspired Interface**: Mobile-first design perfect for kids who grew up with smartphones
- **Modern Material Design**: Beautiful, accessible interface with dynamic animations
- **Touch-Friendly**: Large buttons and gesture support for touchscreen devices

### 🥽 VR/AR Integration  
- **Helyxium Integration**: Universal VR platform support for all major headsets
- **Educational VR**: Mathematics, science, language learning, and history in virtual reality
- **Hardware Detection**: Automatic detection of Meta Quest, PlayStation VR, Valve Index, HTC Vive, and more
- **Child-Safe VR**: Age-appropriate content with parental controls

### 🎤 Voice & Accessibility
- **Advanced Voice Control**: Navigate the entire desktop with voice commands
- **Hearing Impaired Support**: Visual sound indicators and closed captions
- **Multi-language**: Support for English, Spanish, French, German, Chinese, and Japanese
- **Screen Reader Ready**: Full compatibility with accessibility tools

### 🎨 Visual Excellence
- **Dynamic Wallpapers**: Animated aurora, floating particles, wave motion, and VR themes
- **Modern Effects**: Glassmorphism, neumorphism, and smooth animations
- **Customizable**: Themes, colors, and layouts adapt to user preferences
- **Performance**: Optimized for smooth operation on educational hardware

### 📚 Educational Focus
- **Elemental Genius Integration**: Seamless connection to educational content
- **Age-Appropriate**: Interfaces adapt for different age groups (6-18)
- **Learning Analytics**: Track progress and provide insights for educators
- **Classroom Ready**: Multi-user support and teacher dashboard

## 📦 Available Packages

### Linux Distributions
- **Ubuntu/Debian**: \`eggshell_${EGGSHELL_VERSION}-1_amd64.deb\`
- **OpenSUSE/RHEL**: \`eggshell-${EGGSHELL_VERSION}-1.x86_64.rpm\`
- **Universal Linux**: \`EGGSHELL-${EGGSHELL_VERSION}-x86_64.AppImage\`
- **Source Code**: \`eggshell-${EGGSHELL_VERSION}.tar.gz\`

### Installation Methods
- **One-Line Installer**: \`curl -fsSL https://install.eggshell-desktop.org | bash\`
- **Package Managers**: Native integration with \`apt\`, \`zypper\`, \`dnf\`
- **Portable**: AppImage requires no installation

## 🔧 System Requirements

### Minimum
- **OS**: Ubuntu 22.04+, OpenSUSE Leap 15.6+, or equivalent
- **CPU**: x86_64 dual-core processor
- **RAM**: 4GB (8GB recommended for VR)
- **Storage**: 2GB free space
- **Graphics**: OpenGL 3.3+ support

### Recommended for VR
- **RAM**: 16GB or more
- **Graphics**: Dedicated GPU with VR support
- **USB**: USB 3.0+ ports for VR headsets
- **Space**: Additional 5GB for VR content

## 🚀 Quick Start

### Ubuntu/Debian
\`\`\`bash
wget https://github.com/eggshell-project/eggshell/releases/download/v${EGGSHELL_VERSION}/eggshell_${EGGSHELL_VERSION}-1_amd64.deb
sudo dpkg -i eggshell_${EGGSHELL_VERSION}-1_amd64.deb
sudo apt-get install -f
\`\`\`

### OpenSUSE/RHEL
\`\`\`bash
wget https://github.com/eggshell-project/eggshell/releases/download/v${EGGSHELL_VERSION}/eggshell-${EGGSHELL_VERSION}-1.x86_64.rpm
sudo rpm -i eggshell-${EGGSHELL_VERSION}-1.x86_64.rpm
\`\`\`

### Universal (AppImage)
\`\`\`bash
wget https://github.com/eggshell-project/eggshell/releases/download/v${EGGSHELL_VERSION}/EGGSHELL-${EGGSHELL_VERSION}-x86_64.AppImage
chmod +x EGGSHELL-${EGGSHELL_VERSION}-x86_64.AppImage
./EGGSHELL-${EGGSHELL_VERSION}-x86_64.AppImage
\`\`\`

## 📖 Documentation

- **User Guide**: https://eggshell-desktop.org/docs
- **VR Setup**: https://eggshell-desktop.org/docs/vr-setup
- **Accessibility**: https://eggshell-desktop.org/docs/accessibility
- **Developer API**: https://eggshell-desktop.org/docs/api

## 🐛 Known Issues

- VR mode requires logout/login after initial setup
- Some accessibility features may need manual service enabling
- AppImage may require additional permissions for VR device access

## 📞 Support

- **Community**: https://discord.gg/eggshell
- **Issues**: https://github.com/eggshell-project/eggshell/issues
- **Email**: support@eggshell-desktop.org

## 🤝 Contributing

EGGSHELL is open source! Contributions welcome:
- **Code**: https://github.com/eggshell-project/eggshell
- **Translations**: https://translate.eggshell-desktop.org
- **Documentation**: https://docs.eggshell-desktop.org

---

**Thank you for using EGGSHELL!** 🥚✨  
*Where Young Minds Hatch New Ideas*
EOF
    
    echo -e "${GREEN}✅ Release notes created${NC}"
}

# Main build process
main() {
    echo -e "${WHITE}🚀 Starting EGGSHELL package build process...${NC}"
    echo ""
    
    # Check dependencies
    if ! command -v cmake >/dev/null 2>&1; then
        echo -e "${RED}❌ CMake not found. Please install cmake first.${NC}"
        exit 1
    fi
    
    # Build steps
    create_directories
    build_eggshell
    create_source_tarball
    
    # Build packages for different distributions
    if command -v rpmbuild >/dev/null 2>&1 || command -v zypper >/dev/null 2>&1 || command -v dnf >/dev/null 2>&1; then
        build_rpm_package
    else
        echo -e "${YELLOW}⚠️  Skipping RPM build (tools not available)${NC}"
    fi
    
    if command -v debuild >/dev/null 2>&1 || command -v apt >/dev/null 2>&1; then
        build_deb_package
    else
        echo -e "${YELLOW}⚠️  Skipping DEB build (tools not available)${NC}"
    fi
    
    build_appimage
    build_windows_installer
    generate_checksums
    create_release_notes
    
    echo ""
    echo -e "${GREEN}🎉 All packages built successfully!${NC}"
    echo -e "${WHITE}📂 Built packages:${NC}"
    ls -la "$PACKAGE_DIR"/*.rpm "$PACKAGE_DIR"/*.deb "$PACKAGE_DIR"/*.AppImage "$PACKAGE_DIR"/*.tar.gz 2>/dev/null || true
    echo ""
    echo -e "${BLUE}📋 Next steps:${NC}"
    echo -e "${CYAN}  1. Test packages on target systems${NC}"
    echo -e "${CYAN}  2. Upload to GitHub Releases${NC}"
    echo -e "${CYAN}  3. Update package repositories${NC}"
    echo -e "${CYAN}  4. Announce release${NC}"
    echo ""
    echo -e "${WHITE}🔐 Verify checksums before distributing:${NC}"
    echo -e "${BLUE}  cat $PACKAGE_DIR/eggshell-${EGGSHELL_VERSION}-checksums.txt${NC}"
}

# Handle interruption
cleanup() {
    echo -e "${YELLOW}🧹 Cleaning up on interruption...${NC}"
    exit 1
}

trap cleanup INT TERM

# Run main function
main "$@"