#!/bin/bash
# EGGSHELL - Simplified Desktop Makeover Script

echo "--- Starting the EGGSHELL Desktop Makeover ---"

# Create local folders for themes and icons if they don't exist
mkdir -p ~/.local/share/plasma/desktoptheme/
mkdir -p ~/.local/share/icons/

# Download a Windows 11-style theme and icon set
echo "[INFO] Downloading visual themes and icons..."
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/whitesur-theme
git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/whitesur-icons

# Install the theme and icons
echo "[INFO] Installing theme and icons..."
/tmp/whitesur-theme/install.sh -l -c Dark -N 'EGGSHELL-Style'
/tmp/whitesur-icons/install.sh

# Apply the theme using KDE's tools
echo "[INFO] Applying the new look..."
lookandfeeltool -a 'com.vinceliuice.EGGSHELL-Style.Dark'

# Create helpful desktop shortcuts with familiar names
echo "[INFO] Creating user-friendly shortcuts..."

# Shortcut for the Software Center
cat > ~/Desktop/"App Store.desktop" << EOL
[Desktop Entry]
Name=App Store
Exec=plasma-discover %u
Icon=system-software-install
Type=Application
Comment=Find and install new applications.
EOL

# Shortcut for the File Manager
cat > ~/Desktop/"My Computer.desktop" << EOL
[Desktop Entry]
Name=My Computer
Exec=dolphin ~
Icon=user-home
Type=Application
Comment=Browse your personal files and folders.
EOL

# Make the new shortcuts executable
chmod +x ~/Desktop/*.desktop

echo "--- Makeover Complete! ---"
echo "Please LOG OUT and LOG BACK IN to see all the changes."
echo "After you log back in, you can manually center the taskbar for the final touch."