import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../models/route.dart';
import '../models/stop.dart';
import '../models/trip.dart';
import '../models/user.dart';

part 'fare_engine.freezed.dart';

class FareEngine {
  static const double defaultBaseFare = 15.0;
  static const double defaultPerKmRate = 6.0;

  /// Distance *along the route*, summing each leg between consecutive stops.
  ///
  /// A straight line between entry and exit understates the real journey (Ring
  /// Road is nowhere near straight) and collapses to zero when a passenger
  /// boards and alights at the same stop. Walking the stop sequence is what
  /// makes the fare read like real metro logic — you pay for the stops you
  /// actually rode past.
  ///
  /// Null when the two stops do not both sit on [route], so callers can fall
  /// back to a straight-line estimate.
  static double? routeDistanceKm({
    required List<Stop> stops,
    required TransitRoute? route,
    required String fromStopId,
    required String toStopId,
  }) {
    if (route == null) return null;

    final i = route.stopIds.indexOf(fromStopId);
    final j = route.stopIds.indexOf(toStopId);
    if (i < 0 || j < 0) return null;

    // Direction of travel does not change the fare.
    final lo = i <= j ? i : j;
    final hi = i <= j ? j : i;

    final byId = {for (final stop in stops) stop.id: stop};

    var total = 0.0;
    for (var k = lo; k < hi; k++) {
      final a = byId[route.stopIds[k]];
      final b = byId[route.stopIds[k + 1]];
      if (a == null || b == null) return null;
      total += haversineKm(a.lat, a.lng, b.lat, b.lng);
    }
    return total;
  }

  /// The first route serving both stops, or null.
  static TransitRoute? findRoute(
      List<TransitRoute> routes, String fromStopId, String toStopId) {
    for (final route in routes) {
      if (route.stopIds.contains(fromStopId) &&
          route.stopIds.contains(toStopId)) {
        return route;
      }
    }
    return null;
  }

  /// Fare estimate between two stops — what the app shows before you travel.
  static FareResult estimate({
    required Stop from,
    required Stop to,
    required UserType userType,
    List<Stop> stops = const [],
    List<TransitRoute> routes = const [],
  }) {
    final route = findRoute(routes, from.id, to.id);
    final alongRoute = routeDistanceKm(
      stops: stops,
      route: route,
      fromStopId: from.id,
      toStopId: to.id,
    );

    final distanceKm =
        alongRoute ?? haversineKm(from.lat, from.lng, to.lat, to.lng);

    return _forDistance(
      distanceKm: distanceKm,
      userType: userType,
      route: alongRoute == null ? null : route,
    );
  }

  /// Fare for a completed trip — what the settlement worker charges.
  /// Mirrors scripts/fare.py's `fare_for_trip`.
  static FareResult calculate({
    required TapEvent tapIn,
    required TapEvent tapOut,
    required UserType userType,
    List<Stop> stops = const [],
    List<TransitRoute> routes = const [],
  }) {
    final route = findRoute(routes, tapIn.stopId, tapOut.stopId);
    final alongRoute = routeDistanceKm(
      stops: stops,
      route: route,
      fromStopId: tapIn.stopId,
      toStopId: tapOut.stopId,
    );

    final distanceKm = alongRoute ??
        haversineKm(tapIn.lat, tapIn.lng, tapOut.lat, tapOut.lng);

    return _forDistance(
      distanceKm: distanceKm,
      userType: userType,
      route: alongRoute == null ? null : route,
    );
  }

  static FareResult _forDistance({
    required double distanceKm,
    required UserType userType,
    TransitRoute? route,
  }) {
    final baseFare = route?.baseFare ?? defaultBaseFare;
    final perKmRate = route?.perKmRate ?? defaultPerKmRate;

    final rawFare = baseFare + (distanceKm * perKmRate);
    final finalFare = (rawFare * userType.fareMultiplier).roundToDouble();

    return FareResult(
      distanceKm: distanceKm,
      rawFare: rawFare,
      finalFare: finalFare,
      fareMultiplier: userType.fareMultiplier,
      baseFare: baseFare,
      perKmRate: perKmRate,
    );
  }

  /// Great-circle distance in kilometres.
  static double haversineKm(
      double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _deg2rad(double deg) => deg * pi / 180;
}

@freezed
abstract class FareResult with _$FareResult {
  const factory FareResult({
    required double distanceKm,
    required double rawFare,
    required double finalFare,
    required double fareMultiplier,
    required double baseFare,
    required double perKmRate,
  }) = _FareResult;
}
