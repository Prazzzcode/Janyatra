import firebase_admin
from firebase_admin import credentials, db
import time
import random

# Use the service account key you provided
cred = credentials.Certificate("serviceAccountKey.json")
firebase_admin.initialize_app(cred, {
    'databaseURL': 'https://loldk-bd348-default-rtdb.firebaseio.com/'
})

# Demo card UIDs (from your Mifare Classic 1K cards)
DEMO_CARDS = [
    "04A1B2C3D4",
    "04B2C3D4E5", 
    "04C3D4E5F6",
    "04D4E5F6A7",
    "04E5F6A7B8",
]

# Kathmandu stops for simulation
STOPS = [
    {"id": "stop_ratnapark", "name": "Ratna Park", "lat": 27.702, "lng": 85.312},
    {"id": "stop_kamalpokhari", "name": "Kamalpokhari", "lat": 27.708, "lng": 85.318},
    {"id": "stop_baneshwor", "name": "Baneshwor", "lat": 27.688, "lng": 85.332},
    {"id": "stop_koteshwor", "name": "Koteshwor", "lat": 27.681, "lng": 85.342},
    {"id": "stop_boudha", "name": "Boudha", "lat": 27.722, "lng": 85.362},
    {"id": "stop_pashupati", "name": "Pashupati", "lat": 27.711, "lng": 85.349},
]

BUS_ID = "bus_001"
VALIDATOR_ID = "val_001"

# Track card state (tap_in/tap_out)
card_state = {}

def send_tap(card_uid, stop, event):
    """Send tap event to Firebase"""
    ref = db.reference(f'/validators/{VALIDATOR_ID}/events')
    payload = {
        'uid': card_uid,
        'lat': stop['lat'],
        'lng': stop['lng'],
        'ts': int(time.time() * 1000),
        'event': event,
        'stopId': stop['id'],
        'busId': BUS_ID
    }
    ref.push(payload)
    print(f"[{event.upper()}] {card_uid[-8:]} at {stop['name']}")

def send_location():
    """Send bus GPS location"""
    stop = random.choice(STOPS)
    # Add some noise to simulate movement
    lat = stop['lat'] + random.uniform(-0.001, 0.001)
    lng = stop['lng'] + random.uniform(-0.001, 0.001)
    
    ref = db.reference(f'/buses/{BUS_ID}')
    ref.update({
        'location': {
            'lat': lat,
            'lng': lng,
            'speed': random.uniform(0, 40),
            'bearing': random.uniform(0, 360),
            'timestamp': int(time.time() * 1000)
        },
        'validatorId': VALIDATOR_ID,
        'status': 'active',
        'routeId': 'route_1'
    })

if __name__ == "__main__":
    print("🚌 Janyatra Mock Validator Started")
    print("Press Ctrl+C to stop\n")
    
    # Send initial bus location
    send_location()
    last_location = time.time()
    
    try:
        while True:
            # Send location every 5 seconds
            if time.time() - last_location > 5:
                send_location()
                last_location = time.time()
            
            # Simulate random taps every 3-10 seconds
            if random.random() < 0.15:  # ~15% chance per loop
                card = random.choice(DEMO_CARDS)
                stop = random.choice(STOPS)
                
                # Determine tap type
                if card not in card_state:
                    card_state[card] = 'tap_in'
                    event = 'tap_in'
                else:
                    event = 'tap_out' if card_state[card] == 'tap_in' else 'tap_in'
                    card_state[card] = event
                
                send_tap(card, stop, event)
            
            time.sleep(1)
            
    except KeyboardInterrupt:
        print("\n👋 Mock validator stopped")