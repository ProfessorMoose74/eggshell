# EGGSHELL Desktop Environment - Full Integrated Build

## Vision: "Where Young Minds Hatch New Ideas"

This repository contains the complete source code for the EGGSHELL desktop environment and its integration with the Elemental Genius educational platform.

### Target Platform
- **Primary OS**: openSUSE Leap 15.6 / 16
- **System Dependencies**: Qt 6, g++ (C++20), Python 3.10+, Node.js/npm (for Electron)

### How to Build and Run

This project is fully automated with a setup script.

1.  **Make the Script Executable:**
    First, give the setup script permission to run.
    ```
    chmod +x setup_and_run.sh
    ```

2.  **Run the Automation Script:**
    Execute the script from the root directory of the project. It will handle everything:
    - Setting up the Python backend environment.
    - Installing required Python packages.
    - Compiling the C++ desktop shell.
    - Launching the application.

    ```
    ./setup_and_run.sh
    ```

### How It Works

- The **`setup_and_run.sh`** script first prepares the Python backend, creating a virtual environment in `elemental_genius/backend/venv/` to avoid system conflicts.
- It then uses **CMake** to compile the C++ `eggshell` executable.
- Finally, it runs the `eggshell` application. When you click a "Start Trial" button for Elemental Genius, the C++ `AppLauncher` executes two commands:
    1.  It starts the Python Flask backend server within its virtual environment.
    2.  It launches the frontend application (currently a placeholder, easily swappable for the real Electron app).

This completes the full implementation of the EGGSHELL program, integrating all components into a cohesive and functional desktop experience.