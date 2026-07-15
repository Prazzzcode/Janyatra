import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/animated_widgets.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/assistant_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';

class _Message {
  final String text;
  final bool fromUser;
  final List<String> suggestions;

  const _Message(this.text, {this.fromUser = false, this.suggestions = const []});
}

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  static const _service = AssistantService();

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <_Message>[];
  bool _thinking = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  AssistantContext _context() => AssistantContext(
        user: ref.read(currentUserProvider).value,
        trips: ref.read(userTripsProvider).value ?? const [],
        stops: ref.read(stopsProvider).value ?? const [],
        routes: ref.read(routesProvider).value ?? const [],
        isNe: context.locale.languageCode == 'ne',
      );

  @override
  Widget build(BuildContext context) {
    // Greet on the first build, once the providers have something to say.
    if (_messages.isEmpty) {
      final welcome = _service.welcome(_context());
      _messages.add(_Message(welcome.text, suggestions: welcome.suggestions));
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.md,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(Icons.auto_awesome_rounded,
                  size: 17, color: context.colors.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Yatra Assistant',
                    style: context.text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  'Works offline',
                  style: context.text.bodySmall
                      ?.copyWith(color: context.semantic.success),
                ),
              ],
            ),
          ],
        ),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _messages.length + (_thinking ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) return const _Typing();
                return _Bubble(
                  message: _messages[i],
                  onSuggestion: _send,
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      inputFormatters: Validators.noteFormatters,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Ask about fares, trips, your card…',
                      ),
                      onSubmitted: _send,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    height: 52,
                    width: 52,
                    child: FilledButton(
                      onPressed: () => _send(_controller.text),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: const Icon(Icons.arrow_upward_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _thinking) return;

    _controller.clear();
    setState(() {
      _messages.add(_Message(text, fromUser: true));
      _thinking = true;
    });
    _scrollToEnd();

    // A beat of latency: an answer that lands instantly reads as canned, even
    // when it is a real lookup against real data.
    await Future.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;

    final reply = _service.ask(text, _context());
    setState(() {
      _thinking = false;
      _messages.add(_Message(reply.text, suggestions: reply.suggestions));
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }
}

class _Bubble extends StatelessWidget {
  final _Message message;
  final void Function(String) onSuggestion;

  const _Bubble({required this.message, required this.onSuggestion});

  @override
  Widget build(BuildContext context) {
    final mine = message.fromUser;

    return FadeSlideIn(
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            decoration: BoxDecoration(
              color: mine
                  ? context.colors.primary
                  : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(AppRadius.lg).copyWith(
                bottomRight: mine ? const Radius.circular(4) : null,
                bottomLeft: mine ? null : const Radius.circular(4),
              ),
              border: mine
                  ? null
                  : Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(
              message.text,
              style: context.text.bodyMedium?.copyWith(
                color: mine ? Colors.white : context.colors.onSurface,
                height: 1.4,
              ),
            ),
          ),
          if (message.suggestions.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final s in message.suggestions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => onSuggestion(s),
                    labelStyle: context.text.labelMedium
                        ?.copyWith(color: context.colors.primary),
                    side: BorderSide(
                      color: context.colors.primary.withValues(alpha: 0.35),
                    ),
                    backgroundColor:
                        context.colors.primary.withValues(alpha: 0.06),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: SizedBox(
          width: 34,
          height: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: context.colors.onSurfaceVariant
                        .withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
