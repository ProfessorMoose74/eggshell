from flask import Flask, jsonify, request
from config import Config
from models import db, User, Subscription
from auth.google_play_verifier import verify_google_play_purchase

app = Flask(__name__)
app.config.from_object(Config)
db.init_app(app)

@app.route('/')
def index():
    return "Welcome to the Elemental Genius Backend!"

@app.route('/api/v1/subscription/verify-google-play', methods=['POST'])
def verify_subscription():
    """
    Endpoint for the client app to send purchase details for verification.
    """
    data = request.get_json()
    if not data or 'token' not in data or 'productId' not in data:
        return jsonify({'error': 'Missing purchase token or product ID'}), 400

    purchase_token = data['token']
    product_id = data['productId']
    user_id = 1 # This should come from a real authenticated user session

    verification_result = verify_google_play_purchase(
        package_name=app.config['GOOGLE_PLAY_PACKAGE_NAME'],
        product_id=product_id,
        purchase_token=purchase_token
    )

    if verification_result.get('verified'):
        # Find the user
        user = db.session.get(User, user_id)
        if not user:
            return jsonify({'error': 'User not found'}), 404
        
        # Create or update the subscription record in the database
        subscription = Subscription.query.filter_by(user_id=user.id).first()
        if not subscription:
            subscription = Subscription(user_id=user.id)
        
        subscription.google_product_id = verification_result['product_id']
        subscription.google_purchase_token = purchase_token
        subscription.expiry_time = verification_result['expiry_time']
        subscription.is_active = True
        
        db.session.add(subscription)
        db.session.commit()
        
        return jsonify({
            'status': 'success',
            'message': 'Subscription verified and activated.',
            'expiry_date': verification_result['expiry_time'].isoformat()
        }), 200
    else:
        return jsonify({
            'status': 'failed',
            'message': 'Subscription verification failed.',
            'reason': verification_result.get('reason')
        }), 400

if __name__ == '__main__':
    with app.app_context():
        db.create_all()
    app.run(debug=True)