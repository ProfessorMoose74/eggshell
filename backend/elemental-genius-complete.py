# Elemental Genius Educational Platform - Complete Implementation
# Python Flask Application for openSUSE Leap 15.6 & Python 3.11.3

from flask import Flask, render_template, request, jsonify, session, redirect, url_for, send_file
from flask_sqlalchemy import SQLAlchemy
from flask_socketio import SocketIO, emit, join_room, leave_room
from flask_login import LoginManager, login_user, logout_user, login_required, current_user, UserMixin
from datetime import datetime, timedelta
import sqlite3
import json
import random
import os
from werkzeug.security import generate_password_hash, check_password_hash
import speech_recognition as sr
import pyttsx3
from threading import Thread
import numpy as np
from dataclasses import dataclass
from typing import List, Dict, Optional
import logging
import uuid
import time
from enum import Enum
import pickle
import requests

# Initialize Flask application
app = Flask(__name__)
app.config['SECRET_KEY'] = 'elemental-genius-secret-key-2024'
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///elemental_genius.db'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

# Initialize extensions
db = SQLAlchemy(app)
socketio = SocketIO(app, cors_allowed_origins="*")
login_manager = LoginManager()
login_manager.init_app(app)
login_manager.login_view = 'login_selection'

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# =============================================================================
# DATABASE MODELS
# =============================================================================

class Parent(UserMixin, db.Model):
    __tablename__ = 'parents'
    
    id = db.Column(db.Integer, primary_key=True)
    uuid = db.Column(db.String(36), unique=True, default=lambda: str(uuid.uuid4()))
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    phone = db.Column(db.String(20), nullable=True)
    subscription_tier = db.Column(db.String(50), default='basic')
    subscription_expires = db.Column(db.DateTime, nullable=True)
    communication_preferences = db.Column(db.Text, default='{}')  # JSON string
    monitoring_settings = db.Column(db.Text, default='{}')  # JSON string
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    last_login = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    children = db.relationship('Child', backref='parent', lazy=True, cascade='all, delete-orphan')

class Child(db.Model):
    __tablename__ = 'children'
    
    id = db.Column(db.Integer, primary_key=True)
    uuid = db.Column(db.String(36), unique=True, default=lambda: str(uuid.uuid4()))
    parent_id = db.Column(db.Integer, db.ForeignKey('parents.id'), nullable=False)
    name = db.Column(db.String(100), nullable=False)
    age = db.Column(db.Integer, nullable=False)
    grade_level = db.Column(db.String(20), nullable=True)
    avatar = db.Column(db.String(10), default='🌟')
    learning_style = db.Column(db.String(50), default='mixed')
    attention_span_minutes = db.Column(db.Integer, default=15)
    preferred_time_of_day = db.Column(db.String(20), default='morning')
    current_week = db.Column(db.Integer, default=1)
    total_stars = db.Column(db.Integer, default=0)
    streak_days = db.Column(db.Integer, default=0)
    longest_streak = db.Column(db.Integer, default=0)
    total_session_time = db.Column(db.Integer, default=0)
    learning_velocity = db.Column(db.Float, default=1.0)
    motivation_factors = db.Column(db.Text, default='{}')  # JSON string
    skill_strengths = db.Column(db.Text, default='{}')  # JSON string
    skill_challenges = db.Column(db.Text, default='{}')  # JSON string
    last_activity = db.Column(db.DateTime, default=datetime.utcnow)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    progress_records = db.relationship('PhonemicProgress', backref='child', lazy=True, cascade='all, delete-orphan')
    learning_sessions = db.relationship('LearningSession', backref='child', lazy=True, cascade='all, delete-orphan')
    voice_interactions = db.relationship('VoiceInteraction', backref='child', lazy=True, cascade='all, delete-orphan')

class PhonemicProgress(db.Model):
    __tablename__ = 'phonemic_progress'
    
    id = db.Column(db.Integer, primary_key=True)
    child_id = db.Column(db.Integer, db.ForeignKey('children.id'), nullable=False)
    skill_type = db.Column(db.String(50), nullable=False, index=True)
    skill_category = db.Column(db.String(50), default='heggerty_core')
    week_number = db.Column(db.Integer, nullable=False)
    mastery_level = db.Column(db.Float, default=0.0)
    accuracy_percentage = db.Column(db.Float, default=0.0)
    response_time_avg = db.Column(db.Float, default=0.0)
    attempts_total = db.Column(db.Integer, default=0)
    attempts_correct = db.Column(db.Integer, default=0)
    learning_curve_data = db.Column(db.Text, default='{}')  # JSON string
    difficulty_adaptations = db.Column(db.Text, default='{}')  # JSON string
    intervention_points = db.Column(db.Text, default='[]')  # JSON string
    voice_recognition_accuracy = db.Column(db.Float, default=0.0)
    voice_confidence_scores = db.Column(db.Text, default='[]')  # JSON string
    first_attempt = db.Column(db.DateTime, default=datetime.utcnow)
    last_practiced = db.Column(db.DateTime, default=datetime.utcnow)
    mastery_achieved_at = db.Column(db.DateTime, nullable=True)

