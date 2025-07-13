#!/bin/bash
# Script to set up the Python virtual environment for Elemental Genius

echo "--- Setting up Python Backend ---"

# Create the virtual environment folder named 'venv'
python3 -m venv venv

# Activate the environment and install required packages
source venv/bin/activate
pip install Flask Flask-SQLAlchemy Flask-SocketIO python-dotenv
deactivate

echo "--- Backend setup is complete! ---"