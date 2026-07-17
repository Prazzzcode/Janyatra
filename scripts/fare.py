"""Fare rules, mirrored from flutter_app/lib/core/services/fare_engine.dart.

Both implementations must agree: the app shows an estimate, the settlement
worker charges the real fare, and a passenger comparing the two at the demo
should see the same number.
"""

import math

DEFAULT_BASE_FARE = 15.0
DEFAULT_PER_KM_RATE = 6.0

# Multiplier applied to the raw fare: 0.5 means a 50% concession.
FARE_MULTIPLIERS = {
    "student": 0.5,
    "senior": 0.5,
    "regular": 1.0,
    "tourist": 1.0,
}


def haversine_km(lat1, lng1, lat2, lng2):
    """Great-circle distance in kilometres."""
    earth_radius_km = 6371.0
    d_lat = math.radians(lat2 - lat1)
    d_lng = math.radians(lng2 - lng1)
    a = (
        math.sin(d_lat / 2) ** 2
        + math.cos(math.radians(lat1))
        * math.cos(math.radians(lat2))
        * math.sin(d_lng / 2) ** 2
    )
    return earth_radius_km * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def _round_half_away_from_zero(value):
    """Dart's `roundToDouble()` rounds halves away from zero.

    Python's built-in `round()` rounds halves to even, so `round(2.5) == 2`.
    Using it here would make the worker undercharge on exact .5 fares.
    """
    return math.floor(value + 0.5) if value >= 0 else math.ceil(value - 0.5)


def find_route_for_stops(routes, from_stop_id, to_stop_id):
    """The first route serving both stops, or None to fall back to defaults."""
    for route in (routes or {}).values():
        stop_ids = route.get("stopIds") or []
        if from_stop_id in stop_ids and to_stop_id in stop_ids:
            return route
    return None


def route_distance_km(stops, route, from_stop_id, to_stop_id):
    """Distance *along the route*, summing each leg between consecutive stops.

    A straight line between the entry and exit coordinates understates the real
    journey (a Ring Road trip is nowhere near a straight line) and collapses to
    zero when a passenger boards and alights at the same stop. Walking the stop
    sequence is what makes the fare "feel like real metro logic": you pay for
    the stops you actually rode past.

    Returns None when the two stops do not both sit on this route, so the
    caller can fall back to a straight-line estimate.
    """
    if not route:
        return None

    stop_ids = route.get("stopIds") or []
    try:
        i = stop_ids.index(from_stop_id)
        j = stop_ids.index(to_stop_id)
    except ValueError:
        return None

    # Direction of travel does not change the fare.
    lo, hi = (i, j) if i <= j else (j, i)

    total = 0.0
    for k in range(lo, hi):
        a = stops.get(stop_ids[k])
        b = stops.get(stop_ids[k + 1])
        if not a or not b:
            return None
        total += haversine_km(a["lat"], a["lng"], b["lat"], b["lng"])
    return total


def calculate_fare(
    distance_km,
    user_type="regular",
    route=None,
    concession_allowed=True,
):
    """Returns (raw_fare, final_fare) for a distance already in kilometres.

    A student/senior concession is only applied when [concession_allowed] is
    True. The settlement worker passes that flag as `kycStatus == 'verified'`,
    so a passenger cannot get half-price fares by simply registering as a
    student — their identity has to be verified first.
    """
    base_fare = float(route["baseFare"]) if route else DEFAULT_BASE_FARE
    per_km_rate = float(route["perKmRate"]) if route else DEFAULT_PER_KM_RATE

    raw_fare = base_fare + (distance_km * per_km_rate)
    multiplier = FARE_MULTIPLIERS.get(user_type, 1.0) if concession_allowed else 1.0
    final_fare = float(_round_half_away_from_zero(raw_fare * multiplier))

    return raw_fare, final_fare


def fare_for_trip(stops, routes, from_stop_id, to_stop_id, tap_in, tap_out,
                  user_type="regular", concession_allowed=True):
    """The fare a completed trip should be charged.

    Prefers route distance; falls back to the straight line between the two tap
    coordinates when the stops share no route (an off-route or unknown stop).
    Returns (distance_km, raw_fare, final_fare, route).
    """
    route = find_route_for_stops(routes, from_stop_id, to_stop_id)
    distance_km = route_distance_km(stops, route, from_stop_id, to_stop_id)

    if distance_km is None:
        distance_km = haversine_km(
            tap_in["lat"], tap_in["lng"], tap_out["lat"], tap_out["lng"]
        )
        route = None

    raw_fare, final_fare = calculate_fare(
        distance_km, user_type, route, concession_allowed
    )
    return distance_km, raw_fare, final_fare, route