class LearningSession(db.Model):
    __tablename__ = 'learning_sessions'
    
    id = db.Column(db.Integer, primary_key=True)
    uuid = db.Column(db.String(36), unique=True, default=lambda: str(uuid.uuid4()))
    child_id = db.Column(db.Integer, db.ForeignKey('children.id'), nullable=False)
    session_type = db.Column(db.String(50), nullable=False)
    planned_duration = db.Column(db.Integer, default=15)
    actual_duration = db.Column(db.Integer, default=0)
    completion_status = db.Column(db.String(20), default='in_progress')
    activities_planned = db.Column(db.Integer, default=0)
    activities_completed = db.Column(db.Integer, default=0)
    overall_accuracy = db.Column(db.Float, default=0.0)
    engagement_score = db.Column(db.Float, default=0.0)
    frustration_indicators = db.Column(db.Integer, default=0)
    help_requests = db.Column(db.Integer, default=0)
    stars_earned = db.Column(db.Integer, default=0)
    badges_unlocked = db.Column(db.Text, default='[]')  # JSON string
    milestones_reached = db.Column(db.Text, default='[]')  # JSON string
    activity_sequence = db.Column(db.Text, default='[]')  # JSON string
    voice_interactions = db.Column(db.Text, default='[]')  # JSON string
    adaptive_adjustments = db.Column(db.Text, default='[]')  # JSON string
    parent_live_monitoring = db.Column(db.Boolean, default=False)
    parent_notifications_sent = db.Column(db.Text, default='[]')  # JSON string
    session_started = db.Column(db.DateTime, default=datetime.utcnow)
    session_ended = db.Column(db.DateTime, nullable=True)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

class VoiceInteraction(db.Model):
    __tablename__ = 'voice_interactions'
    
    id = db.Column(db.Integer, primary_key=True)
    child_id = db.Column(db.Integer, db.ForeignKey('children.id'), nullable=False)
    session_id = db.Column(db.Integer, db.ForeignKey('learning_sessions.id'), nullable=True)
    interaction_type = db.Column(db.String(50), nullable=False)
    prompt_given = db.Column(db.Text, nullable=False)
    expected_response = db.Column(db.String(200), nullable=True)
    actual_response = db.Column(db.String(200), nullable=True)
    recognition_engine = db.Column(db.String(50), default='google')
    recognition_confidence = db.Column(db.Float, default=0.0)
    accuracy_score = db.Column(db.Float, default=0.0)
    audio_quality_score = db.Column(db.Float, default=0.0)
    background_noise_level = db.Column(db.Float, default=0.0)
    speech_clarity_score = db.Column(db.Float, default=0.0)
    response_time_seconds = db.Column(db.Float, default=0.0)
    attempts_needed = db.Column(db.Integer, default=1)
    scaffolding_provided = db.Column(db.Boolean, default=False)
    success_achieved = db.Column(db.Boolean, default=False)
    interaction_timestamp = db.Column(db.DateTime, default=datetime.utcnow)

# =============================================================================
# HEGGERTY CURRICULUM IMPLEMENTATION
# =============================================================================

class SkillDifficulty(Enum):
    BEGINNER = 1
    DEVELOPING = 2
    INTERMEDIATE = 3
    ADVANCED = 4
    MASTERY = 5

@dataclass
class PhonemicSkill:
    name: str
    description: str
    week_start: int
    week_end: int
    difficulty_level: SkillDifficulty
    prerequisite_skills: List[str]

