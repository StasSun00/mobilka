// lib/features/profile/widgets/budget_categories_list.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/tbank_card.dart';
import '../../../../data/models/budget_category.dart';
import '../../../../providers/finance_provider.dart';
import '../../../../l10n/app_localizations.dart';

class BudgetCategoriesList extends StatefulWidget {
  final List<BudgetCategory> categories;

  const BudgetCategoriesList({super.key, required this.categories});

  @override
  State<BudgetCategoriesList> createState() => _BudgetCategoriesListState();
}

class _BudgetCategoriesListState extends State<BudgetCategoriesList> {
  bool _expanded = false;

  static const int _initialCount = 4;

  void _showQuickEditDialog(BuildContext context, BudgetCategory category) {
    final l10n = AppLocalizations.of(context);
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final baseAmount = provider.convert(category.monthlyLimit.toDouble());
    final controller = TextEditingController(text: baseAmount.toStringAsFixed(2));
    final displayTitle = category.customTitle ?? l10n.categoryTitle(category.category);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(displayTitle, style: AppTextStyles.h3.copyWith(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.newCategoryLimit, style: AppTextStyles.bodySmall.copyWith(color: textColor.withValues(alpha: 0.7))),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                suffixText: provider.currencySymbol,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: const TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              final baseAmt = provider.convertToBase(amount ?? 0.0);
              if (amount != null && amount > 0) {
                ctx.read<FinanceProvider>().updateCategoryLimit(category, baseAmt);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.limitUpdated)),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: AppColors.textOnYellow,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showCategoryEditor(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CategoryEditorSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.read<FinanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    final total = widget.categories.length;
    final visibleCount = _expanded ? total : _initialCount.clamp(0, total);
    final visible = widget.categories.take(visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.budgetManagement,
                style: AppTextStyles.h3.copyWith(color: textColor, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => _showCategoryEditor(context),
              child: Text(l10n.editBudget, style: const TextStyle(color: AppColors.primaryYellow, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visible.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (ctx, index) {
              final cat = visible[index];

              final double actualSpentRaw = provider.getSpentForCategory(cat.category);
              final spent = provider.convert(actualSpentRaw);
              final limit = provider.convert(cat.monthlyLimit.toDouble());
              final progress = cat.monthlyLimit > 0
                  ? (actualSpentRaw / cat.monthlyLimit).clamp(0.0, 1.0)
                  : 0.0;
              final overBudget = actualSpentRaw > cat.monthlyLimit;
              final barColor = overBudget ? AppColors.expense : AppColors.primaryYellow;
              final displayTitle = cat.customTitle ?? l10n.categoryTitle(cat.category);

              return TBankCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? const Color(0xFF2C2C2C)
                                : const Color(0xFFF0F0F0),
                          ),
                          child: Center(
                            child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _showQuickEditDialog(context, cat),
                          child: const Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      displayTitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: isDark ? const Color(0xFF3A3A3A) : AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${spent.toStringAsFixed(2)} ${provider.currencySymbol}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: overBudget ? AppColors.expense : textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '${limit.toStringAsFixed(2)} ${provider.currencySymbol}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (total > _initialCount) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E5E5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _expanded ? l10n.hide : '${l10n.showAllCategories} $total ${l10n.categoriesCount}',
                      key: ValueKey(_expanded),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: textColor, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Редактор категорий (bottom sheet) ────────────────────────────────────────

class _CategoryEditorSheet extends StatefulWidget {
  const _CategoryEditorSheet();

  @override
  State<_CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<_CategoryEditorSheet> {
  bool _showAddForm = false;
  final _titleController = TextEditingController();
  String _selectedEmoji = '📦';

  static const List<String> _emojiOptions = [
    '🛒', '☕', '🛵', '🍕', '🏠', '🚇', '🎬', '🛍️',
    '📚', '💊', '🏋️', '💄', '📱', '🐾', '⛽', '📦',
    '🎮', '✈️', '🎵', '🍔', '💻', '🎁', '🌿', '🎨',
    '🏪', '🚗', '⚽', '🧴', '🍷', '🎯',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final provider = context.watch<FinanceProvider>();
    final categories = provider.budgetCategories;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, scrollController) => Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(l10n.budgetCategoriesTitle, style: AppTextStyles.h3.copyWith(color: textColor)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _showAddForm = !_showAddForm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedRotation(
                            turns: _showAddForm ? 0.125 : 0,
                            duration: const Duration(milliseconds: 250),
                            child: const Icon(Icons.add, size: 16, color: AppColors.textOnYellow),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _showAddForm ? l10n.cancel : l10n.addButton,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textOnYellow,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Форма добавления
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _showAddForm
                  ? _buildAddForm(context, l10n, isDark, textColor, provider)
                  : const SizedBox.shrink(),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: categories.length,
                separatorBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.only(left: 72),
                  child: Divider(height: 1, color: isDark ? Colors.white10 : AppColors.divider),
                ),
                itemBuilder: (ctx2, i) {
                  final cat = categories[i];
                  final displayTitle = cat.customTitle ?? l10n.categoryTitle(cat.category);
                  return Dismissible(
                    key: ValueKey('${cat.title}_$i'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: AppColors.expense.withOpacity(0.1),
                      child: const Icon(Icons.delete_outline, color: AppColors.expense),
                    ),
                    confirmDismiss: (_) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (d) => AlertDialog(
                          backgroundColor: bgColor,
                          title: Text(l10n.deleteCategoryTitle, style: AppTextStyles.h3.copyWith(color: textColor)),
                          content: Text(l10n.deleteCategoryContent(displayTitle), style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(d, false),
                              child: Text(l10n.cancel, style: const TextStyle(color: AppColors.textSecondary)),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(d, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.expense,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text(l10n.deleteGoal),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (_) {
                      context.read<FinanceProvider>().removeBudgetCategory(cat);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.categoryDeleted(displayTitle))),
                      );
                    },
                    child: ListTile(
                      leading: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF0F0F0),
                        ),
                        child: Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 20))),
                      ),
                      title: Text(displayTitle, style: AppTextStyles.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${l10n.limitLabel}: ${provider.convert(cat.monthlyLimit.toDouble()).toStringAsFixed(2)} ${provider.currencySymbol}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                      trailing: Icon(Icons.drag_handle, color: AppColors.textSecondary.withOpacity(0.5)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddForm(BuildContext context, AppLocalizations l10n, bool isDark, Color textColor, FinanceProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _titleController,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: l10n.categoryNameHint,
              prefixIcon: const Icon(Icons.category_outlined, color: AppColors.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryYellow, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.iconColonLabel, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          SizedBox(
            height: 130,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: _emojiOptions.length,
              itemBuilder: (_, i) {
                final emoji = _emojiOptions[i];
                final selected = emoji == _selectedEmoji;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEmoji = emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryYellow : (isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF0F0F0)),
                      borderRadius: BorderRadius.circular(8),
                      border: selected ? Border.all(color: AppColors.primaryYellow, width: 2) : null,
                    ),
                    child: Center(child: Text(emoji, style: const TextStyle(fontSize: 18))),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                provider.addBudgetCategory(title, _selectedEmoji);
                _titleController.clear();
                setState(() {
                  _showAddForm = false;
                  _selectedEmoji = '📦';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.categoryAdded(title))),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryYellow,
                foregroundColor: AppColors.textOnYellow,
                elevation: 0,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(l10n.addCategory, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
