import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/trip.dart';
import '../../../core/motion/animated_widgets.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/complaint_analyzer.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';

/// Write a complaint in plain words; the analyzer tags it before it is filed,
/// so the operator's queue arrives pre-triaged instead of as a wall of prose.
class ComplaintScreen extends ConsumerStatefulWidget {
  const ComplaintScreen({super.key});

  @override
  ConsumerState<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends ConsumerState<ComplaintScreen> {
  static const _analyzer = ComplaintAnalyzer();

  final _controller = TextEditingController();
  ComplaintAnalysis? _analysis;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Re-classify as they type: the user watches the system understand them,
    // which is the whole point of showing the category at all.
    _controller.addListener(_reanalyze);
  }

  void _reanalyze() {
    final text = _controller.text;
    setState(() {
      _analysis = text.trim().length < 4 ? null : _analyzer.analyze(text);
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_reanalyze);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNe = context.locale.languageCode == 'ne';
    final analysis = _analysis;

    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'What happened?',
                    style: context.text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Write it however you like. We will file it in the right '
                    'place automatically.',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _controller,
                    maxLines: 5,
                    autofocus: true,
                    maxLength: Validators.noteMaxLength,
                    inputFormatters: Validators.noteFormatters,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'The driver was speeding and shouted at me…',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (analysis != null && analysis.category != ComplaintCategory.other)
            FadeSlideIn(
              index: analysis.category.index,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: _AnalysisCard(
                  analysis: analysis,
                  others: _analyzer
                      .allCategories(_controller.text)
                      .where((c) => c != analysis.category)
                      .toList(),
                  isNe: isNe,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            text: 'Submit complaint',
            icon: Icons.send_rounded,
            isLoading: _sending,
            fullWidth: true,
            onPressed:
                _controller.text.trim().length < 4 ? null : _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    final uid = ref.read(authProvider).firebaseUser?.uid;
    if (uid == null) return;

    final analysis = _analyzer.analyze(text);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _sending = true);
    try {
      final trips = ref.read(userTripsProvider).value ?? const <Trip>[];
      final recent = trips.firstOrNull;

      await FirebaseDatabase.instance.ref('alerts/complaints').push().set({
        'userId': uid,
        'text': text,
        'category': analysis.category.name,
        'categoryLabel': analysis.category.label,
        'urgent': analysis.isUrgent,
        'confidence': analysis.confidence,
        'matched': analysis.matched,
        'allCategories':
            _analyzer.allCategories(text).map((c) => c.name).toList(),
        'busId': recent?.busId,
        'tripId': recent?.id,
        'timestamp': ServerValue.timestamp,
        'status': 'open',
      });

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            analysis.isUrgent
                ? 'Filed as ${analysis.category.label} — flagged urgent.'
                : 'Filed as ${analysis.category.label}. Thank you.',
          ),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

class _AnalysisCard extends StatelessWidget {
  final ComplaintAnalysis analysis;
  final List<ComplaintCategory> others;
  final bool isNe;

  const _AnalysisCard({
    required this.analysis,
    required this.others,
    required this.isNe,
  });

  @override
  Widget build(BuildContext context) {
    final urgent = analysis.isUrgent;
    final color = urgent ? context.semantic.danger : context.colors.primary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 17, color: color),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Categorised automatically',
                style: context.text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Spacer(),
              if (urgent)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'URGENT',
                    style: context.text.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SwapIn(
            swapKey: analysis.category,
            child: Text(
              isNe ? analysis.category.labelNe : analysis.category.label,
              style: context.text.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, color: color),
            ),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  'Also:',
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
                for (final c in others)
                  Text(
                    isNe ? c.labelNe : c.label,
                    style: context.text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                  ),
              ],
            ),
          ],
          if (urgent) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Safety complaints skip the queue and go straight to the operator.',
              style: context.text.bodySmall?.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }
}
