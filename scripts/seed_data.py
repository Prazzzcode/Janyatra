"""Seeds the demo database: stops, routes, users, cards and buses.

Cards must be linked to users before settlement_worker.py can charge anyone, so
the demo card UIDs baked into mock_validator.py and the firmware are seeded here
against demo users.

    cd scripts && .venv/bin/python seed_data.py
"""

import os
import sys
import time

import firebase_admin
from firebase_admin import credentials, db

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DATABASE_URL = "https://loldk-bd348-default-rtdb.firebaseio.com/"

cred_path = os.path.join(SCRIPT_DIR, "serviceAccountKey.json")
if not os.path.exists(cred_path):
    sys.exit(f"Missing {cred_path} - download it from the Firebase console.")

cred = credentials.Certificate(cred_path)
firebase_admin.initialize_app(cred, {"databaseURL": DATABASE_URL})

now_ms = int(time.time() * 1000)

stops = [
    {"id": "stop_ratnapark", "name": "Ratna Park", "nameNe": "रत्न पार्क", "lat": 27.702, "lng": 85.312, "zone": "A", "routeIds": ["route_1", "route_3"]},
    {"id": "stop_kamalpokhari", "name": "Kamalpokhari", "nameNe": "कमलपोखरी", "lat": 27.708, "lng": 85.318, "zone": "A", "routeIds": ["route_1"]},
    {"id": "stop_baneshwor", "name": "Baneshwor", "nameNe": "बनेश्वर", "lat": 27.688, "lng": 85.332, "zone": "B", "routeIds": ["route_1", "route_2"]},
    {"id": "stop_koteshwor", "name": "Koteshwor", "nameNe": "कोटेश्वर", "lat": 27.681, "lng": 85.342, "zone": "B", "routeIds": ["route_1"]},
    {"id": "stop_boudha", "name": "Boudha", "nameNe": "बौद्ध", "lat": 27.722, "lng": 85.362, "zone": "C", "routeIds": ["route_2"]},
    {"id": "stop_pashupati", "name": "Pashupati", "nameNe": "पशुपति", "lat": 27.711, "lng": 85.349, "zone": "B", "routeIds": ["route_2"]},
    {"id": "stop_swoyambhu", "name": "Swoyambhu", "nameNe": "स्वयम्भू", "lat": 27.715, "lng": 85.280, "zone": "C", "routeIds": ["route_3"]},
    {"id": "stop_kalanki", "name": "Kalanki", "nameNe": "कलंकी", "lat": 27.685, "lng": 85.270, "zone": "C", "routeIds": ["route_3"]},
    {"id": "stop_thankot", "name": "Thankot", "nameNe": "थानकोट", "lat": 27.670, "lng": 85.240, "zone": "D", "routeIds": ["route_3"]},
    {"id": "stop_lagankhel", "name": "Lagankhel", "nameNe": "लगनखेल", "lat": 27.670, "lng": 85.320, "zone": "B", "routeIds": ["route_2"]},
]

routes = [
    {"id": "route_1", "name": "Ring Road", "nameNe": "रिङ रोड", "stopIds": ["stop_ratnapark", "stop_kamalpokhari", "stop_baneshwor", "stop_koteshwor"], "baseFare": 15, "perKmRate": 6, "color": "#1E88E5"},
    {"id": "route_2", "name": "Chabahil-Boudha", "nameNe": "चाबहिल-बौद्ध", "stopIds": ["stop_pashupati", "stop_boudha"], "baseFare": 15, "perKmRate": 6, "color": "#43A047"},
    {"id": "route_3", "name": "Swoyambhu-Kalanki", "nameNe": "स्वयम्भू-कलंकी", "stopIds": ["stop_swoyambhu", "stop_kalanki", "stop_thankot"], "baseFare": 15, "perKmRate": 6, "color": "#FB8C00"},
]

# The UIDs here must match DEMO_CARDS in mock_validator.py, otherwise the
# settlement worker sees taps from cards that belong to nobody.
users = [
    {
        "uid": "demo_user_001",
        "name": "Aarati Shrestha",
        "phone": "9801000001",
        "type": "regular",
        "balance": 500.0,
        "cardUids": ["04A1B2C3D4", "04B2C3D4E5"],
    },
    {
        "uid": "demo_user_002",
        "name": "Bibek Tamang",
        "phone": "9801000002",
        "type": "student",
        "balance": 500.0,
        "cardUids": ["04C3D4E5F6"],
    },
    {
        "uid": "demo_user_003",
        "name": "Chandra Maharjan",
        "phone": "9801000003",
        "type": "senior",
        "balance": 500.0,
        "cardUids": ["04D4E5F6A7", "04E5F6A7B8"],
    },
]

