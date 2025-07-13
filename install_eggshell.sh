#!/bin/bash

# EGGSHELL Automated Installer for openSUSE Leap 15.6
# This script automates the setup of the EGGSHELL desktop environment.

echo "--- Starting EGGSHELL Installation ---"

# Step 1: Install necessary tools (Git for downloading themes)
echo "[INFO] Installing required software..."
sudo zypper install -y git

# Step 2: Create directories for custom themes
echo "[INFO] Creating theme directories..."
mkdir -p ~/.local/share/plasma/desktoptheme/
mkdir -p ~/.local/share/icons/
mkdir -p ~/.local/share/aurorae/themes/

# Step 3: Download Windows 11-like themes and icons
# We are using publicly available themes that mimic the Windows 11 style.
echo "[INFO] Downloading visual themes and icons..."
git clone https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/whitesur
git clone https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/whitesur-icons

# Step 4: Install the themes
echo "[INFO] Installing visual themes..."
/tmp/whitesur/install.sh -l -c Dark -N 'EGGSHELL'
/tmp/whitesur-icons/install.sh -a

# Step 5: Apply the basic theme settings using Plasma's tools
# This sets the global theme. Further customization is in the next phase.
echo "[INFO] Applying EGGSHELL theme..."
lookandfeeltool -a com.vinceliuice.EGGSHELL.Dark

# Step 6: Create the 'Terminology Translator' shortcuts
# These shortcuts launch common apps but use Windows-familiar names.
echo "[INFO] Creating user-friendly shortcuts..."
cat > ~/Desktop/App\ Store.desktop << EOL
[Desktop Entry]
Name=App Store
Exec=plasma-discover %u
Icon=system-software-install
Type=Application
Comment=Find and install new applications.
EOL

cat > ~/Desktop/My\ Documents.desktop << EOL
[Desktop Entry]
Name=My Documents
Exec=dolphin ~
Icon=user-home
Type=Application
Comment=Browse your personal files and folders.
EOL

# Step 7: Create the Elemental Genius Trial Launcher
# This shortcut launches the web-based platform as specified.
echo "[INFO] Creating Elemental Genius launcher..."
cat > ~/Desktop/Elemental\ Genius\ Trial.desktop << EOL
[Desktop Entry]
Name=Start Elemental Genius 30-Day Trial
Exec=xdg-open https://elementalgenius.example.com/trial
Icon=applications-education
Type=Application
Comment=Begin your journey with the Elemental Genius learning platform.
EOL

# Make all new shortcuts executable
chmod +x ~/Desktop/*.desktop

echo "--- EGGSHELL Automated Installation Complete! ---"
echo "Please log out and log back in for all changes to take effect."
echo "After logging back in, proceed with Phase 3 for manual adjustments."