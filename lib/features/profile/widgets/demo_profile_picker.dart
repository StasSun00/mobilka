import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../data/models/persona.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/finance_provider.dart';

// Выбор демо-профиля: список профилей, затем подтверждение замены данных
void showDemoProfilePicker(BuildContext context, FinanceProvider provider) {
  final l10n = AppLocalizations.of(context);
  final textColor = context.palette.textPrimary;
  final secondaryColor = context.palette.textSecondary;
  final isRu = provider.locale.languageCode == 'ru';

  showModalBottomSheet(
    context: context,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              l10n.demoProfile,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: textColor,
              ),
            ),
            const Divider(),
            ...Persona.values.map(
              (p) => ListTile(
                leading: Text(p.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(p.title(isRu), style: TextStyle(color: textColor)),
                subtitle: Text(
                  p.description(isRu),
                  style: TextStyle(color: secondaryColor, fontSize: 12),
                ),
                trailing: provider.persona == p
                    ? Icon(Icons.check, color: context.palette.accentText)
                    : null,
                onTap: () async {
                  Navigator.pop(sheetContext);
                  if (provider.persona == p || !context.mounted) return;
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(l10n.switchPersonaTitle),
                      content: Text(l10n.switchPersonaWarning),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: Text(l10n.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: Text(l10n.switchAction),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) await provider.setPersona(p);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}
