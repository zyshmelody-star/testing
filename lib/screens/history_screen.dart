import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/checkin.dart';
import '../providers/checkin_provider.dart';
import '../utils/app_colors.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CheckinProvider>().getAllCheckins();

    // Group by year-month
    final Map<String, List<Checkin>> grouped = {};
    for (final c in all) {
      final key = '${c.date.year}-${c.date.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(c);
    }
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('历史记录', style: TextStyle(
                  color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold,
                )),
                Text('共 ${all.length} 天', style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13,
                )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: all.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: sortedKeys.length,
                    itemBuilder: (ctx, i) {
                      final key = sortedKeys[i];
                      final items = grouped[key]!;
                      final dt = DateTime(int.parse(key.split('-')[0]), int.parse(key.split('-')[1]));
                      return _MonthGroup(date: dt, checkins: items);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MonthGroup extends StatelessWidget {
  final DateTime date;
  final List<Checkin> checkins;

  const _MonthGroup({required this.date, required this.checkins});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Text(
                DateFormat('yyyy年M月').format(date),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Text('· ${checkins.length}天',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        ...checkins.map((c) => _HistoryItem(checkin: c)),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final Checkin checkin;
  const _HistoryItem({required this.checkin});

  @override
  Widget build(BuildContext context) {
    final weekday = DateFormat('EEEE', 'zh_CN').format(checkin.date);
    final isToday = DateUtils.isSameDay(checkin.date, DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            checkin.note.isEmpty ? '😤' : _noteEmoji(checkin.note),
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${checkin.date.month}月${checkin.date.day}日 $weekday',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('今天', style: TextStyle(color: AppColors.accent, fontSize: 10)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  checkin.note.isNotEmpty ? checkin.note : '无备注',
                  style: TextStyle(
                    color: checkin.note.isNotEmpty ? AppColors.textSecondary : AppColors.cardBorder,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _noteEmoji(String note) {
    if (note.contains('😤') || note.contains('气')) return '😤';
    if (note.contains('累') || note.contains('疲')) return '😩';
    if (note.contains('绝') || note.contains('崩')) return '🤯';
    if (note.contains('开心') || note.contains('好')) return '😐';
    return '😮‍💨';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('还没有记录', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
          const SizedBox(height: 6),
          const Text('去首页打卡吧～', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}
