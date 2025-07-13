#!/bin/bash
# This script starts the Elemental Genius backend server and frontend application.

# Finds the directory where this script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "Starting Elemental Genius backend server..."
# Start the server in its virtual environment
source "$DIR/venv/bin/activate"
python3 "$DIR/elemental-genius-complete.py" &

# Wait a few seconds for the server to initialize
sleep 3

echo "Launching Elemental Genius application..."
# --- IMPORTANT ---
# Replace the command below with the one that starts your actual frontend app.
# Examples:
# "$DIR/frontend/ElementalGenius.AppImage"
# npm start --prefix "$DIR/frontend"

# Placeholder command (launches a text editor)
gedit

# This command stops the backend server when you close the app
kill $!