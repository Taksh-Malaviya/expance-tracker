import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';

enum PeriodMode { daily, weekly, monthly, yearly }

class CustomPeriod {
  final PeriodMode mode;
  final DateTime anchor; // The canonical start date of the period

  const CustomPeriod({required this.mode, required this.anchor});

  /// Inclusive start of the period window.
  DateTime get start {
    switch (mode) {
      case PeriodMode.daily:
        return DateTime(anchor.year, anchor.month, anchor.day);
      case PeriodMode.weekly:
        // Adjust to Monday
        int daysSinceMonday = anchor.weekday - DateTime.monday;
        return DateTime(
          anchor.year,
          anchor.month,
          anchor.day - daysSinceMonday,
        );
      case PeriodMode.monthly:
        return DateTime(anchor.year, anchor.month, 1);
      case PeriodMode.yearly:
        return DateTime(anchor.year, 1, 1);
    }
  }

  /// Exclusive end of the period window.
  DateTime get end {
    switch (mode) {
      case PeriodMode.daily:
        return start.add(const Duration(days: 1));
      case PeriodMode.weekly:
        return start.add(const Duration(days: 7));
      case PeriodMode.monthly:
        return DateTime(start.year, start.month + 1, 1);
      case PeriodMode.yearly:
        return DateTime(start.year + 1, 1, 1);
    }
  }

  /// Human-readable label shown in the header.
  String get label {
    switch (mode) {
      case PeriodMode.daily:
        final now = DateTime.now();
        final s = start;
        if (s.year == now.year && s.month == now.month && s.day == now.day) {
          return 'Today';
        }
        if (s.year == now.year &&
            s.month == now.month &&
            s.day == now.day - 1) {
          return 'Yesterday';
        }
        return DateFormat('d MMM yyyy').format(s);
      case PeriodMode.weekly:
        final e = end.subtract(
          const Duration(days: 1),
        ); // inclusive end for display
        final startFormat = start.year == e.year && start.month == e.month
            ? DateFormat('d')
            : (start.year == e.year
                  ? DateFormat('d MMM')
                  : DateFormat('d MMM yyyy'));
        return '${startFormat.format(start)} - ${DateFormat('d MMM yyyy').format(e)}';
      case PeriodMode.monthly:
        return DateFormat('MMMM yyyy').format(start);
      case PeriodMode.yearly:
        return '${start.year}';
    }
  }

  /// Returns true when this period contains the current moment (cannot go further forward).
  bool get isCurrentPeriod {
    final now = DateTime.now();
    return !now.isBefore(start) && now.isBefore(end);
  }

  CustomPeriod copyWith({PeriodMode? mode, DateTime? anchor}) {
    return CustomPeriod(mode: mode ?? this.mode, anchor: anchor ?? this.anchor);
  }
}

class CustomPeriodNotifier extends StateNotifier<CustomPeriod> {
  CustomPeriodNotifier()
    : super(CustomPeriod(mode: PeriodMode.monthly, anchor: DateTime.now()));

  void setMode(PeriodMode mode) {
    // When switching mode, auto-snap anchor to the current period to avoid edge case confusion.
    state = CustomPeriod(mode: mode, anchor: DateTime.now());
  }

  void previous() {
    final s = state.start;
    DateTime newAnchor;
    switch (state.mode) {
      case PeriodMode.daily:
        newAnchor = s.subtract(const Duration(days: 1));
        break;
      case PeriodMode.weekly:
        newAnchor = s.subtract(const Duration(days: 7));
        break;
      case PeriodMode.monthly:
        newAnchor = DateTime(s.year, s.month - 1, 1);
        break;
      case PeriodMode.yearly:
        newAnchor = DateTime(s.year - 1, 1, 1);
        break;
    }
    state = state.copyWith(anchor: newAnchor);
  }

  void next() {
    if (state.isCurrentPeriod) return; // guard — no future periods
    final s = state.start;
    DateTime newAnchor;
    switch (state.mode) {
      case PeriodMode.daily:
        newAnchor = s.add(const Duration(days: 1));
        break;
      case PeriodMode.weekly:
        newAnchor = s.add(const Duration(days: 7));
        break;
      case PeriodMode.monthly:
        newAnchor = DateTime(s.year, s.month + 1, 1);
        break;
      case PeriodMode.yearly:
        newAnchor = DateTime(s.year + 1, 1, 1);
        break;
    }
    state = state.copyWith(anchor: newAnchor);
  }

  void reset() {
    state = CustomPeriod(mode: state.mode, anchor: DateTime.now());
  }

  void sync(CustomPeriod period) {
    state = period;
  }
}

final dashboardPeriodProvider =
    StateNotifierProvider<CustomPeriodNotifier, CustomPeriod>(
      (ref) => CustomPeriodNotifier(),
    );

final transactionsPeriodProvider =
    StateNotifierProvider<CustomPeriodNotifier, CustomPeriod>(
      (ref) => CustomPeriodNotifier(),
    );
