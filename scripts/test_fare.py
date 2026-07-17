"""Run: cd scripts && .venv/bin/python test_fare.py"""

from fare import (
    DEFAULT_BASE_FARE,
    calculate_fare,
    fare_for_trip,
    find_route_for_stops,
    haversine_km,
    route_distance_km,
)

STOPS = {
    "stop_ratnapark": {"name": "Ratna Park", "lat": 27.702, "lng": 85.312},
    "stop_kamalpokhari": {"name": "Kamalpokhari", "lat": 27.708, "lng": 85.318},
    "stop_baneshwor": {"name": "Baneshwor", "lat": 27.688, "lng": 85.332},
    "stop_koteshwor": {"name": "Koteshwor", "lat": 27.681, "lng": 85.342},
    "stop_boudha": {"name": "Boudha", "lat": 27.722, "lng": 85.362},
}

ROUTES = {
    "route_1": {
        "id": "route_1",
        "stopIds": [
            "stop_ratnapark",
            "stop_kamalpokhari",
            "stop_baneshwor",
            "stop_koteshwor",
        ],
        "baseFare": 15,
        "perKmRate": 6,
    },
}

failures = []


def check(name, got, want, tol=1e-6):
    ok = abs(got - want) <= tol if isinstance(want, float) else got == want
    print(f"  {'PASS' if ok else 'FAIL'}  {name}: got {got!r}, want {want!r}")
    if not ok:
        failures.append(name)


def tap(stop_id):
    s = STOPS[stop_id]
    return {"stopId": stop_id, "lat": s["lat"], "lng": s["lng"]}


print("route distance walks the stop sequence")
route = ROUTES["route_1"]
legs = (
    haversine_km(27.702, 85.312, 27.708, 85.318)
    + haversine_km(27.708, 85.318, 27.688, 85.332)
    + haversine_km(27.688, 85.332, 27.681, 85.342)
)
along = route_distance_km(STOPS, route, "stop_ratnapark", "stop_koteshwor")
check("Ratnapark->Koteshwor sums 3 legs", along, legs)

straight = haversine_km(27.702, 85.312, 27.681, 85.342)
print(f"  (route {along:.3f} km vs straight line {straight:.3f} km)")
check("route distance exceeds the straight line", along > straight, True)

print("\ndirection does not change the fare")
back = route_distance_km(STOPS, route, "stop_koteshwor", "stop_ratnapark")
check("reverse equals forward", back, along)

print("\nboarding and alighting at the same stop costs the base fare only")
d, raw, fare, _ = fare_for_trip(
    STOPS, ROUTES, "stop_baneshwor", "stop_baneshwor",
    tap("stop_baneshwor"), tap("stop_baneshwor"), "regular",
)
check("same-stop distance", d, 0.0)
check("same-stop fare", fare, DEFAULT_BASE_FARE)

print("\noff-route stops fall back to a straight line")
d, raw, fare, r = fare_for_trip(
    STOPS, ROUTES, "stop_boudha", "stop_koteshwor",
    tap("stop_boudha"), tap("stop_koteshwor"), "regular",
)
check("no shared route", r, None)
check("uses straight line", d, haversine_km(27.722, 85.362, 27.681, 85.342))

print("\nconcessions halve the fare")
d, raw, reg, _ = fare_for_trip(
    STOPS, ROUTES, "stop_ratnapark", "stop_koteshwor",
    tap("stop_ratnapark"), tap("stop_koteshwor"), "regular",
)
_, _, student, _ = fare_for_trip(
    STOPS, ROUTES, "stop_ratnapark", "stop_koteshwor",
    tap("stop_ratnapark"), tap("stop_koteshwor"), "student",
)
_, _, senior, _ = fare_for_trip(
    STOPS, ROUTES, "stop_ratnapark", "stop_koteshwor",
    tap("stop_ratnapark"), tap("stop_koteshwor"), "senior",
)
print(f"  (regular रु {reg:.0f}, student रु {student:.0f}, senior रु {senior:.0f})")
check("student is half of raw", student, float(round(raw * 0.5)))
check("senior matches student", senior, student)

print("\nan unverified concession is not honoured (fare-class fraud gate)")
_, _, student_unverified, _ = fare_for_trip(
    STOPS, ROUTES, "stop_ratnapark", "stop_koteshwor",
    tap("stop_ratnapark"), tap("stop_koteshwor"), "student",
    concession_allowed=False,
)
print(f"  (student without verified KYC pays रु {student_unverified:.0f}, "
      f"same as regular रु {reg:.0f})")
check("unverified student pays the full regular fare", student_unverified, reg)
check("verified student still gets the concession", student, float(round(raw * 0.5)))

print("\nDart parity goldens (these must match fare_engine.dart)")
print(f"  Ratnapark->Koteshwor  route {along:.6f} km")
print(f"  regular रु {reg:.0f}   student रु {student:.0f}")

print("\nhalf-away-from-zero rounding, like Dart's roundToDouble()")
raw2, final2 = calculate_fare(0.0, "regular", {"baseFare": 2.5, "perKmRate": 0})
check("2.5 rounds to 3, not 2", final2, 3.0)

print()
if failures:
    print(f"{len(failures)} FAILED: {failures}")
    raise SystemExit(1)
print("All fare tests passed.")