class HeggertyCurriculumEngine:
    """Python implementation of Dr. Michael Heggerty's methodology"""
    
    SKILLS = [
        PhonemicSkill("rhyming", "Recognizing and producing rhyming words", 1, 8, SkillDifficulty.BEGINNER, []),
        PhonemicSkill("onset_fluency", "Isolating initial sounds in words", 3, 12, SkillDifficulty.DEVELOPING, ["rhyming"]),
        PhonemicSkill("blending", "Combining sounds to form words", 5, 20, SkillDifficulty.INTERMEDIATE, ["onset_fluency"]),
        PhonemicSkill("isolating_final", "Identifying final sounds in words", 8, 25, SkillDifficulty.INTERMEDIATE, ["blending"]),
        PhonemicSkill("isolating_medial", "Identifying middle sounds in words", 8, 25, SkillDifficulty.INTERMEDIATE, ["blending"]),
        PhonemicSkill("segmenting", "Breaking words into individual sounds", 12, 30, SkillDifficulty.ADVANCED, ["isolating_final"]),
        PhonemicSkill("adding_phonemes", "Adding sounds to create new words", 18, 32, SkillDifficulty.ADVANCED, ["segmenting"]),
        PhonemicSkill("deleting_phonemes", "Removing sounds from words", 22, 34, SkillDifficulty.MASTERY, ["adding_phonemes"]),
        PhonemicSkill("substituting_phonemes", "Replacing sounds in words", 26, 35, SkillDifficulty.MASTERY, ["deleting_phonemes"])
    ]
    
    NURSERY_RHYMES = {
        1: {"title": "The Itsy Bitsy Spider", "theme": "persistence", "sounds": ["/s/", "/p/", "/t/"]},
        2: {"title": "Little Miss Muffet", "theme": "courage", "sounds": ["/m/", "/f/", "/t/"]},
        3: {"title": "Humpty Dumpty", "theme": "consequences", "sounds": ["/h/", "/d/", "/mp/"]},
        4: {"title": "Jack and Jill", "theme": "adventure", "sounds": ["/j/", "/k/", "/l/"]},
        5: {"title": "Mary, Mary, Quite Contrary", "theme": "growth", "sounds": ["/m/", "/r/", "/k/"]},
        6: {"title": "Hickory Dickory Dock", "theme": "time", "sounds": ["/h/", "/k/", "/d/"]},
        7: {"title": "Old MacDonald", "theme": "animals", "sounds": ["/o/", "/d/", "/m/"]},
        8: {"title": "Twinkle, Twinkle, Little Star", "theme": "wonder", "sounds": ["/tw/", "/nk/", "/st/"]}
    }
    
    @staticmethod
    def get_week_activities(week_number: int, child_age: int) -> Dict:
        """Generate age-appropriate activities for a specific week"""
        activities = []
        
        active_skills = [skill for skill in HeggertyCurriculumEngine.SKILLS 
                        if skill.week_start <= week_number <= skill.week_end]
        
        for skill in active_skills:
            if skill.name == "rhyming" and week_number <= 8:
                activities.extend(HeggertyCurriculumEngine._generate_rhyming_activities(week_number, child_age))
            elif skill.name == "onset_fluency" and 3 <= week_number <= 12:
                activities.extend(HeggertyCurriculumEngine._generate_onset_activities(week_number, child_age))
            elif skill.name == "blending" and 5 <= week_number <= 20:
                activities.extend(HeggertyCurriculumEngine._generate_blending_activities(week_number, child_age))
        
        if week_number in HeggertyCurriculumEngine.NURSERY_RHYMES:
            activities.append({
                "type": "nursery_rhyme",
                "title": HeggertyCurriculumEngine.NURSERY_RHYMES[week_number]["title"],
                "content": HeggertyCurriculumEngine.NURSERY_RHYMES[week_number],
                "estimated_time": 5
            })
        
        return {
            "week": week_number,
            "activities": activities,
            "total_estimated_time": sum(activity.get("estimated_time", 10) for activity in activities)
        }
    
    @staticmethod
    def _generate_rhyming_activities(week: int, age: int) -> List[Dict]:
        basic_rhymes = [
            {"word": "cat", "rhymes": ["hat", "bat", "mat"], "non_rhymes": ["dog", "sun", "car"]},
            {"word": "sun", "rhymes": ["fun", "run", "bun"], "non_rhymes": ["cat", "tree", "ball"]},
            {"word": "ball", "rhymes": ["call", "tall", "wall"], "non_rhymes": ["fish", "moon", "star"]},
            {"word": "tree", "rhymes": ["see", "bee", "free"], "non_rhymes": ["rock", "lamp", "book"]}
        ]
        
        activities = []
        for rhyme_set in basic_rhymes[:2]:
            activities.append({
                "type": "rhyming_recognition",
                "instruction": f"Do these words rhyme with '{rhyme_set['word']}'?",
                "target_word": rhyme_set["word"],
                "test_words": rhyme_set["rhymes"][:2] + rhyme_set["non_rhymes"][:2],
                "correct_answers": rhyme_set["rhymes"][:2],
                "estimated_time": 8,
                "age_adaptations": {
                    "3-4": {"visual_cues": True, "audio_emphasis": True, "simplified_choices": True},
                    "5-6": {"gesture_prompts": True, "moderate_choices": True},
                    "7+": {"complex_choices": True, "speed_challenges": True}
                }
            })
        
        return activities
    
    @staticmethod
    def _generate_onset_activities(week: int, age: int) -> List[Dict]:
        onset_words = [
            {"sound": "/b/", "words": ["ball", "bat", "book"], "distractors": ["call", "dog", "fish"]},
            {"sound": "/m/", "words": ["moon", "mouse", "milk"], "distractors": ["sun", "tree", "cat"]},
            {"sound": "/s/", "words": ["sun", "sock", "star"], "distractors": ["moon", "ball", "hat"]}
        ]
        
        activities = []
        for onset_set in onset_words[:1]:
            activities.append({
                "type": "onset_isolation",
                "instruction": f"What sound does this word start with?",
                "target_sound": onset_set["sound"],
                "test_words": onset_set["words"][:3],
                "estimated_time": 10,
                "gestures": ["punch_out_sound", "hand_to_ear"],
                "age_adaptations": {
                    "3-4": {"repeat_emphasis": 3, "visual_mouth_cues": True},
                    "5-6": {"gesture_integration": True, "peer_interaction": False},
                    "7+": {"speed_challenges": True, "complex_words": True}
                }
            })
        
        return activities
    
    @staticmethod
    def _generate_blending_activities(week: int, age: int) -> List[Dict]:
        blending_words = [
            {"sounds": ["/c/", "/a/", "/t/"], "word": "cat", "difficulty": 1},
            {"sounds": ["/d/", "/o/", "/g/"], "word": "dog", "difficulty": 1},
            {"sounds": ["/s/", "/u/", "/n/"], "word": "sun", "difficulty": 1},
            {"sounds": ["/f/", "/i/", "/sh/"], "word": "fish", "difficulty": 2}
        ]
        
        activities = []
        for blend_word in blending_words[:2]:
            activities.append({
                "type": "sound_blending",
                "instruction": "Listen to these sounds and blend them together",
                "individual_sounds": blend_word["sounds"],
                "target_word": blend_word["word"],
                "difficulty": blend_word["difficulty"],
                "estimated_time": 12,
                "gestures": ["left_to_right_sweep", "blending_motion"],
                "age_adaptations": {
                    "3-4": {"sound_spacing": "slow", "visual_support": True},
                    "5-6": {"sound_spacing": "moderate", "gesture_prompts": True},
                    "7+": {"sound_spacing": "fast", "multiple_syllables": True}
                }
            })
        
        return activities

# =============================================================================
# VOICE PROCESSING SYSTEM
# =============================================================================

