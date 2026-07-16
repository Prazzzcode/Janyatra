import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_accent.dart';

/// The passenger app's accent colour, persisted across restarts.
///
/// The crew shell deliberately ignores this: flag-blue is a role identity, not
/// a preference. A driver's app should not be able to look like a passenger's.
class AccentNotifier extends StateNotifier<AppAccent> {
  static const _prefsKey = 'app_accent';

  AccentNotifier() : super(AppAccent.ultraviolet) {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppAccent.byName(prefs.getString(_prefsKey));
  }

  Future<void> set(AppAccent accent) async {
    if (accent == state) return;
    state = accent;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, accent.name);
  }
}

final accentProvider =
    StateNotifierProvider<AccentNotifier, AppAccent>((ref) => AccentNotifier());
