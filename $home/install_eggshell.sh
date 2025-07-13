#!/bin/bash
# EGGSHELL - The Windows 11 Visual Makeover for openSUSE

echo "--- Installing the EGGSHELL Makeover ---"

# Create local folders where themes and icons are stored
mkdir -p ~/.local/share/plasma/desktoptheme/
mkdir -p ~/.local/share/icons/

# Download a high-quality theme and icon set that looks like Windows 11
echo "[INFO] Downloading EGGSHELL visual components..."
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/whitesur-theme
git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/whitesur-icons

# Install the theme and icons to your system
echo "[INFO] Installing theme and icons..."
/tmp/whitesur-theme/install.sh -l -c Dark -N 'EGGSHELL'
/tmp/whitesur-icons/install.sh

# Apply the EGGSHELL theme using KDE's built-in tools
echo "[INFO] Applying the new look..."
lookandfeeltool -a 'com.vinceliuice.EGGSHELL.Dark'

echo "--- EGGSHELL Makeover Complete! ---"
echo "Please LOG OUT and LOG BACK IN to see the changes."
echo "After logging in, right-click the taskbar, select 'Enter Edit Mode', and drag your icons to the center."