class VoiceProcessor:
    """Advanced voice processing for educational interactions"""
    
    def __init__(self):
        try:
            self.recognizer = sr.Recognizer()
            self.microphone = sr.Microphone()
            self.tts_engine = pyttsx3.init()
            self._configure_child_friendly_tts()
            self.voice_available = True
        except Exception as e:
            logger.warning(f"Voice processing not available: {e}")
            self.voice_available = False
    
    def _configure_child_friendly_tts(self):
        """Configure TTS optimized for children"""
        if not self.voice_available:
            return
            
        try:
            voices = self.tts_engine.getProperty('voices')
            if voices:
                for voice in voices:
                    if 'female' in voice.name.lower() or 'woman' in voice.name.lower():
                        self.tts_engine.setProperty('voice', voice.id)
                        break
            
            self.tts_engine.setProperty('rate', 150)
            self.tts_engine.setProperty('volume', 0.9)
        except Exception as e:
            logger.warning(f"TTS configuration failed: {e}")
    
    def listen_for_response(self, timeout: int = 5) -> Optional[str]:
        """Listen for child's voice response"""
        if not self.voice_available:
            return None
            
        try:
            with self.microphone as source:
                self.recognizer.adjust_for_ambient_noise(source, duration=1)
                
            logger.info("Listening for child response...")
            with self.microphone as source:
                audio = self.recognizer.listen(source, timeout=timeout, phrase_time_limit=3)
            
            response = self.recognizer.recognize_google(audio)
            logger.info(f"Child said: {response}")
            return response.lower().strip()
            
        except sr.WaitTimeoutError:
            logger.warning("No speech detected within timeout")
            return None
        except sr.UnknownValueError:
            logger.warning("Could not understand audio")
            return None
        except sr.RequestError as e:
            logger.error(f"Speech recognition error: {e}")
            return None
        except Exception as e:
            logger.error(f"Voice processing error: {e}")
            return None
    
    def speak_instruction(self, text: str, blocking: bool = False):
        """Convert text to speech for child instructions"""
        if not self.voice_available:
            logger.info(f"TTS not available. Would speak: {text}")
            return
            
        try:
            if blocking:
                self.tts_engine.say(text)
                self.tts_engine.runAndWait()
            else:
                thread = Thread(target=self._speak_threaded, args=(text,))
                thread.daemon = True
                thread.start()
        except Exception as e:
            logger.error(f"TTS error: {e}")
    
    def _speak_threaded(self, text: str):
        """Thread target for non-blocking TTS"""
        try:
            self.tts_engine.say(text)
            self.tts_engine.runAndWait()
        except Exception as e:
            logger.error(f"Threaded TTS error: {e}")

# =============================================================================
# ADAPTIVE LEARNING ENGINE
# =============================================================================

class AdaptiveLearningEngine:
    """AI-powered personalization and progress tracking"""
    
    @staticmethod
    def calculate_mastery_level(child_id: int, skill_type: str) -> float:
        """Calculate current mastery level for a specific skill"""
        progress_records = PhonemicProgress.query.filter_by(
            child_id=child_id, 
            skill_type=skill_type
        ).all()
        
        if not progress_records:
            return 0.0
        
        total_weighted_score = 0.0
        total_weight = 0.0
        
        for record in progress_records:
            days_ago = (datetime.utcnow() - record.last_practiced).days
            weight = max(0.1, 1.0 - (days_ago * 0.1))
            
            total_weighted_score += record.accuracy_percentage * weight
            total_weight += weight
        
        return total_weighted_score / total_weight if total_weight > 0 else 0.0
    
    @staticmethod
    def recommend_next_activity(child_id: int) -> Dict:
        """AI recommendation for next learning activity"""
        child = Child.query.get(child_id)
        if not child:
            return {"error": "Child not found"}
        
        skill_levels = {}
        for skill in HeggertyCurriculumEngine.SKILLS:
            skill_levels[skill.name] = AdaptiveLearningEngine.calculate_mastery_level(child_id, skill.name)
        
        needs_work = [(skill, level) for skill, level in skill_levels.items() if level < 80.0]
        needs_work.sort(key=lambda x: x[1])
        
        if needs_work:
            target_skill = needs_work[0][0]
            difficulty_adjustment = "easier" if needs_work[0][1] < 50 else "standard"
        else:
            target_skill = "advanced_challenge"
            difficulty_adjustment = "harder"
        
        return {
            "recommended_skill": target_skill,
            "difficulty": difficulty_adjustment,
            "reason": f"Focus needed on {target_skill}" if needs_work else "Ready for advanced challenges",
            "estimated_time": AdaptiveLearningEngine._calculate_optimal_session_time(child_id),
            "motivation_level": AdaptiveLearningEngine._assess_motivation(child_id)
        }
    
    @staticmethod
    def _calculate_optimal_session_time(child_id: int) -> int:
        """Calculate optimal learning session duration"""
        child = Child.query.get(child_id)
        if not child:
            return 10
        
        base_time = {
            3: 8, 4: 10, 5: 12, 6: 15, 7: 18, 8: 20, 9: 22, 10: 25
        }.get(child.age, 15)
        
        recent_sessions = LearningSession.query.filter_by(child_id=child_id)\
            .filter(LearningSession.created_at >= datetime.utcnow() - timedelta(days=7))\
            .order_by(LearningSession.created_at.desc())\
            .limit(5).all()
        
        if recent_sessions:
            avg_engagement = sum(s.engagement_score for s in recent_sessions) / len(recent_sessions)
            if avg_engagement > 8.0:
                base_time += 5
            elif avg_engagement < 5.0:
                base_time -= 3
        
        return max(5, min(30, base_time))
    
    @staticmethod
    def _assess_motivation(child_id: int) -> str:
        """Assess child's current motivation level"""
        child = Child.query.get(child_id)
        if not child:
            return "unknown"
        
        if child.last_activity:
            days_since_activity = (datetime.utcnow() - child.last_activity).days
            if days_since_activity == 0:
                return "high"
            elif days_since_activity <= 2:
                return "moderate"
            else:
                return "low"
        
        return "new"

# =============================================================================
# LOGIN MANAGER
# =============================================================================

@login_manager.user_loader
def load_user(user_id):
    return Parent.query.get(int(user_id))

# =============================================================================
# FLASK ROUTES - MAIN APPLICATION
# =============================================================================

