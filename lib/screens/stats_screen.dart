import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/checkin_provider.dart';
import '../utils/app_colors.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late DateTime _viewMonth;

  @override
  void initState() {
    super.initState();
    _viewMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  void _prevMonth() => setState(() {
        _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
      });

  void _nextMonth() {
    final now = DateTime.now();
    if (_viewMonth.year == now.year && _viewMonth.month == now.month) return;
    setState(() => _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CheckinProvider>();
    final checkins = provider.getMonthCheckins(_viewMonth.year, _viewMonth.month);
    final checkedDays = checkins.map((c) => c.date.day).toSet();
    final now = DateTime.now();
    final isCurrentMonth = _viewMonth.year == now.year && _viewMonth.month == now.month;
    final daysInMonth = DateUtils.getDaysInMonth(_viewMonth.year, _viewMonth.month);
    final daysPassed = isCurrentMonth ? now.day : daysInMonth;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Month navigation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: _prevMonth,
                  child: const Icon(Icons.chevron_left, color: AppColors.textSecondary, size: 28),
                ),
                Text(
                  DateFormat('yyyy年M月').format(_viewMonth),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
                ),
                GestureDetector(
                  onTap: _nextMonth,
                  child: Icon(Icons.chevron_right,
                    color: isCurrentMonth ? AppColors.cardBorder : AppColors.textSecondary,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(child: _MiniStat(value: '${checkins.length}', label: '想离职天数', color: AppColors.accent)),
                  Expanded(child: _MiniStat(value: '$daysPassed', label: '已过天数', color: AppColors.textPrimary)),
                  Expanded(child: _MiniStat(
                    value: daysPassed > 0 ? '${(checkins.length / daysPassed * 100).round()}%' : '0%',
                    label: '打卡率',
                    color: AppColors.accent2,
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Calendar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _CalendarView(
              year: _viewMonth.year,
              month: _viewMonth.month,
              checkedDays: checkedDays,
              today: isCurrentMonth ? now.day : null,
            ),
          ),
          const SizedBox(height: 16),

          // Legend
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _LegendItem(color: AppColors.accent, label: '想离职日'),
                const SizedBox(width: 16),
                _LegendItem(color: Colors.transparent, label: '今天', isRing: true),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Insight
          if (checkins.length >= 5)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _InsightCard(count: checkins.length, streak: provider.currentStreak),
            ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MiniStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
    ],
  );
}

class _CalendarView extends StatelessWidget {
  final int year;
  final int month;
  final Set<int> checkedDays;
  final int? today;

  const _CalendarView({
    required this.year,
    required this.month,
    required this.checkedDays,
    this.today,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    // weekday: Mon=1 Sun=7 → offset for Sunday-first display
    final startOffset = (firstDay.weekday % 7); // 0=Sun,1=Mon,...6=Sat

    final cells = <Widget>[];
    // Weekday headers
    for (final d in ['日', '一', '二', '三', '四', '五', '六']) {
      cells.add(Center(
        child: Text(d, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ));
    }
    // Empty offset cells
    for (int i = 0; i < startOffset; i++) {
      cells.add(const SizedBox());
    }
    // Day cells
    for (int day = 1; day <= daysInMonth; day++) {
      final isChecked = checkedDays.contains(day);
      final isToday = today == day;
      cells.add(_DayCell(day: day, isChecked: isChecked, isToday: isToday));
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 0,
      childAspectRatio: 1,
      children: cells,
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isChecked;
  final bool isToday;

  const _DayCell({required this.day, required this.isChecked, required this.isToday});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isChecked ? AppColors.accent.withValues(alpha: 0.25) : Colors.transparent,
          border: isToday ? Border.all(color: AppColors.accent, width: 2) : null,
        ),
        child: Center(
          child: Text(
            '$day',
            style: TextStyle(
              color: isChecked ? AppColors.accent : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isRing;
  const _LegendItem({required this.color, required this.label, this.isRing = false});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 12, height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isRing ? Colors.transparent : color.withValues(alpha: 0.3),
          border: isRing ? Border.all(color: AppColors.accent, width: 2) : null,
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    ],
  );
}

class _InsightCard extends StatelessWidget {
  final int count;
  final int streak;
  const _InsightCard({required this.count, required this.streak});

  @override
  Widget build(BuildContext context) {
    String message;
    if (count >= 20) {
      message = '本月已有 $count 天想离职，简历该动一动了 📄';
    } else if (count >= 10) {
      message = '本月 $count 天，工作让你很痛苦，多爱惜自己 💛';
    } else {
      message = '本月 $count 天，还在坚持，加油打工人！💪';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
