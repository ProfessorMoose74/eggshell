import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'a-very-secret-key'
    SQLALCHEMY_DATABASE_URI = os.environ.get('DATABASE_URL') or 'sqlite:///elemental_genius.db'
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    
    # Google Play Verifier Config
    GOOGLE_APPLICATION_CREDENTIALS = os.environ.get('GOOGLE_APPLICATION_CREDENTIALS') # Path to service account JSON
    GOOGLE_PLAY_PACKAGE_NAME = 'com.elementalgenius.app'