@app.route('/')
def index():
    """Main landing page"""
    return render_template('index.html')

@app.route('/health')
def health_check():
    """Health check endpoint for monitoring"""
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "version": "1.0.0",
        "database": "connected" if db.engine.execute('SELECT 1').fetchone() else "disconnected"
    })

@app.route('/login_selection')
def login_selection():
    """Login selection page"""
    return render_template('login_selection.html')

# =============================================================================
# AUTHENTICATION ROUTES
# =============================================================================

@app.route('/parent/login', methods=['GET', 'POST'])
def parent_login():
    """Parent login page and authentication"""
    if request.method == 'POST':
        data = request.get_json() if request.is_json else request.form
        email = data.get('email')
        password = data.get('password')
        
        parent = Parent.query.filter_by(email=email).first()
        if parent and check_password_hash(parent.password_hash, password):
            login_user(parent)
            parent.last_login = datetime.utcnow()
            db.session.commit()
            
            if request.is_json:
                return jsonify({"success": True, "redirect": "/parent/dashboard"})
            else:
                return redirect(url_for('parent_dashboard'))
        else:
            error = "Invalid email or password"
            if request.is_json:
                return jsonify({"success": False, "error": error}), 401
            else:
                return render_template('parent_login.html', error=error)
    
    return render_template('parent_login.html')

@app.route('/parent/register', methods=['GET', 'POST'])
def parent_register():
    """Parent registration"""
    if request.method == 'POST':
        data = request.get_json() if request.is_json else request.form
        name = data.get('name')
        email = data.get('email')
        password = data.get('password')
        
        if Parent.query.filter_by(email=email).first():
            error = "Email already registered"
            if request.is_json:
                return jsonify({"success": False, "error": error}), 400
            else:
                return render_template('parent_register.html', error=error)
        
        parent = Parent(
            name=name,
            email=email,
            password_hash=generate_password_hash(password),
            communication_preferences=json.dumps({
                "email_reports": True,
                "push_notifications": True,
                "weekly_summary": True,
                "achievement_alerts": True
            }),
            monitoring_settings=json.dumps({
                "real_time_notifications": True,
                "struggle_alerts": True,
                "achievement_celebrations": True,
                "daily_summary": True
            })
        )
        db.session.add(parent)
        db.session.commit()
        
        login_user(parent)
        
        if request.is_json:
            return jsonify({"success": True, "redirect": "/parent/dashboard"})
        else:
            return redirect(url_for('parent_dashboard'))
    
    return render_template('parent_register.html')

@app.route('/child/login', methods=['GET', 'POST'])
def child_login():
    """Child login (simplified - select from parent's children)"""
    if request.method == 'POST':
        data = request.get_json() if request.is_json else request.form
        child_id = data.get('child_id')
        
        child = Child.query.get(child_id)
        if child:
            session['user_type'] = 'child'
            session['user_id'] = child.id
            session['user_name'] = child.name
            session['parent_id'] = child.parent_id
            
            child.last_activity = datetime.utcnow()
            db.session.commit()
            
            if request.is_json:
                return jsonify({"success": True, "redirect": "/child/dashboard"})
            else:
                return redirect(url_for('child_dashboard'))
        else:
            error = "Child not found"
            if request.is_json:
                return jsonify({"success": False, "error": error}), 404
    
    children = Child.query.all()
    return render_template('child_login.html', children=children)

@app.route('/logout')
def logout():
    """Logout for both parents and children"""
    logout_user()
    session.clear()
    return redirect(url_for('index'))

# =============================================================================
# CHILD INTERFACE ROUTES
# =============================================================================

@app.route('/child/dashboard')
def child_dashboard():
    """Child's main learning dashboard"""
    if session.get('user_type') != 'child':
        return redirect(url_for('child_login'))
    
    child_id = session.get('user_id')
    child = Child.query.get(child_id)
    if not child:
        return redirect(url_for('child_login'))
    
    week_activities = HeggertyCurriculumEngine.get_week_activities(child.current_week, child.age)
    
    progress_data = {}
    for skill in HeggertyCurriculumEngine.SKILLS:
        progress_data[skill.name] = AdaptiveLearningEngine.calculate_mastery_level(child_id, skill.name)
    
    recommendation = AdaptiveLearningEngine.recommend_next_activity(child_id)
    
    return render_template('child_dashboard.html', 
                         child=child, 
                         activities=week_activities,
                         progress=progress_data,
                         recommendation=recommendation)

@app.route('/child/activity/<activity_type>')
def start_activity(activity_type):
    """Start a specific learning activity"""
    if session.get('user_type') != 'child':
        return redirect(url_for('child_login'))
    
    child_id = session.get('user_id')
    child = Child.query.get(child_id)
    
    learning_session = LearningSession(
        child_id=child_id,
        session_type=activity_type,
        created_at=datetime.utcnow()
    )
    db.session.add(learning_session)
    db.session.commit()
    
    session['current_session_id'] = learning_session.id
    
    # Notify parent of activity start
    socketio.emit('child_activity_started', {
        'child_id': child_id,
        'child_name': child.name,
        'activity_type': activity_type,
        'timestamp': datetime.utcnow().isoformat()
    }, room=f'parent_{child.parent_id}')
    
    return render_template(f'activities/{activity_type}.html', child=child, session_id=learning_session.id)

