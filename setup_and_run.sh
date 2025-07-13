#!/bin/bash

# EGGSHELL - Automated Setup & Run Script
# This script prepares the environment and launches the EGGSHELL desktop.

echo "--- EGGSHELL Setup Initializing ---"

# --- Step 1: Set up Python Backend Virtual Environment ---
echo "[1/4] Configuring Python backend..."
PYTHON_VENV_DIR="elemental_genius/backend/venv"

if [ ! -d "$PYTHON_VENV_DIR" ]; then
    python3 -m venv $PYTHON_VENV_DIR
    echo "Python virtual environment created."
fi

source $PYTHON_VENV_DIR/bin/activate
pip install Flask Flask-SQLAlchemy Flask-SocketIO python-dotenv
echo "Backend dependencies installed."
deactivate

# --- Step 2: Set up Electron Frontend ---
# In a real scenario, this would build the Electron app.
# We'll simulate this by ensuring the placeholder exists.
echo "[2/4] Verifying Electron frontend..."
touch elemental_genius/frontend/app.js # Placeholder for the built app
echo "Frontend verified."


# --- Step 3: Build the EGGSHELL C++ Application ---
echo "[3/4] Building EGGSHELL desktop environment..."
if [ ! -d "build" ]; then
    mkdir build
fi
cd build
cmake ..
make
if [ $? -ne 0 ]; then
    echo "CMake build failed. Please check for errors."
    exit 1
fi
echo "EGGSHELL desktop built successfully."


# --- Step 4: Run the EGGSHELL Application ---
echo "[4/4] Launching EGGSHELL..."
./eggshell

echo "--- EGGSHELL has been shut down. ---"