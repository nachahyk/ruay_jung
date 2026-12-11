import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/features/recurring/domain/entities/recurring_transaction.dart';

/// "Never" / "Daily" / "Weekly" / "Monthly" / "Yearly".
String repeatLabel(AppLocalizations l10n, RecurrenceFrequency? frequency) => switch (frequency) {
      null => l10n.repeatNever,
      RecurrenceFrequency.daily => l10n.repeatDaily,
      RecurrenceFrequency.weekly => l10n.repeatWeekly,
      RecurrenceFrequency.monthly => l10n.repeatMonthly,
      RecurrenceFrequency.yearly => l10n.repeatYearly,
    };