@app.route('/child/activity/<activity_type>/complete', methods=['POST'])
def complete_activity(activity_type):
    """Complete a learning activity and record results"""
    if session.get('user_type') != 'child':
        return jsonify({"error": "Not authenticated"}), 401
    
    child_id = session.get('user_id')
    session_id = session.get('current_session_id')
    
    data = request.get_json()
    accuracy = data.get('accuracy', 0.0)
    engagement = data.get('engagement', 0.0)
    activities_completed = data.get('activities_completed', 1)
    stars_earned = data.get('stars_earned', 1)
    
    if session_id:
        learning_session = LearningSession.query.get(session_id)
        if learning_session:
            learning_session.actual_duration = data.get('duration', 10)
            learning_session.activities_completed = activities_completed
            learning_session.overall_accuracy = accuracy
            learning_session.engagement_score = engagement
            learning_session.stars_earned = stars_earned
            learning_session.completion_status = 'completed'
            learning_session.session_ended = datetime.utcnow()
            
            child = Child.query.get(child_id)
            child.total_stars += stars_earned
            child.last_activity = datetime.utcnow()
            
            # Update streak
            last_session = LearningSession.query.filter_by(child_id=child_id)\
                .filter(LearningSession.id != session_id)\
                .order_by(LearningSession.created_at.desc()).first()
            
            if last_session and (datetime.utcnow() - last_session.created_at).days <= 1:
                child.streak_days += 1
                child.longest_streak = max(child.longest_streak, child.streak_days)
            else:
                child.streak_days = 1
            
            db.session.commit()
            
            # Notify parent of completion
            socketio.emit('child_activity_completed', {
                'child_id': child_id,
                'child_name': child.name,
                'activity_type': activity_type,
                'accuracy': accuracy,
                'engagement': engagement,
                'stars_earned': stars_earned,
                'timestamp': datetime.utcnow().isoformat()
            }, room=f'parent_{child.parent_id}')
    
    return jsonify({
        "success": True,
        "stars_earned": stars_earned,
        "message": "Great job! Keep learning!"
    })

# =============================================================================
# PARENT INTERFACE ROUTES
# =============================================================================

@app.route('/parent/dashboard')
@login_required
def parent_dashboard():
    """Parent monitoring dashboard"""
    parent = current_user
    
    children_data = []
    for child in parent.children:
        progress_data = {}
        for skill in HeggertyCurriculumEngine.SKILLS:
            progress_data[skill.name] = AdaptiveLearningEngine.calculate_mastery_level(child.id, skill.name)
        
        recent_sessions = LearningSession.query.filter_by(child_id=child.id)\
            .filter(LearningSession.created_at >= datetime.utcnow() - timedelta(days=7))\
            .order_by(LearningSession.created_at.desc())\
            .limit(5).all()
        
        children_data.append({
            'child': child,
            'progress': progress_data,
            'recent_sessions': recent_sessions,
            'recommendation': AdaptiveLearningEngine.recommend_next_activity(child.id)
        })
    
    return render_template('parent_dashboard.html', parent=parent, children_data=children_data)

@app.route('/parent/child/<int:child_id>')
@login_required
def child_detail(child_id):
    """Detailed view of specific child's progress"""
    child = Child.query.get_or_404(child_id)
    
    if child.parent_id != current_user.id:
        return redirect(url_for('parent_dashboard'))
    
    progress_records = PhonemicProgress.query.filter_by(child_id=child_id)\
        .order_by(PhonemicProgress.last_practiced.desc()).all()
    
    learning_sessions = LearningSession.query.filter_by(child_id=child_id)\
        .order_by(LearningSession.created_at.desc())\
        .limit(20).all()
    
    voice_interactions = VoiceInteraction.query.filter_by(child_id=child_id)\
        .order_by(VoiceInteraction.interaction_timestamp.desc())\
        .limit(10).all()
    
    return render_template('child_detail.html', 
                         child=child, 
                         progress_records=progress_records,
                         learning_sessions=learning_sessions,
                         voice_interactions=voice_interactions)

@app.route('/parent/add_child', methods=['GET', 'POST'])
@login_required
def add_child():
    """Add a new child to parent's account"""
    if request.method == 'POST':
        data = request.get_json() if request.is_json else request.form
        
        child = Child(
            parent_id=current_user.id,
            name=data.get('name'),
            age=int(data.get('age')),
            avatar=data.get('avatar', '🌟'),
            grade_level=data.get('grade_level'),
            learning_style=data.get('learning_style', 'mixed'),
            attention_span_minutes=int(data.get('attention_span', 15)),
            motivation_factors=json.dumps({
                "stars": True,
                "praise": True,
                "challenges": int(data.get('age', 5)) > 6,
                "social_interaction": True
            })
        )
        db.session.add(child)
        db.session.commit()
        
        if request.is_json:
            return jsonify({"success": True, "child_id": child.id})
        else:
            return redirect(url_for('parent_dashboard'))
    
    return render_template('add_child.html')

@app.route('/parent/reports/<int:child_id>')
@login_required
def generate_report(child_id):
    """Generate comprehensive progress report"""
    child = Child.query.get_or_404(child_id)
    
    if child.parent_id != current_user.id:
        return redirect(url_for('parent_dashboard'))
    
    # Generate comprehensive report data
    report_data = {
        'child': child,
        'generated_at': datetime.utcnow(),
        'progress_summary': {},
        'recent_sessions': [],
        'skill_analysis': {},
        'recommendations': []
    }
    
    # Calculate progress for each skill
    for skill in HeggertyCurriculumEngine.SKILLS:
        mastery_level = AdaptiveLearningEngine.calculate_mastery_level(child.id, skill.name)
        report_data['progress_summary'][skill.name] = {
            'mastery_level': mastery_level,
            'status': 'mastered' if mastery_level >= 80 else 'developing' if mastery_level >= 50 else 'beginning'
        }
    
    # Get recent sessions
    report_data['recent_sessions'] = LearningSession.query.filter_by(child_id=child.id)\
        .order_by(LearningSession.created_at.desc())\
        .limit(10).all()
    
    # Generate recommendations
    recommendation = AdaptiveLearningEngine.recommend_next_activity(child.id)
    report_data['recommendations'].append({
        'type': 'next_activity',
        'content': recommendation
    })
    
    return render_template('progress_report.html', report=report_data)

