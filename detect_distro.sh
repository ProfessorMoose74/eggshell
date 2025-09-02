#!/bin/bash

# EGGSHELL Distribution Detection Script
# Detects the Linux distribution and version for proper dependency installation

detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
        PRETTY_NAME=$PRETTY_NAME
    elif [ -f /etc/lsb-release ]; then
        . /etc/lsb-release
        DISTRO=$DISTRIB_ID
        VERSION=$DISTRIB_RELEASE
        PRETTY_NAME=$DISTRIB_DESCRIPTION
    else
        echo "Error: Cannot detect distribution"
        exit 1
    fi
    
    # Convert to lowercase for consistency
    DISTRO=$(echo "$DISTRO" | tr '[:upper:]' '[:lower:]')
}

check_kernel_version() {
    KERNEL_VERSION=$(uname -r | cut -d'.' -f1,2)
    KERNEL_MAJOR=$(echo $KERNEL_VERSION | cut -d'.' -f1)
    KERNEL_MINOR=$(echo $KERNEL_VERSION | cut -d'.' -f2)
    
    # Check for minimum kernel version (5.15)
    if [ "$KERNEL_MAJOR" -lt 5 ] || ([ "$KERNEL_MAJOR" -eq 5 ] && [ "$KERNEL_MINOR" -lt 15 ]); then
        echo "Warning: Kernel version $KERNEL_VERSION is below recommended 5.15+"
        echo "Some features may not work properly."
        read -p "Continue anyway? (y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

get_package_manager() {
    case "$DISTRO" in
        "opensuse"* | "suse"*)
            PKG_MANAGER="zypper"
            PKG_INSTALL="zypper install -y"
            PKG_UPDATE="zypper refresh && zypper update -y"
            ;;
        "ubuntu" | "debian")
            PKG_MANAGER="apt"
            PKG_INSTALL="apt-get install -y"
            PKG_UPDATE="apt-get update && apt-get upgrade -y"
            ;;
        "fedora" | "rhel" | "centos")
            PKG_MANAGER="dnf"
            PKG_INSTALL="dnf install -y"
            PKG_UPDATE="dnf update -y"
            ;;
        *)
            echo "Unsupported distribution: $DISTRO"
            echo "Supported distributions: openSUSE, Ubuntu, Debian, Fedora"
            exit 1
            ;;
    esac
}

# Main detection
detect_distro
check_kernel_version
get_package_manager

# Export variables for use in other scripts
export DISTRO
export VERSION
export PKG_MANAGER
export PKG_INSTALL
export PKG_UPDATE
export KERNEL_VERSION

echo "==================================="
echo "System Information Detected:"
echo "==================================="
echo "Distribution: $PRETTY_NAME"
echo "Distro ID: $DISTRO"
echo "Version: $VERSION"
echo "Kernel: $(uname -r)"
echo "Package Manager: $PKG_MANAGER"
echo "==================================="