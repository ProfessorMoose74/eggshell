#!/bin/bash
# This script starts both the backend and frontend of Elemental Genius

# Get the directory where the script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "Starting Elemental Genius Backend..."
# Activate the virtual environment and start the Python server in the background
source "$DIR/venv/bin/activate"
python3 "$DIR/elemental-genius-complete.py" &

# Give the server a moment to start up
sleep 3

echo "Launching Elemental Genius Frontend..."
# Launch the frontend app.
# IMPORTANT: You may need to change the command below depending
# on how the Electron app is run.
# Example 1: If it's an AppImage
# "$DIR/frontend/ElementalGenius.AppImage"
# Example 2: If you run it with 'npm'
# npm start --prefix "$DIR/frontend"

# Placeholder: Launches a text editor. Replace with your actual command.
gedit

# When you close the frontend app, this will stop the backend server
kill $!
Fakechange