# =============================================================================
# API ROUTES
# =============================================================================

@app.route('/api/voice/listen', methods=['POST'])
def api_voice_listen():
    """API endpoint for voice recognition"""
    if session.get('user_type') != 'child':
        return jsonify({"error": "Not authenticated"}), 401
    
    data = request.get_json()
    expected_response = data.get('expected_response')
    timeout = data.get('timeout', 5)
    
    voice_processor = VoiceProcessor()
    response = voice_processor.listen_for_response(timeout)
    
    # Log voice interaction
    child_id = session.get('user_id')
    session_id = session.get('current_session_id')
    
    voice_interaction = VoiceInteraction(
        child_id=child_id,
        session_id=session_id,
        interaction_type='phonemic_response',
        prompt_given=data.get('prompt', ''),
        expected_response=expected_response,
        actual_response=response,
        recognition_confidence=0.8 if response else 0.0,
        success_achieved=bool(response and expected_response and expected_response.lower() in response.lower()),
        interaction_timestamp=datetime.utcnow()
    )
    db.session.add(voice_interaction)
    db.session.commit()
    
    return jsonify({
        "success": bool(response),
        "response": response,
        "accuracy": 1.0 if voice_interaction.success_achieved else 0.0
    })

@app.route('/api/speak', methods=['POST'])
def api_speak():
    """API endpoint for text-to-speech"""
    data = request.get_json()
    text = data.get('text', '')
    
    voice_processor = VoiceProcessor()
    voice_processor.speak_instruction(text)
    
    return jsonify({"success": True})

@app.route('/api/progress/<int:child_id>')
def api_child_progress(child_id):
    """API endpoint for child progress data"""
    # Check authentication - parent or child access
    if current_user.is_authenticated:
        # Parent access
        child = Child.query.get_or_404(child_id)
        if child.parent_id != current_user.id:
            return jsonify({"error": "Access denied"}), 403
    elif session.get('user_type') == 'child' and session.get('user_id') == child_id:
        # Child accessing their own data
        child = Child.query.get_or_404(child_id)
    else:
        return jsonify({"error": "Not authenticated"}), 401
    
    progress_data = {}
    for skill in HeggertyCurriculumEngine.SKILLS:
        progress_data[skill.name] = AdaptiveLearningEngine.calculate_mastery_level(child_id, skill.name)
    
    return jsonify({
        "child_id": child_id,
        "progress": progress_data,
        "current_week": child.current_week,
        "total_stars": child.total_stars,
        "streak_days": child.streak_days
    })

# =============================================================================
# WEBSOCKET EVENTS
# =============================================================================

@socketio.on('connect')
def handle_connect():
    """Handle WebSocket connection"""
    if current_user.is_authenticated:
        join_room(f'parent_{current_user.id}')
        emit('connected', {'message': 'Connected to parent monitoring'})
    elif session.get('user_type') == 'child':
        child_id = session.get('user_id')
        parent_id = session.get('parent_id')
        join_room(f'child_{child_id}')
        
        # Notify parent that child is online
        emit('child_online', {
            'child_id': child_id,
            'timestamp': datetime.utcnow().isoformat()
        }, room=f'parent_{parent_id}')

@socketio.on('disconnect')
def handle_disconnect():
    """Handle WebSocket disconnection"""
    if session.get('user_type') == 'child':
        child_id = session.get('user_id')
        parent_id = session.get('parent_id')
        
        # Notify parent that child is offline
        emit('child_offline', {
            'child_id': child_id,
            'timestamp': datetime.utcnow().isoformat()
        }, room=f'parent_{parent_id}')

@socketio.on('start_monitoring')
def handle_start_monitoring(data):
    """Handle parent starting live monitoring"""
    if current_user.is_authenticated:
        child_id = data.get('child_id')
        child = Child.query.get(child_id)
        
        if child and child.parent_id == current_user.id:
            # Update current session to indicate live monitoring
            current_session = LearningSession.query.filter_by(
                child_id=child_id,
                completion_status='in_progress'
            ).first()
            
            if current_session:
                current_session.parent_live_monitoring = True
                db.session.commit()
            
            emit('monitoring_started', {
                'child_id': child_id,
                'child_name': child.name
            })

# =============================================================================
# TEMPLATE FUNCTIONS
# =============================================================================

@app.template_filter('json_loads')
def json_loads_filter(s):
    """Template filter to parse JSON strings"""
    try:
        return json.loads(s) if s else {}
    except:
        return {}

@app.template_filter('timeago')
def timeago_filter(dt):
    """Template filter for time ago formatting"""
    if not dt:
        return "Never"
    
    diff = datetime.utcnow() - dt
    
    if diff.days > 0:
        return f"{diff.days} day{'s' if diff.days != 1 else ''} ago"
    elif diff.seconds > 3600:
        hours = diff.seconds // 3600
        return f"{hours} hour{'s' if hours != 1 else ''} ago"
    elif diff.seconds > 60:
        minutes = diff.seconds // 60
        return f"{minutes} minute{'s' if minutes != 1 else ''} ago"
    else:
        return "Just now"

# =============================================================================
# DEMO DATA INITIALIZATION
# =============================================================================

