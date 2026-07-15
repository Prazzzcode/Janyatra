import 'package:flutter/material.dart';

/// The accent palette. Names are deliberately local — a Nepali user should
/// recognise where each colour comes from.
enum AppAccent {
  crimson('Nepal Crimson', Color(0xFFDC143C)),
  himalaya('Himalayan Blue', Color(0xFF1D4ED8)),
  gurans('Lali Gurans', Color(0xFFE11D48)),
  everest('Everest Teal', Color(0xFF0F766E)),
  saffron('Saffron', Color(0xFFEA580C)),
  machhapuchhre('Machhapuchhre', Color(0xFF6D28D9)),
  terai('Terai Green', Color(0xFF15803D)),
  midnight('Midnight Indigo', Color(0xFF4338CA));

  const AppAccent(this.label, this.seed);

  final String label;
  final Color seed;

  static AppAccent byName(String? name) => AppAccent.values.firstWhere(
        (a) => a.name == name,
        orElse: () => AppAccent.crimson,
      );
}