buses = [
    {
        "id": "bus_001",
        "routeId": "route_1",
        "validatorId": "val_001",
        "status": "active",
        "location": {
            "lat": 27.702,
            "lng": 85.312,
            "speed": 0,
            "bearing": 0,
            "timestamp": now_ms,
        },
        "lastSeen": now_ms,
    },
    {
        "id": "bus_002",
        "routeId": "route_2",
        "validatorId": "val_002",
        "status": "inactive",
        "location": {
            "lat": 27.711,
            "lng": 85.349,
            "speed": 0,
            "bearing": 0,
            "timestamp": now_ms,
        },
        "lastSeen": now_ms,
    },
]

# Crew are keyed by phone, not by Firebase uid: an operator registers a driver
# long before that driver first opens the app, and the uid does not exist until
# they log in. Whoever signs in with one of these numbers gets the crew app
# instead of the passenger app.
#
# Add these as Firebase test phone numbers (Authentication -> Sign-in method ->
# Phone -> Phone numbers for testing) to log in as them without a real SIM.
crew = [
    {
        "phone": "9800000001",
        "name": "Ram Bahadur Thapa",
        "role": "driver",
        "licenseNo": "BA-2-KHA-1234",
    },
    {
        "phone": "9800000002",
        "name": "Sita Kumari Rai",
        "role": "conductor",
    },
]

print("Seeding stops...")
stops_ref = db.reference("stops")
for stop in stops:
    stops_ref.child(stop["id"]).set(stop)
    print(f"  Added: {stop['name']} / {stop['nameNe']}")

print("\nSeeding routes...")
routes_ref = db.reference("routes")
for route in routes:
    routes_ref.child(route["id"]).set(route)
    print(f"  Added: {route['name']} / {route['nameNe']}")

print("\nSeeding users...")
users_ref = db.reference("users")
for user in users:
    users_ref.child(user["uid"]).set(
        {
            "name": user["name"],
            "phone": user["phone"],
            "type": user["type"],
            "balance": user["balance"],
            "cardUids": user["cardUids"],
            # Seeded demo users are pre-verified so their student/senior
            # concessions apply and their balance cap is the verified one. A
            # real sign-up starts 'unverified' and an operator verifies it from
            # the dashboard — the client can never self-verify.
            "kycStatus": "verified",
            "settings": {
                "language": "ne",
                "darkMode": False,
                "notificationsEnabled": True,
                "sosEnabled": True,
            },
            "createdAt": now_ms,
        }
    )
    print(f"  Added: {user['name']} ({user['type']}, रु {user['balance']:.0f})")

print("\nSeeding cards...")
cards_ref = db.reference("cards")
for user in users:
    for card_uid in user["cardUids"]:
        cards_ref.child(card_uid).set(
            {
                "ownerUid": user["uid"],
                "status": "active",
                "type": user["type"],
                "linkedAt": now_ms,
            }
        )
        print(f"  Added: {card_uid} -> {user['name']}")

print("\nSeeding buses...")
buses_ref = db.reference("buses")
for bus in buses:
    bus_id = bus.pop("id")
    buses_ref.child(bus_id).set(bus)
    print(f"  Added: {bus_id} on {bus['routeId']}")

print("\nSeeding crew...")
crew_ref = db.reference("crew")
for member in crew:
    phone = member["phone"]
    crew_ref.child(phone).set(
        {
            "name": member["name"],
            "role": member["role"],
            "licenseNo": member.get("licenseNo"),
            "busId": None,
            "shiftId": None,
        }
    )
    print(f"  Added: {member['name']} ({member['role']}) +977 {phone}")

print("\nDone! Seeded stops, routes, users, cards, buses and crew.")
print("\nLog in as crew with these numbers (register them as Firebase test")
print("phone numbers first, so no real SMS is needed):")
for member in crew:
    print(f"  +977 {member['phone']}  {member['name']} — {member['role']}")
