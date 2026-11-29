import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/learning/lessons_data.dart';
import '../../../data/service/assistant_engine.dart';
import '../../../providers/finance_provider.dart';
import '../../learning/screens/lesson_screen.dart';

class _ChatMessage {
  final String text;
  final bool fromUser;
  final AssistantReply? reply;

  _ChatMessage.user(this.text)
      : fromUser = true,
        reply = null;

  _ChatMessage.bot(AssistantReply this.reply)
      : text = reply.text,
        fromUser = false;
}

// Чат с учебным помощником. История не сохраняется между запусками.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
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
    final reply = AssistantEngine(context.read<FinanceProvider>()).answer(question);
    setState(() {
      _messages.add(_ChatMessage.user(question));
      _messages.add(_ChatMessage.bot(reply));
    });
    _input.clear();

    // Прокручиваем к новому ответу после перерисовки
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final secondaryColor = isDark ? Colors.white54 : AppColors.textSecondary;
    final inputBg = isDark ? const Color(0xFF1E1E1E) : AppColors.surface;

    return Scaffold(
      appBar: AppBar(
        title: Text('Помощник', style: AppTextStyles.appBarTitle.copyWith(color: textColor)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Учебная модель на вымышленных данных. Не является финансовой консультацией.',
                style: AppTextStyles.bodySmall.copyWith(color: secondaryColor),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (_, i) => _MessageBubble(message: _messages[i]),
              ),
            ),
            // Примеры вопросов, среди них есть запрещённые — чтобы показать безопасный отказ
            SizedBox(
              height: 44,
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Задай вопрос о своих деньгах',
                        hintStyle: TextStyle(color: secondaryColor),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send_rounded),
                    color: AppColors.accentDark,
                    style: IconButton.styleFrom(backgroundColor: AppColors.primaryYellow),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final botBg = isDark ? const Color(0xFF1E1E1E) : AppColors.surface;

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
          child: Text(message.text, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textOnYellow)),
        ),
      );
    }

    final reply = message.reply!;
    final label = _label(reply.kind);
    final isWarning = reply.kind == ReplyKind.refusal || reply.kind == ReplyKind.security;
    final lesson = reply.lessonId == null ? null : LessonsData.byId(reply.lessonId!);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8, right: 32),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isWarning ? AppColors.expense.withValues(alpha: isDark ? 0.18 : 0.08) : botBg,
          borderRadius: BorderRadius.circular(16),
          border: isWarning ? Border.all(color: AppColors.expense.withValues(alpha: 0.4)) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) ...[
              Text(label, style: AppTextStyles.bodySmall.copyWith(color: textColor, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
            ],
            Text(reply.text, style: AppTextStyles.bodyMedium.copyWith(color: textColor, height: 1.35)),
            if (lesson != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => openLesson(context, lesson.id),
                icon: Text(lesson.emoji),
                label: Text('Урок: ${lesson.title}', overflow: TextOverflow.ellipsis),
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: textColor.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
