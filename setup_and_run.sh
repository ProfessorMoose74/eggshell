#!/bin/bash

# EGGSHELL - Automated Setup & Run Script
# This script prepares the environment and launches the EGGSHELL desktop.
# Supports multiple Linux distributions with kernel 5.15+

echo "--- EGGSHELL Setup Initializing ---"

# Load distribution detection
if [ -f "./detect_distro.sh" ]; then
    source ./detect_distro.sh
else
    echo "Error: detect_distro.sh not found. Please ensure it's in the same directory."
    exit 1
fi

# --- Step 1: Install system dependencies based on distribution ---
echo "[1/5] Installing system dependencies for $DISTRO..."
case "$DISTRO" in
    "opensuse"* | "suse"*)
        sudo $PKG_INSTALL python3 python3-pip python3-venv qt6-base-devel cmake gcc-c++ nodejs npm
        ;;
    "ubuntu" | "debian")
        sudo $PKG_INSTALL python3 python3-pip python3-venv qt6-base-dev cmake g++ nodejs npm build-essential
        ;;
    *)
        echo "Warning: Unknown distribution. Please install: python3, python3-pip, python3-venv, qt6-dev, cmake, g++, nodejs, npm"
        ;;
esac

# --- Step 2: Set up Python Backend Virtual Environment ---
echo "[2/5] Configuring Python backend..."
PYTHON_VENV_DIR="backend/venv"

# Create backend directory if it doesn't exist
if [ ! -d "backend" ]; then
    mkdir -p backend
    echo "Backend directory created."
fi

if [ ! -d "$PYTHON_VENV_DIR" ]; then
    python3 -m venv $PYTHON_VENV_DIR
    echo "Python virtual environment created."
fi

source $PYTHON_VENV_DIR/bin/activate
pip install --upgrade pip
pip install Flask Flask-SQLAlchemy Flask-SocketIO python-dotenv SpeechRecognition pyttsx3
echo "Backend dependencies installed."
deactivate

# --- Step 3: Set up Frontend ---
echo "[3/5] Setting up frontend..."
if [ ! -d "ElementalGeniusApp" ]; then
    mkdir -p ElementalGeniusApp
    echo "Frontend directory created."
fi
# Create placeholder for frontend app
touch ElementalGeniusApp/app.js
echo "Frontend structure verified."


# --- Step 4: Build the EGGSHELL C++ Application ---
echo "[4/5] Building EGGSHELL desktop environment..."
if [ ! -f "CMakeLists.txt" ]; then
    echo "Warning: CMakeLists.txt not found. Creating minimal build configuration..."
    cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.16)
project(eggshell)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Widgets Qml Quick)

add_executable(eggshell src/main.cpp)
target_link_libraries(eggshell Qt6::Core Qt6::Widgets Qt6::Qml Qt6::Quick)
EOF
fi

if [ ! -d "build" ]; then
    mkdir build
fi
cd build
cmake .. -DQt6_DIR=/usr/lib64/cmake/Qt6
make
if [ $? -ne 0 ]; then
    echo "Build failed. Attempting with alternative Qt6 paths..."
    cmake .. -DQt6_DIR=/usr/lib/x86_64-linux-gnu/cmake/Qt6
    make
    if [ $? -ne 0 ]; then
        echo "CMake build failed. Please check Qt6 installation and CMake configuration."
        exit 1
    fi
fi
cd ..
echo "EGGSHELL desktop built successfully."


# --- Step 5: Run the EGGSHELL Application ---
echo "[5/5] Launching EGGSHELL on $DISTRO ($KERNEL_VERSION)..."
if [ -f "build/eggshell" ]; then
    cd build
    ./eggshell
    cd ..
else
    echo "Error: eggshell executable not found. Build may have failed."
    exit 1
fi

echo "--- EGGSHELL has been shut down. ---"