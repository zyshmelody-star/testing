import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/checkin.dart';

class CheckinProvider extends ChangeNotifier {
  final _db = Supabase.instance.client;
  final List<Checkin> _checkins = [];
  bool _loaded = false;

  String get _userId => _db.auth.currentUser!.id;

  Future<void> init() async {
    await _fetch();
  }

  Future<void> _fetch() async {
    final rows = await _db
        .from('checkins')
        .select('date, note')
        .eq('user_id', _userId)
        .order('date', ascending: false);

    _checkins
      ..clear()
      ..addAll((rows as List).map((r) => Checkin.fromJson(r)));
    _loaded = true;
    notifyListeners();
  }

  bool get isLoaded => _loaded;

  bool isCheckedIn(DateTime date) =>
      _checkins.any((c) => c.dateKey == _dateKey(date));

  bool get isTodayCheckedIn => isCheckedIn(DateTime.now());

  List<Checkin> getMonthCheckins(int year, int month) =>
      _checkins.where((c) => c.date.year == year && c.date.month == month).toList();

  List<Checkin> getAllCheckins() => List.unmodifiable(_checkins);

  int get totalCount => _checkins.length;

  int monthCount(int year, int month) => getMonthCheckins(year, month).length;

  int get currentStreak {
    int streak = 0;
    var day = DateTime.now();
    while (isCheckedIn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get maxMonthCount {
    if (_checkins.isEmpty) return 0;
    final byMonth = <String, int>{};
    for (final c in _checkins) {
      final k = '${c.date.year}-${c.date.month}';
      byMonth[k] = (byMonth[k] ?? 0) + 1;
    }
    return byMonth.values.reduce((a, b) => a > b ? a : b);
  }

  Future<void> checkIn({String note = ''}) async {
    final dateKey = _dateKey(DateTime.now());
    await _db.from('checkins').upsert({
      'user_id': _userId,
      'date': dateKey,
      'note': note,
    });
    await _fetch();
  }

  Future<void> undoToday() async {
    await _db
        .from('checkins')
        .delete()
        .eq('user_id', _userId)
        .eq('date', _dateKey(DateTime.now()));
    await _fetch();
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
