#!/bin/bash
# This script prepares the Python environment for the Elemental Genius app.

echo "--- Setting up Elemental Genius Backend ---"
python3 -m venv venv
source venv/bin/activate
pip install Flask Flask-SQLAlchemy Flask-SocketIO python-dotenv
deactivate
echo "--- Backend setup is complete! ---"