from flask_sqlalchemy import SQLAlchemy
from datetime import datetime, timezone

db = SQLAlchemy()

class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    email = db.Column(db.String(120), unique=True, nullable=False)
    # Add other fields like password hash, name, etc.
    
    subscription = db.relationship('Subscription', backref='user', uselist=False)

class Subscription(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('user.id'), nullable=False)
    
    # Google Play Store fields
    google_product_id = db.Column(db.String(100), nullable=False)
    google_purchase_token = db.Column(db.String(500), unique=True, nullable=False)
    
    start_time = db.Column(db.DateTime, nullable=False, default=lambda: datetime.now(timezone.utc))
    expiry_time = db.Column(db.DateTime, nullable=False)
    is_active = db.Column(db.Boolean, default=True)