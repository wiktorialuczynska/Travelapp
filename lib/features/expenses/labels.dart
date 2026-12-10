import '../../data/expenses.dart';
import '../../l10n/app_localizations.dart';

/// Nazwa osoby na wyjeździe: zalogowana osoba to „Ty” / „You”.
String memberName(L l, Member m) => m.isMe ? l.you : m.name;

/// Nazwa kategorii wydatku w języku aplikacji.
String categoryLabel(L l, ExpenseCategory c) => switch (c) {
  ExpenseCategory.food => l.catFood,
  ExpenseCategory.lodging => l.catLodging,
  ExpenseCategory.transport => l.catTransport,
  ExpenseCategory.tickets => l.catTickets,
  ExpenseCategory.shopping => l.catShopping,
  ExpenseCategory.other => l.catOther,
};
