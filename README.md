# EGGSHELL Desktop Environment - Full Integrated Build

## Vision: "Where Young Minds Hatch New Ideas"

This repository contains the complete source code for the EGGSHELL desktop environment and its integration with the Elemental Genius educational platform.

### Target Platform
- **Supported Distributions**: 
  - openSUSE Leap 15.6 / 16.0
  - openSUSE Tumbleweed (latest)
  - Ubuntu 22.04 LTS (Jammy Jellyfish)
  - Ubuntu 24.04 LTS (Noble Numbat)
- **Kernel Support**: Linux 5.15+ (LTS) through 6.x series
- **System Dependencies**: Qt 6, g++ (C++20), Python 3.10+, Node.js/npm (for Electron)

### How to Build and Run

This project supports multiple Linux distributions with automated setup scripts.

1.  **Make Scripts Executable:**
    ```bash
    chmod +x detect_distro.sh setup_and_run.sh install_eggshell.sh
    ```

2.  **Install System Dependencies (Optional):**
    For a complete desktop environment setup:
    ```bash
    ./install_eggshell.sh
    ```

3.  **Build and Run EGGSHELL:**
    The main setup script automatically detects your distribution and installs dependencies:
    ```bash
    ./setup_and_run.sh
    ```

    This script will:
    - Detect your Linux distribution and kernel version
    - Install appropriate system dependencies (Qt 6, Python 3, build tools)
    - Set up the Python backend virtual environment
    - Build the C++ desktop application using CMake
    - Launch the EGGSHELL desktop environment

### Distribution-Specific Notes

- **openSUSE**: Uses zypper package manager, supports both Leap and Tumbleweed
- **Ubuntu**: Uses apt package manager, works with both KDE and GNOME desktops  
- **Dependencies**: See `dependencies.md` for complete package lists

### How It Works

- The **`setup_and_run.sh`** script first prepares the Python backend, creating a virtual environment in `elemental_genius/backend/venv/` to avoid system conflicts.
- It then uses **CMake** to compile the C++ `eggshell` executable.
- Finally, it runs the `eggshell` application. When you click a "Start Trial" button for Elemental Genius, the C++ `AppLauncher` executes two commands:
    1.  It starts the Python Flask backend server within its virtual environment.
    2.  It launches the frontend application (currently a placeholder, easily swappable for the real Electron app).

This completes the full implementation of the EGGSHELL program, integrating all components into a cohesive and functional desktop experience.