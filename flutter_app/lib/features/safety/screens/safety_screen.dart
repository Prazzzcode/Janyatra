import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/trip.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/motion/animated_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../assistant/screens/complaint_screen.dart';
import '../../auth/providers/auth_provider.dart';

/// Nepal Police emergency number.
const _emergencyNumber = '100';

class SafetyScreen extends ConsumerStatefulWidget {
  const SafetyScreen({super.key});

  @override
  ConsumerState<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends ConsumerState<SafetyScreen> {
  bool _isPressed = false;
  bool _isSending = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.safety),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      // A fixed Column pins the grid below the fold on a laptop viewport, with
      // no way to reach it. Scroll, but still centre the SOS button when there
      // is room to spare.
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.lg),
                PulseRing(
                  color: AppTheme.danger,
                  child: _SosButton(
                    pressed: _isPressed,
                    sending: _isSending,
                    onPressStart: () => setState(() => _isPressed = true),
                    onPressEnd: () => setState(() => _isPressed = false),
                    onLongPress: _triggerSos,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.holdToActivate,
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Safety Features',
                    style: context.text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.7,
                  children: [
                    _FeatureCard(
                      icon: Icons.share_location_rounded,
                      title: l10n.shareLocation,
                      onTap: _shareLocation,
                    ),
                    _FeatureCard(
                      icon: Icons.directions_bus_rounded,
                      title: 'Bus Info',
                      onTap: _showBusInfo,
                    ),
                    _FeatureCard(
                      icon: Icons.phone_in_talk_rounded,
                      title: l10n.emergency,
                      onTap: _callEmergency,
                      isEmergency: true,
                    ),
                    _FeatureCard(
                      icon: Icons.rate_review_rounded,
                      title: 'Report a problem',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ComplaintScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Trip? get _activeTrip => (ref.read(userTripsProvider).value ?? const <Trip>[])
      .where((t) => t.status == TripStatus.active)
      .firstOrNull;

  void _toast(String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<Position?> _position() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _toast('Location permission denied', color: AppTheme.danger);
      return null;
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _triggerSos() async {
    final uid = ref.read(authProvider).firebaseUser?.uid;
    if (uid == null || _isSending) return;

    setState(() => _isSending = true);
    try {
      final position = await _position();
      if (position == null) return;

      await ref.read(firebaseServiceProvider).sendSosAlert(
            userId: uid,
            tripId: _activeTrip?.id ?? 'none',
            lat: position.latitude,
            lng: position.longitude,
          );
      _toast('SOS sent. The operator has your location.',
          color: AppTheme.success);
    } catch (e) {
      _toast('Failed to send SOS: $e', color: AppTheme.danger);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _shareLocation() async {
    final position = await _position();
    if (position == null) return;

    // No share plugin is on the dependency list, so copy a maps link the user
    // can paste anywhere rather than pretend to open a share sheet.
    final link = 'https://maps.google.com/?q=${position.latitude},'
        '${position.longitude}';
    await Clipboard.setData(ClipboardData(text: link));
    _toast('Location link copied to clipboard');
  }

  void _showBusInfo() {
    final trip = _activeTrip;
    if (trip == null) {
      _toast('No active trip');
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Bus ${trip.busId}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Boarded at ${trip.tapIn.stopName}'),
            const SizedBox(height: AppSpacing.xs),
            Text('At ${formatTime(trip.tapIn.timestamp)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: _emergencyNumber);
    if (!await launchUrl(uri)) {
      _toast('Could not open the dialer. Call $_emergencyNumber.',
          color: AppTheme.danger);
    }
  }
}

class _SosButton extends StatelessWidget {
  final bool pressed;
  final bool sending;
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;
  final VoidCallback onLongPress;

  const _SosButton({
    required this.pressed,
    required this.sending,
    required this.onPressStart,
    required this.onPressEnd,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final size = pressed ? 208.0 : 192.0;

    return GestureDetector(
      onLongPress: sending ? null : onLongPress,
      onTapDown: (_) => onPressStart(),
      onTapUp: (_) => onPressEnd(),
      onTapCancel: onPressEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              const Color(0xFFF05252),
              Color.lerp(AppTheme.danger, Colors.black, 0.2)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.danger.withValues(alpha: pressed ? 0.45 : 0.28),
              blurRadius: pressed ? 34 : 22,
              spreadRadius: pressed ? 8 : 3,
            ),
          ],
        ),
        child: Center(
          child: sending
              ? const CircularProgressIndicator(color: Colors.white)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.sos_rounded,
                        color: Colors.white, size: 56),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.sos,
                      style: context.text.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isEmergency;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isEmergency = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isEmergency ? AppTheme.danger : context.colors.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
