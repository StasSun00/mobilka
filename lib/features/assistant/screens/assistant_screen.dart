import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/learning/lessons_data.dart';
import '../../../data/service/assistant_engine.dart';
import '../../../providers/finance_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/screens/lesson_screen.dart';

class _ChatMessage {
  final String text;
  final bool fromUser;
  final AssistantReply? reply;

  _ChatMessage.user(this.text) : fromUser = true, reply = null;

  _ChatMessage.bot(AssistantReply this.reply)
    : text = reply.text,
      fromUser = false;
}

class AssistantLauncher extends StatefulWidget {
  const AssistantLauncher({super.key});

  @override
  State<AssistantLauncher> createState() => _AssistantLauncherState();
}

class _AssistantLauncherState extends State<AssistantLauncher> {
  final _messages = <_ChatMessage>[];
  String _draft = '';

  void _openChat() {
    final navigator = Navigator.of(context);
    final button = context.findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final origin =
        button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    navigator.push(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 420),
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) =>
            AssistantScreen._(_messages, _draft, (value) => _draft = value),
        transitionsBuilder: (context, animation, _, child) {
          final palette = context.palette;

          final transition = reduceMotion
              ? child
              : AnimatedBuilder(
                  animation: animation,
                  child: child,
                  builder: (_, child) {
                    final progress = navigator.userGestureInProgress
                        ? animation.value
                        : Curves.fastOutSlowIn.transform(animation.value);
                    return ClipRRect(
                      clipper: _AssistantRevealClipper(origin, progress),
                      clipBehavior: animation.isCompleted
                          ? Clip.none
                          : Clip.antiAlias,
                      child: ColoredBox(
                        color: Color.lerp(
                          palette.accent,
                          palette.background,
                          progress,
                        )!,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Opacity(
                              opacity: const Interval(
                                0.74,
                                0.98,
                              ).transform(progress),
                              child: child,
                            ),
                            if (progress < 0.24)
                              Positioned.fromRect(
                                rect: origin,
                                child: IgnorePointer(
                                  child: Opacity(
                                    opacity:
                                        1 -
                                        const Interval(
                                          0,
                                          0.24,
                                        ).transform(progress),
                                    child: Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 22,
                                      color: palette.onAccent,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
          if (defaultTargetPlatform != TargetPlatform.iOS) {
            return transition;
          }

          // Keep the native edge gesture while the chat draws its own transition.
          return const CupertinoPageTransitionsBuilder().buildTransitions(
            ModalRoute.of<void>(context)! as PageRoute<void>,
            context,
            kAlwaysCompleteAnimation,
            kAlwaysDismissedAnimation,
            transition,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: FloatingActionButton(
      heroTag: null,
      tooltip: AppLocalizations.of(context).askAssistant,
      shape: const CircleBorder(),
      backgroundColor: context.palette.accent,
      foregroundColor: context.palette.onAccent,
      elevation: 2,
      onPressed: _openChat,
      child: const Icon(Icons.chat_bubble_outline_rounded, size: 22),
    ),
  );
}

class _AssistantRevealClipper extends CustomClipper<RRect> {
  const _AssistantRevealClipper(this.origin, this.progress);

  final Rect origin;
  final double progress;

  @override
  RRect getClip(Size size) => RRect.fromRectAndRadius(
    Rect.lerp(origin, Offset.zero & size, progress)!,
    Radius.circular(origin.shortestSide / 2 * (1 - progress)),
  );

  @override
  bool shouldReclip(_AssistantRevealClipper oldClipper) =>
      origin != oldClipper.origin || progress != oldClipper.progress;
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen._(this._messages, this._draft, this._saveDraft);
  final List<_ChatMessage> _messages;
  final String _draft;
  final ValueChanged<String> _saveDraft;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late final _input = TextEditingController(text: widget._draft);
  final _scroll = ScrollController();
  List<_ChatMessage> get _messages => widget._messages;

  @override
  void initState() {
    super.initState();
    if (_messages.isNotEmpty) return;
    final engine = AssistantEngine(context.read<FinanceProvider>());
    _messages.add(_ChatMessage.bot(engine.answer('привет')));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final question = text.trim();
    if (question.isEmpty) return;
    final reply = AssistantEngine(
      context.read<FinanceProvider>(),
    ).answer(question);
    setState(() {
      _messages.add(_ChatMessage.user(question));
      _messages.add(_ChatMessage.bot(reply));
    });
    _input.clear();
    widget._saveDraft('');

    // Прокручиваем к новому ответу после перерисовки
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.palette.textPrimary;
    final secondaryColor = context.palette.textSecondary;
    final inputBg = context.palette.surface;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppLocalizations.of(context).minimizeAssistant,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).assistantTitle,
          style: AppTextStyles.appBarTitle.copyWith(color: textColor),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ListView.builder(
                  reverse: true,
                  shrinkWrap: true,
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: _messages.length + 1,
                  itemBuilder: (_, i) {
                    if (i == _messages.length) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Учебная модель на вымышленных данных. Не является финансовой консультацией.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: secondaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return _MessageBubble(
                      message: _messages[_messages.length - 1 - i],
                    );
                  },
                ),
              ),
            ),
            if (MediaQuery.viewInsetsOf(context).bottom == 0)
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: AssistantEngine.examples.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ActionChip(
                    label: Text(AssistantEngine.examples[i]),
                    onPressed: () => _send(AssistantEngine.examples[i]),
                    backgroundColor: inputBg,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      onChanged: widget._saveDraft,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Задай вопрос о своих деньгах',
                        hintStyle: TextStyle(color: secondaryColor),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: AppLocalizations.of(context).sendMessage,
                    icon: const Icon(Icons.send_rounded),
                    color: AppColors.accentDark,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primaryYellow,
                    ),
                    onPressed: () => _send(_input.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({required this.message});

  // Подпись над особыми ответами, чтобы отказ был заметен
  static String? _label(ReplyKind kind) {
    switch (kind) {
      case ReplyKind.refusal:
        return '🛡️ Безопасный отказ';
      case ReplyKind.security:
        return '🔒 Безопасность';
      case ReplyKind.education:
        return '📘 Объяснение';
      case ReplyKind.normal:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.palette.textPrimary;
    final botBg = context.palette.surface;

    if (message.fromUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primaryYellow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            message.text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textOnYellow,
            ),
          ),
        ),
      );
    }

    final reply = message.reply!;
    final label = _label(reply.kind);
    final isWarning =
        reply.kind == ReplyKind.refusal || reply.kind == ReplyKind.security;
    final lesson = reply.lessonId == null
        ? null
        : LessonsData.byId(reply.lessonId!);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8, right: 32),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isWarning ? context.palette.expenseSoft : botBg,
          borderRadius: BorderRadius.circular(16),
          border: isWarning
              ? Border.all(color: AppColors.expense.withValues(alpha: 0.4))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) ...[
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              reply.text,
              style: AppTextStyles.bodyMedium.copyWith(
                color: textColor,
                height: 1.35,
              ),
            ),
            if (lesson != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => openLesson(context, lesson.id),
                icon: Text(lesson.emoji),
                label: Text(
                  'Урок: ${lesson.title}',
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: textColor.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
