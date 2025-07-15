import time
from googleapiclient.discovery import build
from google.oauth2 import service_account
from datetime import datetime, timezone

# This function would be called from your API endpoint
def verify_google_play_purchase(package_name, product_id, purchase_token):
    """
    Verifies a purchase with the Google Play Developer API.
    
    Returns:
        A dictionary with verification status and expiry date if successful.
    """
    try:
        # Load credentials from the service account file
        credentials = service_account.Credentials.from_service_account_file(
            'path/to/your/service-account.json', # IMPORTANT: Securely store and load this path
            scopes=['https://www.googleapis.com/auth/androidpublisher']
        )

        androidpublisher = build('androidpublisher', 'v3', credentials=credentials)

        purchase = androidpublisher.purchases().products().get(
            packageName=package_name,
            productId=product_id,
            token=purchase_token
        ).execute()

        if purchase and purchase.get('purchaseState') == 0: # 0 means purchased
            expiry_millis = int(purchase.get('expiryTimeMillis'))
            expiry_datetime = datetime.fromtimestamp(expiry_millis / 1000, tz=timezone.utc)
            
            return {
                'verified': True,
                'expiry_time': expiry_datetime,
                'product_id': product_id
            }
        else:
            return {'verified': False, 'reason': 'Purchase state is not valid.'}

    except Exception as e:
        print(f"Google Play verification failed: {e}")
        return {'verified': False, 'reason': str(e)}