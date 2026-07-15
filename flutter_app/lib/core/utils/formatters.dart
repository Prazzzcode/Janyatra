import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../services/fare_engine.dart';

extension AppLocalizationsExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// The locale currently resolved by `MaterialApp`.
  Locale get locale => Localizations.localeOf(this);
}

String formatCurrency(BuildContext context, double amount) {
  return 'रु ${amount.toStringAsFixed(0)}';
}

String formatDistance(double km) {
  if (km < 1) {
    return '${(km * 1000).round()} मि';
  }
  return '${km.toStringAsFixed(1)} किमी';
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  if (hours > 0) {
    return '${hours}घ ${minutes}मि';
  }
  return '${minutes}मि';
}

String formatDateTime(BuildContext context, DateTime dt) {
  return '${dt.day}/${dt.month}/${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

String formatTime(DateTime dt) {
  return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

/// Re-exported so callers do not reimplement the haversine formula.
double calculateHaversine(double lat1, double lng1, double lat2, double lng2) =>
    FareEngine.haversineKm(lat1, lng1, lat2, lng2);
