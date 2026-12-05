import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware date helpers. Arabic dates use Arabic month names/digits.
abstract final class AppDateFormat {
  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).toString();

  /// e.g. "Sunday, 29 November 2026".
  static String fullDate(BuildContext context, DateTime date) =>
      DateFormat.yMMMMEEEEd(_locale(context)).format(date);

  static String day(BuildContext context, DateTime date) =>
      DateFormat.d(_locale(context)).format(date);

  static String shortMonth(BuildContext context, DateTime date) =>
      DateFormat.MMM(_locale(context)).format(date);

  /// Short weekday and day number, e.g. "Mon 8".
  static String weekdayAndDay(BuildContext context, DateTime date) =>
      DateFormat('E d', _locale(context)).format(date);

  /// Day and short month, e.g. "8 Jun" (order depends on the language).
  static String monthAndDay(BuildContext context, DateTime date) =>
      DateFormat.MMMd(_locale(context)).format(date);

  /// Whole days between two dates, ignoring the time of day.
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }
}