def init_demo_data():
    """Initialize demo data for testing"""
    if Parent.query.first():
        return  # Data already exists
    
    # Create demo parent
    demo_parent = Parent(
        name="Sarah Johnson",
        email="demo@elementalgenius.com",
        password_hash=generate_password_hash("demo123"),
        subscription_tier="premium",
        communication_preferences=json.dumps({
            "email_reports": True,
            "push_notifications": True,
            "weekly_summary": True,
            "achievement_alerts": True
        }),
        monitoring_settings=json.dumps({
            "real_time_notifications": True,
            "struggle_alerts": True,
            "achievement_celebrations": True,
            "daily_summary": True
        })
    )
    db.session.add(demo_parent)
    db.session.flush()
    
    # Create demo children
    children_data = [
        {"name": "Emma", "age": 5, "avatar": "🌟", "current_week": 8, "grade_level": "Pre-K"},
        {"name": "Marcus", "age": 7, "avatar": "🚀", "current_week": 15, "grade_level": "1st"},
        {"name": "Sofia", "age": 4, "avatar": "🦄", "current_week": 3, "grade_level": "Pre-K"},
        {"name": "Aiden", "age": 9, "avatar": "🎯", "current_week": 25, "grade_level": "3rd"}
    ]
    
    for child_data in children_data:
        child = Child(
            parent_id=demo_parent.id,
            name=child_data["name"],
            age=child_data["age"],
            avatar=child_data["avatar"],
            current_week=child_data["current_week"],
            grade_level=child_data["grade_level"],
            total_stars=random.randint(50, 200),
            streak_days=random.randint(1, 14),
            longest_streak=random.randint(5, 21),
            learning_style=random.choice(["visual", "auditory", "kinesthetic", "mixed"]),
            attention_span_minutes=random.randint(8, 25),
            learning_velocity=random.uniform(0.8, 1.3),
            motivation_factors=json.dumps({
                "stars": True,
                "praise": True,
                "challenges": child_data["age"] > 6,
                "social_interaction": random.choice([True, False])
            }),
            skill_strengths=json.dumps({
                "rhyming": random.uniform(0.7, 0.95),
                "onset_fluency": random.uniform(0.6, 0.9),
                "blending": random.uniform(0.5, 0.85)
            }),
            skill_challenges=json.dumps({
                "segmenting": random.uniform(0.3, 0.7),
                "substituting": random.uniform(0.2, 0.6)
            })
        )
        db.session.add(child)
        db.session.flush()
        
        # Generate sample progress data
        skills = ["rhyming", "onset_fluency", "blending", "isolating_final", "segmenting"]
        for skill in skills:
            if child_data["current_week"] >= HeggertyCurriculumEngine.SKILLS[skills.index(skill) if skills.index(skill) < len(HeggertyCurriculumEngine.SKILLS) else 0].week_start:
                progress = PhonemicProgress(
                    child_id=child.id,
                    skill_type=skill,
                    week_number=random.randint(1, child_data["current_week"]),
                    mastery_level=random.uniform(40.0, 95.0),
                    accuracy_percentage=random.uniform(60.0, 98.0),
                    attempts_total=random.randint(10, 50),
                    attempts_correct=random.randint(5, 45),
                    voice_recognition_accuracy=random.uniform(0.75, 0.95),
                    voice_confidence_scores=json.dumps([random.uniform(0.6, 0.9) for _ in range(5)])
                )
                db.session.add(progress)
        
        # Generate sample learning sessions
        for i in range(random.randint(5, 15)):
            session_date = datetime.utcnow() - timedelta(days=random.randint(0, 30))
            session = LearningSession(
                child_id=child.id,
                session_type=random.choice(["phonemic_awareness", "nursery_rhyme", "mixed_activities"]),
                planned_duration=random.randint(10, 25),
                actual_duration=random.randint(8, 30),
                completion_status="completed",
                activities_planned=random.randint(3, 8),
                activities_completed=random.randint(2, 8),
                overall_accuracy=random.uniform(0.6, 0.95),
                engagement_score=random.uniform(6.0, 9.5),
                stars_earned=random.randint(1, 5),
                session_started=session_date,
                session_ended=session_date + timedelta(minutes=random.randint(8, 30)),
                created_at=session_date
            )
            db.session.add(session)
    
    db.session.commit()
    logger.info("Demo data initialized successfully!")

# =============================================================================
# APPLICATION STARTUP
# =============================================================================

def create_app():
    """Application factory function"""
    with app.app_context():
        db.create_all()
        init_demo_data()
    return app

if __name__ == '__main__':
    # Create tables and initialize data
    with app.app_context():
        db.create_all()
        init_demo_data()
    
    # Print startup information
    print("=" * 60)
    print("🧠✨ ELEMENTAL GENIUS EDUCATIONAL PLATFORM ✨🧠")
    print("=" * 60)
    print(f"🐧 Operating System: openSUSE Leap 15.6")
    print(f"🐍 Python Version: 3.11.3")
    print(f"🌐 Framework: Flask 3.0.0")
    print(f"💾 Database: SQLite (Development)")
    print(f"🔊 Voice Processing: Available" if VoiceProcessor().voice_available else "🔇 Voice Processing: Unavailable")
    print("=" * 60)
    print("📚 Dr. Michael Heggerty's Phonemic Awareness Curriculum")
    print("👨‍👩‍👧‍👦 Real-time Parent Monitoring")
    print("🤖 AI-Powered Adaptive Learning")
    print("🎯 Ages 3-13+ Educational Content")
    print("=" * 60)
    print("🔐 Demo Login Credentials:")
    print("   Email: demo@elementalgenius.com")
    print("   Password: demo123")
    print("=" * 60)
    print("🚀 Starting application...")
    print("   Local URL: http://localhost:5000")
    print("   Network URL: http://0.0.0.0:5000")
    print("=" * 60)
    
    # Start the application
    socketio.run(app, host='0.0.0.0', port=5000, debug=True)