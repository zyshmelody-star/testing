import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/checkin_provider.dart';
import '../utils/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CheckinProvider>();
    final total = provider.totalCount;
    final streak = provider.currentStreak;
    final maxMonth = provider.maxMonthCount;

    final achievements = [
      _Achievement(icon: '🎖️', title: '打工人认证', desc: '首次打卡', unlocked: total >= 1),
      _Achievement(icon: '🔥', title: '燃烧吧打工魂', desc: '连续7天打卡', unlocked: streak >= 7),
      _Achievement(icon: '💀', title: '职场老油条', desc: '单月超过15天', unlocked: maxMonth >= 15),
      _Achievement(icon: '🌙', title: '月度发泄冠军', desc: '单月超过20天', unlocked: maxMonth >= 20),
      _Achievement(icon: '🏆', title: '离职勇士', desc: '累计超过100天', unlocked: total >= 100),
      _Achievement(icon: '🌟', title: '坚持就是胜利', desc: '连续30天打卡', unlocked: streak >= 30),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text('我的', style: TextStyle(
              color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 24),

            // Profile card
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7E6FCC), AppColors.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Text('😤', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('打工小旋风', style: TextStyle(
                    color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold,
                  )),
                  const SizedBox(height: 4),
                  const Text('职业摸鱼师', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Year stats
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('累计数据', style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 12,
                  )),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatCol(value: '$total', label: '累计想离职', color: AppColors.accent)),
                      Expanded(child: _StatCol(value: '$streak', label: '当前连续', color: AppColors.accent2)),
                      Expanded(child: _StatCol(value: '$maxMonth', label: '单月最高', color: const Color(0xFF7EC86E))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Achievements
            const Text('成就', style: TextStyle(
              color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600,
            )),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
              ),
              itemCount: achievements.length,
              itemBuilder: (ctx, i) => _AchievementCard(achievement: achievements[i]),
            ),
            const SizedBox(height: 24),

            // Settings
            _SettingsItem(
              icon: '🔔',
              title: '通知设置',
              onTap: () => _showComingSoon(context),
            ),
            const SizedBox(height: 8),
            _SettingsItem(
              icon: '📊',
              title: '数据导出',
              onTap: () => _showExportDialog(context),
            ),
            const SizedBox(height: 8),
            _SettingsItem(
              icon: 'ℹ️',
              title: '关于「今天也想离职」',
              onTap: () => _showAbout(context),
            ),
            const SizedBox(height: 8),
            _SettingsItem(
              icon: '🚪',
              title: '退出登录',
              onTap: () => _signOut(context),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('即将推出，敬请期待 ✨'),
        backgroundColor: AppColors.cardBg,
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    final provider = context.read<CheckinProvider>();
    final all = provider.getAllCheckins();
    final text = all.map((c) => '${c.dateKey}${c.note.isNotEmpty ? " - ${c.note}" : ""}').join('\n');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('数据导出', style: TextStyle(color: AppColors.textPrimary)),
        content: SingleChildScrollView(
          child: Text(
            all.isEmpty ? '暂无数据' : text,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('退出登录', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('确定要退出吗？', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('退出', style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );
    if (confirmed == true) {
      await Supabase.instance.client.auth.signOut();
    }
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('关于', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          '「今天也想离职」\n\n记录你每一个想离职的日子。\n数据仅存储在本地，完全隐私。\n\nv1.0.0',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCol({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11), textAlign: TextAlign.center),
    ],
  );
}

class _Achievement {
  final String icon;
  final String title;
  final String desc;
  final bool unlocked;
  const _Achievement({required this.icon, required this.title, required this.desc, required this.unlocked});
}

class _AchievementCard extends StatelessWidget {
  final _Achievement achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: achievement.unlocked ? 1.0 : 0.4,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: achievement.unlocked
              ? Border.all(color: AppColors.accent.withValues(alpha: 0.3))
              : null,
        ),
        child: Row(
          children: [
            Text(achievement.icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(achievement.title, style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600,
                  )),
                  Text(achievement.desc, style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10,
                  )),
                ],
              ),
            ),
            if (!achievement.unlocked)
              const Text('🔒', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsItem({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14))),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
