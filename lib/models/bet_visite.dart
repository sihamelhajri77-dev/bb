class BetVisite {
  BetVisite({
    required this.id,
    required this.betUserId,
    required this.lotId,
    required this.createdBy,
    required this.title,
    required this.objective,
    required this.status,
    required this.createdAt,
    required this.confirmedAt,
    required this.delayExecuteDay,
  });

  final String id;
  final String betUserId;
  final String lotId;
  final String createdBy;
  final String title;
  final String objective;
  final String status;
  final String? createdAt;
  final String? confirmedAt;
  final int delayExecuteDay;

  bool get isConfirmed => status.toUpperCase() == 'CONFIRMED';

  String get createdAtLabel => _formatDate(createdAt);
  String get confirmedAtLabel => _formatDate(confirmedAt);

  factory BetVisite.fromJson(Map<String, dynamic> json) {
    return BetVisite(
      id: _readId(json),
      betUserId: _readString(json, 'betUserId', 'bet_user_id'),
      lotId: _readString(json, 'lotId', 'lot_id'),
      createdBy: _readString(json, 'createdBy', 'created_by'),
      title: _readString(json, 'title', 'title'),
      objective: _readString(json, 'objective', 'objective'),
      status: _readString(json, 'status', 'status'),
      createdAt: _readNullableString(json, 'createdAt', 'created_at'),
      confirmedAt: _readNullableString(json, 'confirmedAt', 'confirmed_at'),
      delayExecuteDay: _readInt(json, 'delayExecuteDay', 'delay_execute_day'),
    );
  }

  static String _readId(Map<String, dynamic> json) {
    final direct = json['id'];
    if (direct != null) return direct.toString();
    final mongo = json['_id'];
    if (mongo is Map && mongo[r'$oid'] != null) {
      return mongo[r'$oid'].toString();
    }
    return mongo?.toString() ?? '';
  }

  static String _readString(
      Map<String, dynamic> json, String key, String fallbackKey) {
    return (json[key] ?? json[fallbackKey] ?? '').toString();
  }

  static String? _readNullableString(
      Map<String, dynamic> json, String key, String fallbackKey) {
    final value = json[key] ?? json[fallbackKey];
    if (value == null) return null;
    return value.toString();
  }

  static int _readInt(
      Map<String, dynamic> json, String key, String fallbackKey) {
    final value = json[key] ?? json[fallbackKey];
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final date = DateTime.tryParse(raw);
    if (date == null) {
      return raw.split('T').first;
    }
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
