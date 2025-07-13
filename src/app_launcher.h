#!/bin/bash
# This script starts the Elemental Genius backend server and frontend application.

# Finds the directory where this script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "Starting Elemental Genius backend server..."
# 1. Start the server in its virtual environment
source "$DIR/venv/bin/activate"
python3 "$DIR/elemental-genius-complete.py" &

# Wait a few seconds for the server to initialize
sleep 3

echo "Launching Elemental Genius application..."
# 2. Launch the frontend desktop app
# IMPORTANT: Replace the placeholder 'gedit' with the command for your app.
# Example: "$DIR/frontend/ElementalGenius.AppImage"
gedit

# 3. Stop the backend server when the app is closed
kill $!