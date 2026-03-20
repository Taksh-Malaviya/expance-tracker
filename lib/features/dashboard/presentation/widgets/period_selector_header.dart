import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_period_provider.dart';

class PeriodSelectorHeader extends ConsumerWidget {
  final CustomPeriod period;
  final AppColors colors;
  final StateNotifierProvider<CustomPeriodNotifier, CustomPeriod>
  periodProvider;

  const PeriodSelectorHeader({
    super.key,
    required this.period,
    required this.colors,
    required this.periodProvider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(periodProvider.notifier);
    final theme = Theme.of(context);

    // Dynamic label styling - shrink font if it's too long
    final labelLen = period.label.length;
    final fontSize = labelLen > 15 ? 13.0 : (labelLen > 10 ? 14.0 : 16.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      child: Row(
        children: [
          // ── Left chevron ──────────────────────────────────────────
          _NavChevron(
            icon: Icons.chevron_left_rounded,
            onTap: notifier.previous,
            enabled: true,
            colors: colors,
          ),

          // ── Centre: Period label ──────────────────────────────────
          Expanded(
            child: GestureDetector(
              onTap: !period.isCurrentPeriod ? notifier.reset : null,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    period.label,
                    key: ValueKey(period.label),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: fontSize,
                      color: !period.isCurrentPeriod
                          ? colors.accent
                          : colors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Right chevron ─────────────────────────────────────────
          _NavChevron(
            icon: Icons.chevron_right_rounded,
            onTap: notifier.next,
            enabled: !period.isCurrentPeriod,
            colors: colors,
          ),

          const SizedBox(width: 8),

          // ── 4-Segment Mode Pill ───────────────────────────────────
          _ModePill(
            currentMode: period.mode,
            colors: colors,
            onToggle: (mode) => notifier.setMode(mode),
          ),
        ],
      ),
    );
  }
}

class _NavChevron extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final AppColors colors;

  const _NavChevron({
    required this.icon,
    required this.onTap,
    required this.enabled,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? colors.surface : colors.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? colors.text : colors.textDim,
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final PeriodMode currentMode;
  final AppColors colors;
  final ValueChanged<PeriodMode> onToggle;

  const _ModePill({
    required this.currentMode,
    required this.colors,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PillSegment(
            label: 'D',
            active: currentMode == PeriodMode.daily,
            colors: colors,
            theme: theme,
            onTap: () => onToggle(PeriodMode.daily),
          ),
          const SizedBox(width: 2),
          _PillSegment(
            label: 'W',
            active: currentMode == PeriodMode.weekly,
            colors: colors,
            theme: theme,
            onTap: () => onToggle(PeriodMode.weekly),
          ),
          const SizedBox(width: 2),
          _PillSegment(
            label: 'M',
            active: currentMode == PeriodMode.monthly,
            colors: colors,
            theme: theme,
            onTap: () => onToggle(PeriodMode.monthly),
          ),
          const SizedBox(width: 2),
          _PillSegment(
            label: 'Y',
            active: currentMode == PeriodMode.yearly,
            colors: colors,
            theme: theme,
            onTap: () => onToggle(PeriodMode.yearly),
          ),
        ],
      ),
    );
  }
}

class _PillSegment extends StatelessWidget {
  final String label;
  final bool active;
  final AppColors colors;
  final ThemeData theme;
  final VoidCallback onTap;

  const _PillSegment({
    required this.label,
    required this.active,
    required this.colors,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? colors.text : colors.textSub,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
