class Checkin {
  final DateTime date;
  final String note;

  const Checkin({required this.date, this.note = ''});

  String get dateKey => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'date': dateKey,
        'note': note,
      };

  factory Checkin.fromJson(Map<String, dynamic> json) {
    final parts = (json['date'] as String).split('-');
    return Checkin(
      date: DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
      note: json['note'] as String? ?? '',
    );
  }
}
