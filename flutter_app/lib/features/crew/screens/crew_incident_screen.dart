import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/models/crew.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';

/// Crew-side emergency. A driver in trouble has one hand and three seconds, so
/// SOS is a hold-to-fire button and everything else is a single tap.
class CrewIncidentScreen extends ConsumerStatefulWidget {
  const CrewIncidentScreen({super.key});

  @override
  ConsumerState<CrewIncidentScreen> createState() =>
      _CrewIncidentScreenState();
}

class _CrewIncidentScreenState extends ConsumerState<CrewIncidentScreen> {
  bool _pressed = false;
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final onShift = ref.watch(currentCrewProvider)?.busId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report'),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(
              children: [
                if (!onShift)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 18, color: context.semantic.warning),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Start a shift so the operator knows which bus '
                              'to send help to.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                GestureDetector(
                  onLongPress: _sending ? null : () => _report(IncidentKind.sos),
                  onTapDown: (_) => setState(() => _pressed = true),
                  onTapUp: (_) => setState(() => _pressed = false),
                  onTapCancel: () => setState(() => _pressed = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOut,
                    width: _pressed ? 208 : 192,
                    height: _pressed ? 208 : 192,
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
                          color: AppTheme.danger
                              .withValues(alpha: _pressed ? 0.45 : 0.28),
                          blurRadius: _pressed ? 34 : 22,
                          spreadRadius: _pressed ? 8 : 3,
                        ),
                      ],
                    ),
                    child: Center(
                      child: _sending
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
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.holdToActivate,
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Report a problem',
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
                    for (final kind in [
                      IncidentKind.breakdown,
                      IncidentKind.accident,
                      IncidentKind.harassment,
                      IncidentKind.dispute,
                    ])
                      _IncidentCard(
                        kind: kind,
                        onTap: () => _promptNote(kind),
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

  Future<Position?> _position() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      // A missing fix must not stop an emergency reaching the operator.
      return null;
    }
  }

  Future<void> _promptNote(IncidentKind kind) async {
    final isNe = context.locale.languageCode == 'ne';
    final controller = TextEditingController();

    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isNe ? kind.labelNe : kind.labelEn),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          maxLength: Validators.noteMaxLength,
          inputFormatters: Validators.noteFormatters,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'What happened? (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Send'),
          ),
        ],
      ),
    );

    if (note == null || !mounted) return;
    await _report(kind, note: note);
  }

  Future<void> _report(IncidentKind kind, {String note = ''}) async {
    final crew = ref.read(currentCrewProvider);
    if (crew == null || _sending) return;

    setState(() => _sending = true);
    try {
      final pos = await _position();
      await ref.read(crewServiceProvider).reportIncident(
            crew: crew,
            kind: kind,
            note: note,
            lat: pos?.latitude,
            lng: pos?.longitude,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${kind.labelEn} reported. The operator has been told.'),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

class _IncidentCard extends StatelessWidget {
  final IncidentKind kind;
  final VoidCallback onTap;

  const _IncidentCard({required this.kind, required this.onTap});

  IconData get _icon => switch (kind) {
        IncidentKind.sos => Icons.sos_rounded,
        IncidentKind.breakdown => Icons.build_rounded,
        IncidentKind.accident => Icons.car_crash_rounded,
        IncidentKind.harassment => Icons.report_rounded,
        IncidentKind.dispute => Icons.receipt_long_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final isNe = context.locale.languageCode == 'ne';
    final color = switch (kind) {
      IncidentKind.accident || IncidentKind.harassment =>
        context.semantic.danger,
      _ => context.colors.primary,
    };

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
                child: Icon(_icon, color: color, size: 21),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isNe ? kind.labelNe : kind.labelEn,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
