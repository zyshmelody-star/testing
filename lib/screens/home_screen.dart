import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/checkin_provider.dart';
import '../utils/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _showCheckinDialog(BuildContext context) {
    final provider = context.read<CheckinProvider>();
    if (provider.isTodayCheckedIn) {
      _showUndoDialog(context);
      return;
    }
    final noteCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('今天怎么了？', style: TextStyle(
              color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 4),
            const Text('说说心里话（选填）', style: TextStyle(
              color: AppColors.textSecondary, fontSize: 13,
            )),
            const SizedBox(height: 16),
            TextField(
              controller: noteCtrl,
              maxLength: 50,
              maxLines: 3,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: '例：又开了两小时无意义会议 😮‍💨',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.accent),
                ),
                counterStyle: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  provider.checkIn(note: noteCtrl.text.trim());
                  Navigator.pop(ctx);
                },
                child: const Text('打卡！今天也想离职 😤',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUndoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('撤销今日打卡？', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('确定要撤销今天的打卡记录吗？', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              context.read<CheckinProvider>().undoToday();
              Navigator.pop(ctx);
            },
            child: const Text('撤销', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CheckinProvider>();
    final now = DateTime.now();
    final checked = provider.isTodayCheckedIn;
    final monthCount = provider.monthCount(now.year, now.month);
    final streak = provider.currentStreak;
    final recentAll = provider.getAllCheckins().take(3).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('今天也想离职', style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold,
                    )),
                    Text(
                      DateFormat('yyyy年M月d日 EEEE', 'zh_CN').format(now),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF7E6FCC),
                  child: Text(
                    checked ? '✓' : '😤',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Summary card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(child: _StatItem(value: '$monthCount', label: '本月想离职天数', color: AppColors.accent)),
                  Container(width: 1, height: 48, color: AppColors.cardBorder),
                  Expanded(child: _StatItem(value: '$streak', label: '连续打卡天数', color: AppColors.accent2)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Main button
            Center(
              child: AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, child) => Transform.scale(
                  scale: checked ? 1.0 : _pulseAnim.value,
                  child: child,
                ),
                child: GestureDetector(
                  onTap: () => _showCheckinDialog(context),
                  child: Container(
                    width: 200, height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: checked
                            ? [const Color(0xFF4CAF50), const Color(0xFF388E3C)]
                            : [AppColors.accent, const Color(0xFFCC2233)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (checked ? const Color(0xFF4CAF50) : AppColors.accent).withValues(alpha: 0.4),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(checked ? '✅' : '😤', style: const TextStyle(fontSize: 40)),
                        const SizedBox(height: 8),
                        Text(
                          checked ? '已打卡！' : '今天也想离职！',
                          style: const TextStyle(
                            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          checked ? '长按可撤销' : '点击打卡',
                          style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Streak motivational text
            if (streak > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Text(
                  _streakMessage(streak),
                  style: const TextStyle(color: AppColors.accent, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            if (streak > 0) const SizedBox(height: 24),

            // Recent records
            if (recentAll.isNotEmpty) ...[
              const Text('最近记录', style: TextStyle(
                color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600,
              )),
              const SizedBox(height: 12),
              ...recentAll.map((c) => _RecentItem(checkin: c)),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _streakMessage(int streak) {
    if (streak >= 30) return '🏆 连续 $streak 天！你是真的勇士，快去更新简历吧！';
    if (streak >= 14) return '💀 连续 $streak 天了... 这份工作真的值得吗？';
    if (streak >= 7) return '🔥 连续 $streak 天！是时候认真考虑一下了 👀';
    if (streak >= 3) return '😤 已连续 $streak 天，打工人坚持住～';
    return '😮‍💨 连续 $streak 天，今天也辛苦了';
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RecentItem extends StatelessWidget {
  final dynamic checkin;
  const _RecentItem({required this.checkin});

  @override
  Widget build(BuildContext context) {
    final c = checkin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8, height: 8,
            margin: const EdgeInsets.only(top: 5),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('M月d日 EEEE', 'zh_CN').format(c.date),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                if (c.note.isNotEmpty)
                  Text(c.note, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
